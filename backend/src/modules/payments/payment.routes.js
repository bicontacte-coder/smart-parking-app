import { Router } from "express";
import { authMiddleware } from "../../middleware/auth.middleware.js";
import { payBookingController } from "./payment.controller.js";
const paymentRouter = Router();
paymentRouter.post("/", authMiddleware, payBookingController);
export default paymentRouter;
