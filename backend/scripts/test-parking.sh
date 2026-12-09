
#!/usr/bin/env bash

set -Eeuo pipefail

# Configuration
BASE_URL="http://localhost:3002/api"
LAT="${LAT:-34.6814}"
LON="${LON:--1.9086}"

CONTAINER="smartParking_postgres"
DB_USER="smartParking_user"
DB_NAME="smartParking"

PASSED=0
FAILED=0

TMP_DIR=$(mktemp -d)
trap 'rm -rf "$TMP_DIR"' EXIT

pass() {
    echo "✅ PASS: $1"
    ((PASSED+=1))
}

fail() {
    echo "❌ FAIL: $1"
    ((FAILED+=1))
}

echo "======================================"
echo "     SMART PARKING AUTOMATED TEST"
echo "======================================"

# Check server availability
echo
echo "[1] Checking Backend..."

if ! curl -sS "$BASE_URL/parkings?lat=$LAT&lon=$LON" \
    -o "$TMP_DIR/parkings.json" \
    -w "%{http_code}" > "$TMP_DIR/status"; then
    echo "Backend is not reachable."
    exit 1
fi

STATUS=$(cat "$TMP_DIR/status")

if [[ "$STATUS" == "200" ]]; then
    pass "Parking API responds with HTTP 200"
else
    fail "Parking API returned HTTP $STATUS"
    exit 1
fi

# Validate parking response
echo
echo "[2] Checking parking response..."

PARKING_COUNT=$(node -e "
const data = require('$TMP_DIR/parkings.json');
if (!Array.isArray(data)) process.exit(1);
console.log(data.length);
")

if (( PARKING_COUNT > 0 )); then
    pass "Received $PARKING_COUNT parking(s)"
else
    fail "No parking returned"
    exit 1
fi

# Extract first parking ID
PARKING_ID=$(node -e "
const data = require('$TMP_DIR/parkings.json');
console.log(data[0].id);
")

node - "$TMP_DIR/parkings.json" <<'NODE'
const fs = require("fs");
const data = JSON.parse(fs.readFileSync(process.argv[2], "utf8"));

const required = [
  "id", "name", "latitude", "longitude",
  "price", "rating", "distance",
  "totalSpots", "availableSpots"
];

for (const parking of data) {
  for (const field of required) {
    if (parking[field] === undefined || parking[field] === null) {
      console.error(`Missing field: ${field}`);
      process.exit(1);
    }
  }

  if (parking.availableSpots > parking.totalSpots) {
    console.error("Invalid availability count");
    process.exit(1);
  }
}
NODE

if [[ $? -eq 0 ]]; then
    pass "Parking response contains valid fields"
else
    fail "Invalid parking response"
fi

# Check database persistence
echo
echo "[3] Checking PostgreSQL..."

DB_PARKING_COUNT=$(docker exec "$CONTAINER" \
    psql -U "$DB_USER" -d "$DB_NAME" -Atc \
    "SELECT COUNT(*) FROM parkings WHERE id = '$PARKING_ID';")

if [[ "$DB_PARKING_COUNT" == "1" ]]; then
    pass "Parking exists in PostgreSQL"
else
    fail "Parking was not persisted"
fi

DB_SPOT_COUNT=$(docker exec "$CONTAINER" \
    psql -U "$DB_USER" -d "$DB_NAME" -Atc \
    "SELECT COUNT(*) FROM parking_spots WHERE parking_id = '$PARKING_ID';")

if [[ "$DB_SPOT_COUNT" == "20" ]]; then
    pass "20 parking spots created in PostgreSQL"
else
    fail "Expected 20 spots, found $DB_SPOT_COUNT"
fi

# Test individual parking spots endpoint
echo
echo "[4] Checking Parking Spots API..."

if ! curl -sS \
    "$BASE_URL/parkings/$PARKING_ID/spots" \
    -o "$TMP_DIR/spots.json" \
    -w "%{http_code}" > "$TMP_DIR/spots_status"; then
    fail "Parking Spots API request failed"
else
    SPOTS_STATUS=$(cat "$TMP_DIR/spots_status")

    if [[ "$SPOTS_STATUS" == "200" ]]; then
        pass "Parking Spots API responds with HTTP 200"
    else
        fail "Parking Spots API returned HTTP $SPOTS_STATUS"
    fi

    SPOT_COUNT=$(node -e "
    const data = require('$TMP_DIR/spots.json');
    if (!Array.isArray(data)) process.exit(1);
    console.log(data.length);
    ")

    if [[ "$SPOT_COUNT" == "20" ]]; then
        pass "Parking Spots API returns 20 spots"
    else
        fail "Expected 20 spots, found $SPOT_COUNT"
    fi
fi

# Test invalid GPS coordinates
echo
echo "[5] Checking input validation..."

INVALID_STATUS=$(curl -sS -o "$TMP_DIR/invalid.json" \
    -w "%{http_code}" \
    "$BASE_URL/parkings?lat=999&lon=999")

if [[ "$INVALID_STATUS" == "400" ]]; then
    pass "Invalid GPS coordinates rejected with HTTP 400"
else
    fail "Expected HTTP 400, received $INVALID_STATUS"
fi

# Summary
echo
echo "======================================"
echo "             TEST SUMMARY"
echo "======================================"
echo "Passed: $PASSED"
echo "Failed: $FAILED"
echo "======================================"

if (( FAILED > 0 )); then
    exit 1
fi

echo "All parking tests passed!"
