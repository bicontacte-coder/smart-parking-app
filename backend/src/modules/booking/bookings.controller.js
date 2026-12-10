import { AppError } from "../../errors/AppError.js";
import {
  cancelBooking,
  createBooking,
  expireBookings,
  getBookingHistory,
  getCurrentBooking,
} from "./bookings.service.js";
import validUuid from "../../utils/validation.js";

export async function createBookingController(req, res) {
  const { parkingSpotId, durationMinutes } = req.body;

  if (typeof parkingSpotId !== "string" || !validUuid(parkingSpotId)) {
    throw new AppError(400, "A valid parkingSpotId is required");
  }

  // Validate duration
  if (
    durationMinutes === undefined ||
    !Number.isInteger(Number(durationMinutes)) ||
    Number(durationMinutes) <= 0
  ) {
    throw new AppError(400, "A positive integer duration is required");
  }

  // User ID comes from the verified JWT, not from the client.
  const booking = await createBooking({
    userId: req.user.id,
    parkingSpotId,
    durationMinutes: Number(durationMinutes),
  });

  return res.status(201).json({
    success: true,
    message: "Temporary booking created successfully",
    data: {
      id: booking.id,
      userId: booking.user_id,
      parkingSpotId: booking.parking_spot_id,
      durationMinutes: booking.duration_minutes,
      totalPrice: Number(booking.total_price),
      status: booking.status,
      holdExpiresAt: booking.hold_expires_at,
      createdAt: booking.created_at,
    },
  });
}

export async function cancelBookingController(req, res) {
  const { bookingId } = req.params;

  const booking = await cancelBooking({
    userId: req.user.id,
    bookingId,
  });

  return res.status(200).json({
    success: true,
    message: "booking cancelled successfully",
    data: booking,
  });
}

export async function expireBookingsController(req, res) {
  const result = await expireBookings();

  return res.status(200).json({
    success: true,
    message: "Expired bookings processed",
    data: result,
  });
}

export async function getCurrentBookingController(req, res) {
  const booking = await getCurrentBooking({
    userId: req.user.id,
  });

  return res.status(200).json({
    success: true,
    message: booking
      ? "Current booking retrieved successfully"
      : "No current found",
    data: booking,
  });
}

export async function getBookingHistoryController(req, res) {
  const bookings = await getBookingHistory({
    userId: req.user.id,
  });

  return res.status(200).json({
    success: true,
    message: "Booking history retrieved successfully",
    data: bookings,
  });
}
