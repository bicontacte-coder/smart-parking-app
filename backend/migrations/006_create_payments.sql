CREATE TABLE payments (
    id UUID PRIMARY KEY DEFAULT gen_random_uuid(),
    
    booking_id UUID NOT NULL
        REFERENCES bookings(id) ON DELETE CASCADE,
    
    amount NUMERIC(10, 2) NOT NULL
        CHECK(amount >= 0),

    method VARCHAR(30) NOT NULL
        CHECK(method in ('SIMULATED_CARD')),
    
    status VARCHAR(20) NOT NULL DEFAULT 'PENDING'
        CHECK(status IN (
            'PENDING',
            'SUCCESS',
            'FAILED'
        )),
    
    created_at TIMESTAMPTZ NOT NULL DEFAULT NOW()
);

CREATE UNIQUE INDEX unique_successful_payment_per_booking
    ON payments(booking_id)
WHERE status = 'SUCCESS';