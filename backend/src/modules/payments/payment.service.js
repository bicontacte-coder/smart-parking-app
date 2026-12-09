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
  const client = await pool.connect();
  let committed = false;

  try {
    await client.query("BEGIN");

    const result = await client.query(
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
        ROUND(p.price_per_hour * b.duration_minutes / 60.0, 2) AS computed_amount
      FROM bookings b
      JOIN parking_spots s ON s.id = b.parking_spot_id
      JOIN parkings p ON p.id = s.parking_id
      WHERE b.id = $1
      FOR UPDATE OF b
      `,
      [bookingId],
    );

    const booking = result.rows[0];

    if (!booking) {
      throw new AppError(404, "Booking not found");
    }

    if (booking.user_id !== userId) {
      throw new AppError(403, "You cannot pay this booking");
    }

    if (booking.status !== "PENDING") {
      throw new AppError(409, "Booking is not awaiting payment");
    }

    if (booking.hold_expires_at == null) {
      throw new AppError(409, "Reservation is not a temporary hold");
    }

    const expiryResult = await client.query(
      `SELECT ($1::timestamptz <= NOW()) AS expired`,
      [booking.hold_expires_at],
    );

    if (expiryResult.rows[0].expired) {
      await client.query(
        `
        UPDATE bookings
        SET status = 'EXPIRED', updated_at = NOW()
        WHERE id = $1
        `,
        [bookingId],
      );
      await client.query("COMMIT");
      committed = true;
      throw new AppError(409, "Temporary reservation has expired");
    }

    const amount = Number(booking.computed_amount);

    if (amount.toFixed(2) !== Number(booking.total_price).toFixed(2)) {
      throw new AppError(409, "Booking price does not match the server tariff");
    }

    const status = outcome === "failure" ? "FAILED" : "SUCCESS";

    const inserted = await client.query(
      `
      INSERT INTO payments (booking_id, amount, method, status)
      VALUES ($1, $2, 'SIMULATED_CARD', $3)
      RETURNING id, booking_id, amount, method, status, created_at
      `,
      [bookingId, amount, status],
    );

    if (status === "SUCCESS") {
      await client.query(
        `
        UPDATE bookings
        SET status = 'CONFIRMED', updated_at = NOW()
        WHERE id = $1
        `,
        [bookingId],
      );

      await client.query(
        `
        UPDATE parking_spots
        SET is_reserved = TRUE, updated_at = NOW()
        WHERE id = $1
        `,
        [booking.parking_spot_id],
      );
    }

    await client.query("COMMIT");
    committed = true;

    return toPayment(inserted.rows[0]);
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
