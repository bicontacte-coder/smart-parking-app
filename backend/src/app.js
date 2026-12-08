import express from "express";
import { errorMiddleware } from "./middleware/error.middleware.js";
import { notFoundMiddleware } from "./middleware/not-found.middleware.js";
import apiRouter from "./routes/router.js";

const app = express();

// Global middlewares
app.use(express.json());
app.use(express.urlencoded({ extended: true }));

// Parent route
app.use("/api", apiRouter);

// Global error middleware
app.use(notFoundMiddleware);
app.use(errorMiddleware);
export default app;
