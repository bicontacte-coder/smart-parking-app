CREATE TABLE parking_spots (
    id UUID PRIMARY KEY DEFAULT gen_random_uuid(),
    
    parking_id UUID NOT NULL
        REFERENCES parkings(id) ON DELETE CASCADE,

    spot_number VARCHAR(20) NOT NULL,

    is_reserved BOOLEAN NOT NULL DEFAULT FALSE,

    created_at TIMESTAMPTZ NOT NULL DEFAULT now(),
    updated_at TIMESTAMPTZ NOT NULL DEFAULT now(),

    UNIQUE(parking_id, spot_number)
);