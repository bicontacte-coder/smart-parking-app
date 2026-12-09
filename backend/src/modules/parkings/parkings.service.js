import { pool } from "../../config/db.js";
import { getParkings } from "../../../overpass.js";

// Distance between two GPS positions
function getDistance(lat1, lon1, lat2, lon2) {
    const rad = Math.PI / 180;
    const a = Math.sin((lat2 - lat1) * rad / 2) ** 2 +
        Math.cos(lat1 * rad) * Math.cos(lat2 * rad) *
        Math.sin((lon2 - lon1) * rad / 2) ** 2;
    return 6371 * 2 * Math.asin(Math.sqrt(Math.min(1, a)));
}

// Retrieve nearby parkings
export async function getNearbyParkings(lat, lon) {
    const data = await getParkings(lat, lon);
    const parkings = data.elements
        .filter(p => !["private", "no"].includes(p.tags?.access))
        .map(p => ({
            ...p,
            latitude: p.lat ?? p.center?.lat,
            longitude: p.lon ?? p.center?.lon
        }))
        .filter(p => Number.isFinite(p.latitude) && Number.isFinite(p.longitude))
        .map(p => ({
            ...p,
            distance: getDistance(lat, lon, p.latitude, p.longitude)
        }))
        .filter(p => p.distance <= 5)
        .sort((a, b) => a.distance - b.distance)
        .slice(0, 20);

    const result = [];

    for (const p of parkings) {
        const client = await pool.connect();
        try {
            await client.query("BEGIN");

            // Save parking without creating duplicates
            const { rows: [parking] } = await client.query(`
                INSERT INTO parkings
                (osm_type, osm_id, name, address, latitude, longitude,
                 price_per_hour, rating, image_url)
                VALUES ($1,$2,$3,$4,$5,$6,$7,$8,$9)
                ON CONFLICT (osm_type, osm_id)
                DO UPDATE SET osm_id = EXCLUDED.osm_id
                RETURNING *
            `, [
                p.type, p.id,
                p.tags?.["name:fr"] || p.tags?.name || `Parking ${String(p.id).slice(-4)}`,
                p.tags?.["addr:street"] || `Secteur GPS ${p.latitude.toFixed(3)}, ${p.longitude.toFixed(3)}`,
                p.latitude, p.longitude,
                3 + p.id % 5,
                (35 + p.id % 16) / 10,
                `assets/parking-${1 + p.id % 5}.png`
            ]);

            // Create 20 simulated parking spots
            await client.query(`
                INSERT INTO parking_spots (parking_id, spot_number)
                SELECT $1, n::text FROM generate_series(1,20) AS n
                ON CONFLICT (parking_id, spot_number) DO NOTHING
            `, [parking.id]);

            // Count available spots
            const { rows: [spots] } = await client.query(`
                SELECT COUNT(*)::int AS "totalSpots",
                COUNT(*) FILTER (
                    WHERE NOT is_reserved AND NOT is_occupied
                )::int AS "availableSpots"
                FROM parking_spots WHERE parking_id = $1
            `, [parking.id]);

            await client.query("COMMIT");
            result.push({
                id: parking.id,
                name: parking.name,
                address: parking.address,
                latitude: parking.latitude,
                longitude: parking.longitude,
                price: Number(parking.price_per_hour),
                rating: Number(parking.rating),
                image: parking.image_url,
                distance: p.distance,
                simulated: true,
                ...spots
            });
        } catch (error) {
            await client.query("ROLLBACK");
            throw error;
        } finally {
            client.release();
        }
    }
    return result;
}
// Retrieve individual parking spots
export async function getParkingSpots(parkingId) {
    const { rows } = await pool.query(`
        SELECT id,
            spot_number AS "spotNumber",
            is_reserved AS "isReserved",
            is_occupied AS "isOccupied"
        FROM parking_spots
        WHERE parking_id = $1
        ORDER BY LENGTH(spot_number), spot_number
    `, [parkingId]);
    return rows;
}