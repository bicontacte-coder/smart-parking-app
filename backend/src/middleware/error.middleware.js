import { AppError } from "../errors/AppError.js";

export function errorMiddleware(error, _req, res, next) {
  if (res.headersSent) {
    return next(error);
  }

  if (error instanceof AppError) {
    return res.status(error.statusCode).json({
      success: false,
      message: error.message,
    });
  }

  console.log(error);

  return res.status(500).json({
    success: false,
    message: "Internal server error",
  });
}
