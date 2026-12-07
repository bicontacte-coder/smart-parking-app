const express = require('express');
const { getParkings } = require('./overpass');
const app = express();
const PORT = 3000;

//----------------------------- API Test
app.get('/api/test', (req, res) => {
    res.json({ message: 'Smart Parking Server is running!' });
});

//----------------------------- Distance en KM
function getDistance(lat1, lon1, lat2, lon2) {
    const rad = Math.PI / 180;
    const a =
        Math.sin((lat2 - lat1) * rad / 2) ** 2 +
        Math.cos(lat1 * rad) *
        Math.cos(lat2 * rad) *
        Math.sin((lon2 - lon1) * rad / 2) ** 2;
    return 6371 * 2 * Math.asin(Math.sqrt(a));
}

//----------------------------- API Parkings
app.get('/api/parkings', async (req, res) => {
    const lat = Number(req.query.lat);
    const lon = Number(req.query.lon);
    if (!req.query.lat || !req.query.lon ||
        !Number.isFinite(lat) || !Number.isFinite(lon) ||
        Math.abs(lat) > 90 || Math.abs(lon) > 180) {
        return res.status(400).json({
            message: 'Invalid GPS coordinates'
        });
    }
    try {
        const parkingsData = await getParkings(lat, lon);
        const parkings = parkingsData.elements
            .filter(p => !['private', 'no'].includes(p.tags?.access))
            .map(p => ({
                id: `${p.type}-${p.id}`,
                name: p.tags?.['name:fr'] || p.tags?.name || `Parking ${p.id.toString().slice(-4)}`,
                latitude: p.lat ?? p.center?.lat,
                longitude: p.lon ?? p.center?.lon,
                address: p.tags?.['addr:street'] || `Secteur GPS ${(p.lat ?? p.center.lat).toFixed(3)}, ${(p.lon ?? p.center.lon).toFixed(3)}`,
                price: 3 + p.id % 5,
                totalSpots: 20,
                availableSpots: 5 + p.id % 11,
                rating: (35 + p.id % 16) / 10,
                image: `assets/parking-${1 + p.id % 5}.png`,
                simulated: true
            }))
            .map(p => ({
                ...p,
                distance: getDistance(lat, lon, p.latitude, p.longitude)
            }))
            .filter(p => p.distance <= 5)
            .sort((a, b) => a.distance - b.distance)
            .slice(0, 20);
        res.json(parkings);
    } catch (error) {
        res.status(503).json({
            message: 'Parking data unavailable'
        });
    }
});

//----------------------------- Start Server
app.listen(PORT, '127.0.0.1', () => {
    console.log(`Server running on port ${PORT}`);
});
