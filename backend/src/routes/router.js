import { Router } from "express";
import authRouter from "../modules/auth/auth.routes.js";
import paymentRouter from "../modules/payments/payment.routes.js";
import parkingRouter from "../modules/parkings/parkings.routes.js";
import bookingsRouter from "../modules/booking/bookings.routes.js";
import profileRouter from "../modules/profile/profile.routes.js";

const apiRouter = Router();

apiRouter.use("/auth", authRouter);
apiRouter.use("/payments", paymentRouter);
apiRouter.use("/parkings", parkingRouter);
apiRouter.use("/bookings", bookingsRouter);
apiRouter.use("/profile", profileRouter);

export default apiRouter;
