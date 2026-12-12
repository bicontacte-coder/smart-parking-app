// Import required modules
import fs from "node:fs";
import path from "node:path";
import { fileURLToPath } from "node:url";
import backup from "./parkings_oujda.json" with { type: "json" };

// Get current file directory
const __filename = fileURLToPath(import.meta.url);
const __dirname = path.dirname(__filename);

// Create cache directory
const cacheDir = path.join(__dirname, "cache");
fs.mkdirSync(cacheDir, { recursive: true });

// Fetch parking data from Overpass API
export async function getParkings(lat, lon) {
    const localFile = path.join(__dirname, "parkings_morocco.json");
    if (fs.existsSync(localFile)) {
      return JSON.parse(fs.readFileSync(localFile, "utf8"));
    }
  // Round coordinates to reduce cache files
  const latitude = lat.toFixed(2);
  const longitude = lon.toFixed(2);
  // Generate cache file path
  const file = path.join(cacheDir, `${latitude}_${longitude}.json`);

  // Check if cached data exists (24 hours)
  if (fs.existsSync(file)) {
    const age = Date.now() - fs.statSync(file).mtimeMs;

    if (age < 86400000) {
      return JSON.parse(fs.readFileSync(file, "utf8"));
    }
  }

  // Build Overpass QL query (6 km radius)
  const query = `
        [out:json][timeout:25];
        nwr["amenity"="parking"]
        (around:6000,${latitude},${longitude});
        out center;
    `;

  try {
    // Send request to Overpass API
    const response = await fetch(
      "https://overpass.private.coffee/api/interpreter",
      {
        method: "POST",
        headers: {
          "User-Agent": "SmartParking-UniversityProject/1.0",
        },
        body: new URLSearchParams({ data: query }),
        signal: AbortSignal.timeout(30000),
      },
    );

    // Check HTTP response
    if (!response.ok) {
      throw new Error(`HTTP ${response.status}`);
    }

    // Parse API response
    const data = await response.json();

    // Validate returned data
    if (!Array.isArray(data.elements) || data.remark) {
      throw new Error("Invalid Overpass data");
    }

    // Save response to cache
    fs.writeFileSync(file, JSON.stringify(data));

    console.log("Source: Overpass API");
    return data;
  } catch (error) {
    // Handle API errors
    console.log("Overpass unavailable:", error.message);

    // Use cached data if available
    if (fs.existsSync(file)) {
      return JSON.parse(fs.readFileSync(file, "utf8"));
    }

    // Use Oujda backup data when location is near Oujda
    if (Math.abs(lat - 34.6814) < 0.04 && Math.abs(lon + 1.9086) < 0.04) {
      console.log("Source: Oujda backup");
      return backup;
    }

    // Throw error if no data source is available
    throw new Error("No parking data available");
  }
}
