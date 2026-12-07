const express = require('express');
const app = express();
const PORT = 3000;

//----------------------------- API Test
app.get('/api/test', (req, res) => {
    res.json({
        message: 'Smart Parking Server is running!'
    });
});

//----------------------------- Start Server
app.listen(PORT, '127.0.0.1', () => {
    console.log(`Server running on port ${PORT}`);
});
