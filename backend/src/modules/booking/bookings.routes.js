import { Router } from "express";

import { authMiddleware } from "../../middleware/auth.middleware.js";
import {
  cancelBookingController,
  createBookingController,
  expireBookingsController,
  getBookingHistoryController,
  getCurrentBookingController,
} from "./bookings.controller.js";

const bookingsRouter = Router();

bookingsRouter.post("/", authMiddleware, createBookingController);
bookingsRouter.get("/current", authMiddleware, getCurrentBookingController);
bookingsRouter.get("/history", authMiddleware, getBookingHistoryController);
bookingsRouter.patch(
  "/:bookingId/cancel",
  authMiddleware,
  cancelBookingController,
);
bookingsRouter.post("/expire", authMiddleware, expireBookingsController);

export default bookingsRouter;
