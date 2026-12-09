ALTER TABLE bookings
  ALTER COLUMN start_time DROP NOT NULL,
  ALTER COLUMN end_time DROP NOT NULL;

ALTER TABLE bookings
  ADD CONSTRAINT confirmed_booking_requires_times
  CHECK (
    status NOT IN ('CONFIRMED', 'COMPLETED')
    OR (
      start_time IS NOT NULL
      AND end_time IS NOT NULL
    )
  );