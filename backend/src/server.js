import app from "./app.js";
import { pool } from "./config/db.js";
import { env } from "./config/env.js";
import { startWebSocket } from "./modules/parkings/parkings.websocket.js";

try {
  await pool.query("SELECT 1");

  console.log("Database connected successfully!");

  const server = app.listen(env.port, "127.0.0.1", () => {
    console.log(`Server running on http://localhsot:${env.port}`);
  });
  startWebSocket(server);
} catch (error) {
  console.log("Failed to start server:", error.message);
  process.exit(1);
}
