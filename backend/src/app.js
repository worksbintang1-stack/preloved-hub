const express = require('express');
const cors = require('cors');
require('dotenv').config();

const authRoutes = require('./routes/authRoutes');
const productRoutes = require('./routes/productRoutes');
const orderRoutes = require('./routes/orderRoutes');
const userRoutes = require('./routes/userRoutes');
const uploadRoutes = require('../routes/upload');
const proxyImageRoutes = require('../routes/proxy-image');

const app = express();
const PORT = process.env.PORT || 3000;

// Middleware
app.use(cors({
  origin: '*', // Allow all origins untuk development
  credentials: true
}));
app.use(express.json());
app.use(express.urlencoded({ extended: true }));

// Routes
app.use('/api/auth', authRoutes);
app.use('/api/products', productRoutes);
app.use('/api/orders', orderRoutes);
app.use('/api/users', userRoutes);
app.use('/api/upload', uploadRoutes);
app.use('/api/proxy-image', proxyImageRoutes);

// Health check endpoint
app.get('/health', (req, res) => {
  res.json({ 
    success: true, 
    message: 'Backend PRELOVED HUB berjalan dengan baik',
    timestamp: new Date().toISOString()
  });
});

// Root endpoint
app.get('/', (req, res) => {
  res.json({ 
    success: true, 
    message: 'Selamat datang di API PRELOVED HUB',
    version: '1.0.0'
  });
});

// 404 handler
app.use((req, res) => {
  res.status(404).json({ 
    success: false, 
    message: 'Endpoint tidak ditemukan' 
  });
});

// Error handler
app.use((err, req, res, next) => {
  console.error('Error:', err);
  res.status(err.status || 500).json({ 
    success: false, 
    message: err.message || 'Terjadi kesalahan server' 
  });
});

// Start server
app.listen(PORT, () => {
  console.log(`🚀 Server berjalan di http://localhost:${PORT}`);
  console.log(`📚 API Documentation:`);
  console.log(`   - Health: GET http://localhost:${PORT}/health`);
  console.log(`   - Auth: POST http://localhost:${PORT}/api/auth/register`);
  console.log(`   - Auth: POST http://localhost:${PORT}/api/auth/login`);
  console.log(`   - Products: GET http://localhost:${PORT}/api/products`);
  console.log(`   - Orders: GET http://localhost:${PORT}/api/orders`);
  console.log(`   - Users: GET http://localhost:${PORT}/api/users/profile`);
});

module.exports = app;
