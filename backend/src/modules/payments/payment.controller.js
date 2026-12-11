import { AppError } from "../../errors/AppError.js";
import { payBooking } from "./payment.service.js";
import validUuid from "../../utils/validation.js";

export async function payBookingController(req, res) {
  const { bookingId, outcome = "success" } = req.body ?? {};
  if (typeof bookingId !== "string" || !validUuid(bookingId)) {
    throw new AppError(400, "A valid bookingId is required");
  }
  if (outcome !== "success" && outcome !== "failure") {
    throw new AppError(400, "outcome must be success or failure");
  }
  const payment = await payBooking({
    userId: req.user.id,
    bookingId,
    outcome,
  });
  return res.status(200).json({
    success: true,
    message:
      payment.status === "SUCCESS" ? "Payment confirmed" : "Payment failed",
    data: payment,
  });
}
