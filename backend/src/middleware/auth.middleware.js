import jwt from "jsonwebtoken";
import { env } from "../config/env.js";
import { AppError } from "../errors/AppError.js";

export function authMiddleware(req, res, next) {
  const authHeader = req.headers.authorization;

  if (!authHeader || !authHeader.startsWith("Bearer ")) {
    throw new AppError(401, "unauthorized");
  }

  const token = authHeader.slice(7);

  if (!token) {
    throw new AppError(401, "unauthorized");
  }

  let decoded;
  try {
    decoded = jwt.verify(token, env.jwtSecret);
  } catch (error) {
    throw new AppError(401, "Invalid or expired token");
  }

  req.user = decoded;
  next();
}
