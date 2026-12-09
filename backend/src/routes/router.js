import { Router } from "express";
import authRouter from "../modules/auth/auth.routes.js";
import paymentRouter from "../modules/payments/payment.routes.js";
const apiRouter = Router();

apiRouter.use("/auth", authRouter);
apiRouter.use("/payments", paymentRouter);

export default apiRouter;
