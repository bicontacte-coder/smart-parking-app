import { AppError } from "../../errors/AppError.js";
import { payBooking } from "./payment.service.js";
const UUID =
  /^[0-9a-f]{8}-[0-9a-f]{4}-[1-8][0-9a-f]{3}-[89ab][0-9a-f]{3}-[0-9a-f]{12}$/i;
export async function payBookingController(req, res) {
  const { bookingId, outcome = "success" } = req.body;
  if (typeof bookingId !== "string" || !UUID.test(bookingId)) {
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
