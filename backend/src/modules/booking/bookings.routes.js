import { Router } from "express";

import { authMiddleware } from "../../middleware/auth.middleware.js";
import { createBookingController } from "./bookings.controller.js";

const bookingsRouter = Router();

bookingsRouter.post("/", authMiddleware, createBookingController);

export default bookingsRouter;
