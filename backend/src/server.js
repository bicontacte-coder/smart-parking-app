import app from "./app.js";
import { pool } from "../config/db.js";
import { env } from "../config/env.js";

const startServer = async () => {
  try {
    await pool.query("SELECT 1");

    console.log("Database connected successfully!");

    app.listen(env.port, () => {
      console.log(`Server running on http://localhsot:${env.port}`);
    });
  } catch (error) {
    console.log("Failed to start server:", error.message);
    process.exit(1);
  }
};

startServer();
