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
