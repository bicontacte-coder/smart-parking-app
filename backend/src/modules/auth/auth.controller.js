import { AppError } from "../../errors/AppError.js";
import { registerUser, loginUser } from "./auth.service.js";
export async function registerUserController(req, res) {
  const { fullName, email, password } = req.body;

  // validate required fields
  if (
    typeof fullName !== "string" ||
    typeof email !== "string" ||
    typeof password !== "string" ||
    !fullName.trim() ||
    !email.trim() ||
    !password.trim()
  ) {
    throw new AppError(
      400,
      "A valid fullname, email and password are required",
    );
  }

  const normisedFullName = fullName.trim();
  const normisedEmail = email.trim().toLowerCase();

  try {
    // Register user
    const user = await registerUser({
      fullName: normisedFullName,
      email: normisedEmail,
      password: password,
    });

    return res.status(201).json({
      success: true,
      message: "Account created successfully",
      data: user,
    });
  } catch (error) {
    if (error.code === "23505") {
      throw new AppError(409, "Email already exists");
    }
    throw error;
  }
}

export async function loginUserController(req, res) {
  const { email, password } = req.body;

  // validate required fields
  if (
    typeof email !== "string" ||
    typeof password !== "string" ||
    !email.trim() ||
    !password.trim()
  ) {
    throw new AppError(400, "A valid email and password are required");
  }

  const normisedEmail = email.trim().toLowerCase();

  // Login user
  const result = await loginUser({
    email: normisedEmail,
    password,
  });

  return res.status(200).json({
    success: true,
    message: "Login successful",
    data: result,
  });
}

export function getCurrentUserController(req, res) {
  return res.status(200).json({
    success: true,
    data: {
      id: req.user.id,
      email: req.user.email,
    },
  });
}
