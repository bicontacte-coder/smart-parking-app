import { pool } from "../../config/db.js";

// Simulate vehicle arrivals and departures
export async function simulateVehicles() {
    const { rows } = await pool.query(`
        UPDATE parking_spots
        SET is_occupied = NOT is_occupied,
            updated_at = NOW()
        WHERE id IN (
            SELECT s.id
            FROM parking_spots s
            WHERE NOT s.is_reserved
            AND NOT EXISTS (
                SELECT 1 FROM bookings b
                WHERE b.parking_spot_id = s.id
                AND (
                    (b.status = 'CONFIRMED' AND b.end_time > NOW())
                    OR
                    (b.status = 'PENDING' AND b.hold_expires_at > NOW())
                )
            )
            ORDER BY RANDOM()
            LIMIT 5
            FOR UPDATE OF s SKIP LOCKED
        )
        RETURNING parking_id
    `);
    return [...new Set(rows.map(row => row.parking_id))];
}