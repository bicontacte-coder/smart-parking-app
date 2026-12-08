import jwt from "jsonwebtoken";
import { env } from "../../config/env.js";
import bcrypt from "bcrypt";
import { pool } from "../../config/db.js";
import { AppError } from "../../errors/AppError.js";
export async function registerUser({ fullName, email, password }) {
  // Hash password
  const hashPassword = await bcrypt.hash(password, 12);

  try {
    // CREATE user
    const result = await pool.query(
      `
    INSERT INTO users (full_name, email, password_hash)
    VALUES($1, $2, $3)
    RETURNING id, full_name, email, created_at
    `,
      [fullName, email, hashPassword],
    );

    return result.rows[0];
  } catch (error) {
    if (error instanceof Error) {
      const dbError = error;
      if (
        dbError.code === "23505" &&
        dbError.constraint === "users_email_key"
      ) {
        throw new AppError(409, "Email already exists");
      }
    }

    throw error;
  }
}

export async function loginUser({ email, password }) {
  // Login user
  const result = await pool.query(
    `
    SELECT id, full_name, email, password_hash, created_at
    FROM users
    WHERE email = $1

    `,
    [email],
  );

  const user = result.rows[0];
  if (!user || !user.password_hash) {
    throw new AppError(401, "Invalid email or password");
  }

  const isPasswordValid = await bcrypt.compare(password, user.password_hash);

  if (!isPasswordValid) {
    throw new AppError(401, "Invalid email or password");
  }

  const token = jwt.sign(
    {
      id: user.id,
      email: user.email,
    },
    env.jwtSecret,
    {
      expiresIn: env.jwtExpiresIn,
    },
  );

  return {
    token,
    user: {
      id: user.id,
      fullName: user.full_name,
      email: user.email,
      createdAt: user.created_at,
    },
  };
}
