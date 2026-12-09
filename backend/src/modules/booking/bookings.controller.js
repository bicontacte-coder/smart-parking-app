import { AppError } from "../../errors/AppError.js";
import { createBooking } from "./bookings.service.js";

export async function createBookingController(req, res) {
  const { parkingSpotId, durationMinutes } = req.body;

  // Validate parkingSpotId
  const uuidRegex =
    /^[0-9a-f]{8}-[0-9a-f]{4}-[0-9a-f]{4}-[0-9a-f]{4}-[0-9a-f]{12}$/i;

  if (typeof parkingSpotId !== "string" || !uuidRegex.test(parkingSpotId)) {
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
