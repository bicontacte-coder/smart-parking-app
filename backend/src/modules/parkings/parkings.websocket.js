import { WebSocketServer, WebSocket } from "ws";
import { pool } from "../../config/db.js";
import { simulateVehicles } from "./parkings.simulation.js";

// Real-time parking updates
export function startWebSocket(server) {
    const wss = new WebSocketServer({ server, path: "/ws" });
    let running = false;
    const timer = setInterval(async () => {
        if (running) return;
        running = true;
        try {
            await simulateVehicles();
            const { rows } = await pool.query(`
                SELECT parking_id AS "parkingId",
                    COUNT(*)::int AS "totalSpots",
                    COUNT(*) FILTER (
                        WHERE NOT is_reserved AND NOT is_occupied
                    )::int AS "availableSpots",
                        json_agg(
                            json_build_object(
                                'id', id,
                                'spotNumber', spot_number,
                                'isReserved', is_reserved,
                                'isOccupied', is_occupied
                            ) ORDER BY LENGTH(spot_number), spot_number
                        ) AS spots
                        FROM parking_spots
                        GROUP BY parking_id
            `);
            const message = JSON.stringify({
                type: "parking_update",
                parkings: rows
            });
            for (const client of wss.clients) {
                if (client.readyState === WebSocket.OPEN) {
                    client.send(message);
                }
            }
        } catch (error) {
            console.error("Simulation error:", error.message);
        } finally {
            running = false;
        }
    }, 5000);
    wss.on("close", () => clearInterval(timer));
}