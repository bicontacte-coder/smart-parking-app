const fs = require('fs');
const path = require('path');

const backup = require('./parkings_oujda.json');
const cacheDir = path.join(__dirname, 'cache');

fs.mkdirSync(cacheDir, { recursive: true });

//----------------------------- Overpass API
async function getParkings(lat, lon) {
    const latitude = lat.toFixed(2);
    const longitude = lon.toFixed(2);

    const file = path.join(
        cacheDir, `${latitude}_${longitude}.json`
    );

    //----------------------------- Cache
    if (fs.existsSync(file)) {
        const age = Date.now() - fs.statSync(file).mtimeMs;

        if (age < 86400000) {
            return JSON.parse(fs.readFileSync(file, 'utf8'));
        }
    }

    //----------------------------- Dynamic Search
    try {
        const query = `
            [out:json][timeout:25];
            nwr["amenity"="parking"]
            (around:6000,${latitude},${longitude});
            out center;
        `;

        const response = await fetch(
            'https://overpass.private.coffee/api/interpreter',
            {
                method: 'POST',
                headers: {
                    'User-Agent': 'SmartParking-UniversityProject/1.0'
                },
                body: new URLSearchParams({ data: query }),
                signal: AbortSignal.timeout(30000)
            }
        );

        if (!response.ok) {
            throw new Error(`HTTP ${response.status}`);
        }

        const data = await response.json();

        if (!Array.isArray(data.elements) || data.remark) {
            throw new Error('Invalid Overpass data');
        }

        fs.writeFileSync(file, JSON.stringify(data));

        console.log('Source: Overpass API');
        return data;

    } catch (error) {
        console.log('Overpass unavailable:', error.message);

        if (fs.existsSync(file)) {
            return JSON.parse(fs.readFileSync(file, 'utf8'));
        }

        if (Math.abs(lat - 34.6814) < 0.04 &&
            Math.abs(lon + 1.9086) < 0.04) {
            console.log('Source: Oujda backup');
            return backup;
        }

        throw new Error('No parking data available');
    }
}

module.exports = { getParkings };
