CREATE TABLE parkings (
    id UUID PRIMARY KEY DEFAULT gen_random_uuid(),

    osm_type VARCHAR(10)
        CHECK(osm_type IN ('node', 'way', 'relation')),
    
    osm_id BIGINT,
    
    name VARCHAR(150),
    address TEXT,
    
    latitude DOUBLE PRECISION NOT NULL
        CHECK(latitude BETWEEN -90 AND 90),
    
    longitude DOUBLE PRECISION NOT NULL
        CHECK(longitude BETWEEN -180 AND 180),
    
    price_per_hour NUMERIC(10,2)
        CHECK (price_per_hour > 0),
    
    rating NUMERIC(2,1)
        CHECK (rating BETWEEN 0 AND 5),
    
    image_url TEXT,
    
    created_at TIMESTAMPTZ NOT NULL DEFAULT now(),
    updated_at TIMESTAMPTZ NOT NULL DEFAULT now(),

    UNIQUE (osm_type, osm_id),

    CHECK((osm_type IS NULL) = (osm_id IS NULL))
);