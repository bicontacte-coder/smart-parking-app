import { Router } from "express";
import { getParkings, getSpots } from "./parkings.controller.js";

const router = Router();
router.get("/", getParkings);
router.get("/:id/spots", getSpots);

export default router;