import { pool } from "../../config/db.js";

// Simulate vehicle arrivals and departures
async function releaseExpiredReservations() {
    const client = await pool.connect();

    try {
        await client.query("BEGIN");

        const { rows } = await client.query(`
            SELECT s.id
            FROM parking_spots s
            WHERE s.is_reserved
            AND NOT EXISTS (
                SELECT 1 FROM bookings b
                WHERE b.parking_spot_id = s.id
                AND (
                    (b.status = 'CONFIRMED' AND b.end_time > NOW())
                    OR
                    (b.status = 'PENDING' AND b.hold_expires_at > NOW())
                )
            )
            FOR UPDATE OF s SKIP LOCKED
        `);

        const ids = rows.map(row => row.id);

        await client.query(`
            UPDATE bookings
            SET status = 'EXPIRED', updated_at = NOW()
            WHERE parking_spot_id = ANY($1::uuid[])
            AND status = 'PENDING'
            AND hold_expires_at <= NOW()
        `, [ids]);

        await client.query(`
            UPDATE parking_spots s
            SET is_reserved = FALSE, updated_at = NOW()
            WHERE s.id = ANY($1::uuid[])
            AND NOT EXISTS (
                SELECT 1 FROM bookings b
                WHERE b.parking_spot_id = s.id
                AND (
                    (b.status = 'CONFIRMED' AND b.end_time > NOW())
                    OR
                    (b.status = 'PENDING' AND b.hold_expires_at > NOW())
                )
            )
        `, [ids]);

        await client.query("COMMIT");
    } catch (error) {
        await client.query("ROLLBACK");
        throw error;
    } finally {
        client.release();
    }
}

export async function simulateVehicles() {
    await releaseExpiredReservations();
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