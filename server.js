require('dotenv').config();
const express = require('express');
const cors = require('cors');

const app = express();
const PORT = process.env.PORT || 3000;

// Middleware
app.use(cors());
app.use(express.json());

// Health check
app.get('/health', (req, res) => {
    res.json({
        status: 'ok',
        timestamp: new Date().toISOString(),
        message: 'Backend pembayaran ready!'
    });
});

// Test endpoint
app.get('/test', (req, res) => {
    res.json({
        message: 'API bekerja!',
        port: PORT,
        environment: process.env.NODE_ENV
    });
});

// Dummy create order
app.post('/api/orders/create', (req, res) => {
    console.log('📦 Order received:', req.body);
    
    res.json({
        success: true,
        message: 'Pesanan diterima',
        data: {
            order_id: req.body.pesanan_id,
            backend_order_id: `ORD-${Date.now()}`,
            status: 'MENUNGGU_PEMBAYARAN',
            payment_data: {
                qr_string: 'DUMMY_QR_CODE_FOR_TESTING',
                message: 'Ini QR dummy untuk testing'
            }
        }
    });
});

// Start server
app.listen(PORT, () => {
    console.log('='.repeat(50));
    console.log(`🚀 SERVER BERJALAN DI PORT ${PORT}`);
    console.log(`🌐 Health check: http://localhost:${PORT}/health`);
    console.log(`🔧 Environment: ${process.env.NODE_ENV}`);
    console.log(`📁 Database: ${process.env.DATABASE_URL}`);
    console.log('='.repeat(50));
    console.log('✅ BACKEND SIAP DIGUNAKAN!');
});
