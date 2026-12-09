import { getNearbyParkings, getParkingSpots } from "./parkings.service.js";

export async function getParkings(req, res, next) {
    const lat = Number(req.query.lat);
    const lon = Number(req.query.lon);
    if (!req.query.lat || !req.query.lon ||
        !Number.isFinite(lat) || !Number.isFinite(lon) ||
        Math.abs(lat) > 90 || Math.abs(lon) > 180) {
        return res.status(400).json({
            message: "Invalid GPS coordinates"
        });
    }
    try {
        const parkings = await getNearbyParkings(lat, lon);
        res.json(parkings);
    } catch (error) {
        next(error);
    }
}
// Retrieve parking spot states
export async function getSpots(req, res, next) {
    try {
        const spots = await getParkingSpots(req.params.id);
        res.json(spots);
    } catch (error) {
        next(error);
    }
}