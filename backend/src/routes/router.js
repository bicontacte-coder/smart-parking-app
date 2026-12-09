import { Router } from "express";
import authRouter from "../modules/auth/auth.routes.js";
import parkingsRouter from "../modules/parkings/parkings.routes.js";
const apiRouter = Router();

apiRouter.use("/auth", authRouter);
apiRouter.use("/parkings", parkingsRouter);

export default apiRouter;
