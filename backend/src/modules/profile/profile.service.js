import { AppError } from "../../errors/AppError.js";
import { pool } from "../../config/db.js";

export async function getProfile({ userId }) {
  const result = await pool.query(
    `
    SELECT id, full_name, email, phone, created_at
    FROM users
    WHERE id = $1
    `,
    [userId],
  );

  if (result.rows.length === 0) {
    throw new AppError(404, "User not found");
  }

  return result.rows[0];
}

export async function updateProfile({ userId, fullName, phone }) {
  if (fullName === undefined && phone === undefined) {
    throw new AppError(400, "At least one field is required");
  }

  if (
    fullName !== undefined &&
    (typeof fullName !== "string" || !fullName.trim())
  ) {
    throw AppError(400, "Full name must not be empty");
  }

  if (phone !== undefined && phone !== null && typeof phone !== "string") {
    throw new AppError(400, "Phone must be a string or null");
  }
  const result = await pool.query(
    `
    UPDATE users
    SET
        full_name = COALESCE($2, full_name),
        phone = CASE WHEN $3 THEN $4 ELSE phone END,
        updated_at = NOW()
    WHERE id = $1
    RETURNING id, full_name, email, phone, created_at, updated_at
    `,
    [
      userId,
      fullName === undefined ? null : fullName.trim(),
      phone !== undefined,
      phone === undefined || phone === null ? null : phone.trim(),
    ],
  );

  if (result.rows.length === 0) {
    throw new AppError(404, "User not found");
  }

  return result.rows[0];
}
