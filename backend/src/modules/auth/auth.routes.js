import { Router } from "express";
import { authMiddleware } from "../../middleware/auth.middleware.js";
import {
  registerUserController,
  loginUserController,
  getCurrentUserController,
} from "./auth.controller.js";
const authRouter = Router();

authRouter.post("/register", registerUserController);
authRouter.post("/login", loginUserController);
authRouter.get("/me", authMiddleware, getCurrentUserController);

export default authRouter;
