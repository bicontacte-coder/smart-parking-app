import "dotenv/config";

const databaseUrl = process.env.DATABASE_URL;
const port = Number(process.env.PORT ?? 3002);
const jwtSecret = process.env.JWT_SECRET;
const jwtExpiresIn = process.env.JWT_EXPIRES_IN ?? "15m";

if (!databaseUrl) {
  throw new Error("DATABASE_URL is not defined");
}

if (!jwtSecret) {
  throw new Error("JWT_SECRET is not defined");
}

if (!Number.isInteger(port) || port < 1 || port > 65535) {
  throw new Error("PORT must be a valid port number");
}

export const env = {
  databaseUrl,
  port,
  jwtSecret,
  jwtExpiresIn,
};
