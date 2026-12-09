import { pool } from "../../config/db.js";
import { AppError } from "../../errors/AppError.js";

function confirmationCode(transactionId, status) {
  if (status !== "SUCCESS") return null;

  const compact = transactionId.replaceAll("-", "").slice(0, 8).toUpperCase();

  return `PAY-${compact}`;
}

function toPayment(payment) {
  return {
    transactionId: payment.id,
    bookingId: payment.booking_id,
    amount: Number(payment.amount),
    currency: "DH",
    method: payment.method,
    status: payment.status,
    confirmation: confirmationCode(payment.id, payment.status),
    bookingStatus: payment.status === "SUCCESS" ? "CONFIRMED" : "PENDING",
    createdAt: payment.created_at,
  };
}

export async function payBooking({ userId, bookingId, outcome }) {
  if (!["success", "failure"].includes(outcome)) {
    throw new AppError(400, "Invalid payment outcome");
  }

  const client = await pool.connect();
  let committed = false;

  try {
    await client.query("BEGIN");

    // 1. Find the spot ID without locking the booking.
    const referenceResult = await client.query(
      `
        SELECT parking_spot_id
        FROM bookings
        WHERE id = $1
      `,
      [bookingId],
    );

    if (referenceResult.rows.length === 0) {
      throw new AppError(404, "Booking not found");
    }

    const parkingSpotId = referenceResult.rows[0].parking_spot_id;

    // 2. Lock the parking spot FIRST.
    const spotResult = await client.query(
      `
        SELECT id, is_reserved, is_occupied
        FROM parking_spots
        WHERE id = $1
        FOR UPDATE
      `,
      [parkingSpotId],
    );

    if (spotResult.rows.length === 0) {
      throw new AppError(404, "Parking spot not found");
    }

    const parkingSpot = spotResult.rows[0];

    // 3. Lock the booking SECOND and get the server tariff.
    const bookingResult = await client.query(
      `
        SELECT
          b.id,
          b.user_id,
          b.status,
          b.hold_expires_at,
          b.duration_minutes,
          b.total_price,
          b.parking_spot_id,
          p.price_per_hour,
          ROUND(
            p.price_per_hour * b.duration_minutes / 60.0,
            2
          ) AS computed_amount,
          (b.hold_expires_at <= NOW()) AS hold_expired
        FROM bookings b
        JOIN parking_spots s ON s.id = b.parking_spot_id
        JOIN parkings p ON p.id = s.parking_id
        WHERE b.id = $1
        FOR UPDATE OF b
      `,
      [bookingId],
    );

    const booking = bookingResult.rows[0];

    if (!booking) {
      throw new AppError(404, "Booking not found");
    }

    if (booking.user_id !== userId) {
      throw new AppError(403, "You cannot pay this booking");
    }

    if (booking.status !== "PENDING") {
      throw new AppError(409, "Booking is not awaiting payment");
    }

    if (booking.hold_expires_at === null) {
      throw new AppError(409, "Booking has no temporary hold");
    }

    // 4. Expire the booking and release the spot if the hold expired.
    if (booking.hold_expired) {
      await client.query(
        `
          UPDATE bookings
          SET status = 'EXPIRED',
              updated_at = NOW()
          WHERE id = $1
        `,
        [bookingId],
      );

      await client.query(
        `
          UPDATE parking_spots
          SET is_reserved = FALSE,
              updated_at = NOW()
          WHERE id = $1
        `,
        [parkingSpotId],
      );

      await client.query("COMMIT");
      committed = true;

      throw new AppError(409, "Temporary reservation has expired");
    }

    // 5. Verify the temporary hold is still valid.
    if (!parkingSpot.is_reserved) {
      throw new AppError(409, "Parking spot is no longer reserved");
    }

    if (parkingSpot.is_occupied) {
      throw new AppError(409, "Parking spot is occupied");
    }

    // 6. Verify the server-calculated amount.
    const amount = Number(booking.computed_amount);

    if (amount.toFixed(2) !== Number(booking.total_price).toFixed(2)) {
      throw new AppError(409, "Booking price does not match server tariff");
    }

    const paymentStatus = outcome === "failure" ? "FAILED" : "SUCCESS";

    // 7. Record the payment attempt.
    const paymentResult = await client.query(
      `
        INSERT INTO payments (
          booking_id,
          amount,
          method,
          status
        )
        VALUES ($1, $2, 'SIMULATED_CARD', $3)
        RETURNING
          id,
          booking_id,
          amount,
          method,
          status,
          created_at
      `,
      [bookingId, amount, paymentStatus],
    );

    // 8. Confirm the booking only after successful payment.
    if (paymentStatus === "SUCCESS") {
      await client.query(
        `
          UPDATE bookings
          SET status = 'CONFIRMED',
              start_time = NOW(),
              end_time = NOW() + duration_minutes * INTERVAL '1 minute',
              updated_at = NOW()
          WHERE id = $1
        `,
        [bookingId],
      );
    }

    // The spot stays reserved after successful payment.
    // On failed payment, the temporary hold also remains.

    await client.query("COMMIT");
    committed = true;

    return toPayment(paymentResult.rows[0]);
  } catch (error) {
    if (!committed) {
      await client.query("ROLLBACK");
    }

    if (error.code === "23505") {
      throw new AppError(409, "Booking is already paid");
    }

    throw error;
  } finally {
    client.release();
  }
}
