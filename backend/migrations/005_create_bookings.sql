CREATE TABLE bookings(
    id UUID PRIMARY KEY DEFAULT gen_random_uuid(),
    
    user_id UUID NOT NULL
        REFERENCES users(id) ON DELETE CASCADE,

    parking_spot_id UUID NOT NULL
        REFERENCES parking_spots(id) ON DELETE CASCADE,
        
    start_time TIMESTAMPTZ NOT NULL,
    end_time TIMESTAMPTZ NOT NULL,

    duration_minutes INTEGER NOT NULL
        CHECK(duration_minutes > 0),
    
    total_price NUMERIC(10, 2) NOT NULL
        CHECK(total_price >= 0),
    
    status VARCHAR(20) NOT NULL DEFAULT 'PENDING'
        CHECK(
            status IN (
                'PENDING',
                'CONFIRMED',
                'CANCELLED',
                'EXPIRED',
                'COMPLETED'
            )
        ),

    hold_expires_at TIMESTAMPTZ,

    created_at TIMESTAMPTZ NOT NULL DEFAULT NOW(),
    updated_at TIMESTAMPTZ NOT NULL DEFAULT NOW(),

    CHECK(end_time > start_time)
)