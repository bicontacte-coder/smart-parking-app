import { pool } from "../../config/db.js";
import { AppError } from "../../errors/AppError.js";

export async function createBooking({
  userId,
  parkingSpotId,
  durationMinutes,
}) {
  // 1. Validate duration
  const duration = Number(durationMinutes);

  if (!Number.isInteger(duration) || duration <= 0) {
    throw new AppError(400, "Duration must be a positive integer");
  }

  const client = await pool.connect();

  try {
    // 2. Start transaction
    await client.query("BEGIN");

    // 3. Lock the requested parking spot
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

    // 4. Expire old temporary bookings for this spot
    await client.query(
      `
        UPDATE bookings
        SET status = 'EXPIRED',
            updated_at = NOW()
        WHERE parking_spot_id = $1
          AND status = 'PENDING'
          AND hold_expires_at <= NOW()
      `,
      [parkingSpotId],
    );

    // 5. Check whether an active booking still exists
    const activeBooking = await client.query(
      `
        SELECT id
        FROM bookings
        WHERE parking_spot_id = $1
          AND (
            (status = 'PENDING' AND hold_expires_at > NOW())
            OR
            (status = 'CONFIRMED' AND end_time > NOW())
          )
        LIMIT 1
      `,
      [parkingSpotId],
    );

    if (activeBooking.rows.length > 0) {
      throw new AppError(409, "Parking spot already has an active booking");
    }

    // 6. Synchronize the reservation flag with active bookings
    await client.query(
      `
        UPDATE parking_spots
        SET is_reserved = FALSE,
            updated_at = NOW()
        WHERE id = $1
      `,
      [parkingSpotId],
    );

    // 7. Check physical occupancy
    if (parkingSpot.is_occupied) {
      throw new AppError(409, "Parking spot is occupied");
    }

    // 8. Get the parking hourly price and calculate the total
    const priceResult = await client.query(
      `
        SELECT
          p.price_per_hour,
          ROUND(p.price_per_hour * $2::numeric / 60, 2) AS total_price
        FROM parking_spots s
        JOIN parkings p ON p.id = s.parking_id
        WHERE s.id = $1
      `,
      [parkingSpotId, duration],
    );

    if (
      priceResult.rows.length === 0 ||
      priceResult.rows[0].price_per_hour === null
    ) {
      throw new AppError(409, "Parking price is not configured");
    }

    const totalPrice = priceResult.rows[0].total_price;

    // 9. Create the temporary booking
    const bookingResult = await client.query(
      `
        INSERT INTO bookings (
          user_id,
          parking_spot_id,
          duration_minutes,
          total_price,
          status,
          hold_expires_at
        )
        VALUES (
          $1,
          $2,
          $3,
          $4,
          'PENDING',
          NOW() + INTERVAL '10 minutes'
        )
        RETURNING
          id,
          user_id,
          parking_spot_id,
          duration_minutes,
          total_price,
          status,
          hold_expires_at,
          created_at
      `,
      [userId, parkingSpotId, duration, totalPrice],
    );

    // 10. Mark the spot as temporarily reserved
    await client.query(
      `
        UPDATE parking_spots
        SET is_reserved = TRUE,
            updated_at = NOW()
        WHERE id = $1
      `,
      [parkingSpotId],
    );

    // 11. Commit transaction
    await client.query("COMMIT");

    return bookingResult.rows[0];
  } catch (error) {
    await client.query("ROLLBACK");
    throw error;
  } finally {
    client.release();
  }
}

export async function cancelBooking({ userId, bookingId }) {
  const client = await pool.connect();

  let committed = false;

  try {
    // 1. Start transaction
    await client.query("BEGIN");

    // 2. Get parking spot ID
    const referenceResult = await client.query(
      `
      SELECT parking_spot_id
      FROM bookings
      WHERE id = $1
      `,
      [bookingId],
    );

    if (referenceResult.rows.length === 0) {
      throw new AppError(404, "booking not found");
    }

    const parkingSpotId = referenceResult.rows[0].parking_spot_id;

    // 3. Lock parking spot FIRST
    const spotResult = await client.query(
      `
      SELECT id
      FROM parking_spots
      WHERE id = $1
      FOR UPDATE
      `,
      [parkingSpotId],
    );

    if (spotResult.rows.length === 0) {
      throw new AppError(404, "Parking spot not found");
    }

    // 4. lock booking SECOND
    const bookingResult = await client.query(
      `
      SELECT id, user_id, status, end_time
      FROM bookings
      WHERE id = $1
      FOR UPDATE
      `,
      [bookingId],
    );

    const booking = bookingResult.rows[0];

    if (!booking) {
      throw new AppError(404, "Booking not found");
    }

    // 5. Verify ownership
    if (booking.user_id !== userId) {
      throw new AppError(403, "You cannot cancel this booking");
    }

    // 6.verify booking status
    if (booking.status !== "CONFIRMED") {
      throw new AppError(409, "Only confirmed bookings can be cancelled");
    }

    if (new Date(booking.end_time) <= new Date()) {
      throw new AppError(409, "Booking has already expired");
    }

    // cancel booking
    const cancelledResult = await client.query(
      `
      UPDATE bookings
      set status = 'CANCELLED',
        updated_at = NOW()
      WHERE id = $1
      RETURNING id, status, updated_at
      `,
      [bookingId],
    );

    // 8. Release parking spot
    await client.query(
      `
      UPDATE parking_spots
      SET is_reserved = FALSE,
        updated_at = NOW()
      WHERE id = $1
      `,
      [parkingSpotId],
    );

    // 9. Commit transaction
    await client.query("COMMIT");
    committed = true;

    return cancelledResult.rows[0];
  } catch (error) {
    if (!committed) {
      await client.query("ROLLBACK");
    }

    throw error;
  } finally {
    client.release();
  }
}

