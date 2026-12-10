import { Router } from "express";
import { authMiddleware } from "../../middleware/auth.middleware.js";
import {
  getProfileController,
  updateProfileController,
} from "./profile.controller.js";

const profileRouter = Router();

profileRouter.get("/", authMiddleware, getProfileController);
profileRouter.patch("/", authMiddleware, updateProfileController);

export default profileRouter;