export async function expireBookings() {
  const client = await pool.connect();

  let expiredCount = 0;

  try {
    await client.query("BEGIN");

    // 1. Find one expired pending bookking and lock its spot first
    const expiredResult = await client.query(
      `
      SELECT
        b.id AS booking_id,
        b.parking_spot_id
      FROM bookings b
      JOIN parking_spots s ON s.id = b.parking_spot_id
      WHERE b.status = 'PENDING'
        AND b.hold_expires_at <= NOW()
        ORDER BY b.hold_expires_at
        LIMIT 1
        FOR UPDATE OF s SKIP LOCKED
      `,
    );

    if (expiredResult.rows.length === 0) {
      await client.query("COMMIT");
      return { expiredCount };
    }

    const { booking_id, parking_spot_id } = expiredResult.rows[0];

    // 2. Lock booking second
    const bookingResult = await client.query(
      `
    SELECT id, status, hold_expires_at
    FROM bookings
    WHERE id = $1
    FOR UPDATE
    `,
      [booking_id],
    );

    const booking = bookingResult.rows[0];

    // 3. Recheck expiration
    if (
      !booking ||
      booking.status !== "PENDING" ||
      new Date(booking.hold_expires_at) > new Date()
    ) {
      await client.query("COMMIT");
      return { expiredCount };
    }

    // 4. Ecpired booking
    await client.query(
      `
      UPDATE bookings
      SET status = 'EXPIRED',
        updated_at = NOW()
      WHERE id = $1
      `,
      [booking_id],
    );

    // 5. Release parking spot
    await client.query(
      `
      UPDATE parking_spots
      SET is_reserved = FALSE,
        updated_at = NOW()
      WHERE id = $1
      `,
      [parking_spot_id],
    );

    expiredCount = 1;

    await client.query("COMMIT");

    return { expiredCount };
  } catch (error) {
    await client.query("ROLLBACK");
    throw error;
  } finally {
    client.release();
  }
}

export async function getCurrentBooking({ userId }) {
  const result = await pool.query(
    `
    SELECT
      b.id AS booking_id,
      b.status,
      b.start_time,
      b.end_time,
      b.duration_minutes,
      b.total_price,
      p.id AS parking_id,
      p.name AS parking_name,
      p.address AS parking_address,
      p.latitude,
      p.longitude,
      p.price_per_hour,
      p.rating,
      p.image_url,
      s.id AS parking_spot_id,
      s.spot_number
      FROM bookings b
      JOIN parking_spots s ON s.id = b.parking_spot_id
      JOIN parkings p ON p.id = s.parking_id
      WHERE b.user_id = $1
        AND b.status = 'CONFIRMED'
        AND b.end_time > NOW()
      ORDER BY b.start_time DESC
      LIMIT 1
    `,
    [userId],
  );

  return result.rows[0] ?? null;
}

export async function getBookingHistory({ userId }) {
  const result = await pool.query(
    `
    SELECT
      b.id AS booking_id,
      b.status,
      b.start_time,
      b.end_time,
      b.duration_minutes,
      b.total_price,
      b.created_at,
      p.id AS parking_id,
      p.name AS parking_name,
      p.address AS parking_address,
      s.id AS parking_spot_id,
      s.spot_number
      FROM bookings b
      JOIN parking_spots s ON s.id = b.parking_spot_id
      JOIN parkings p ON p.id = s.parking_id
      WHERE b.user_id = $1
        AND b.status IN ('CONFIRMED', 'CANCELLED', 'COMPLETED')
      ORDER BY b.created_at DESC
      LIMIT 1
    `,
    [userId],
  );

  return result.rows;
}
