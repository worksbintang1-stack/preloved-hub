const mysql = require('mysql2');
require('dotenv').config();

// Create connection pool with SSL support for Aiven
const pool = mysql.createPool({
  host: process.env.DB_HOST,
  port: process.env.DB_PORT || 3306,
  user: process.env.DB_USER,
  password: process.env.DB_PASSWORD,
  database: process.env.DB_NAME,
  ssl: process.env.DB_SSL === 'true' ? {
    rejectUnauthorized: false
  } : false,
  waitForConnections: true,
  connectionLimit: 10,
  queueLimit: 0,
  connectTimeout: 20000
});

// Get promise-based connection
const promisePool = pool.promise();

// Test connection
pool.getConnection((err, connection) => {
  if (err) {
    console.error('❌ Database connection error:', err.message);
    console.error('   Host:', process.env.DB_HOST);
    console.error('   Port:', process.env.DB_PORT);
    console.error('   User:', process.env.DB_USER);
    console.error('   Database:', process.env.DB_NAME);
  } else {
    console.log('✅ Database connected successfully');
    console.log('   Connected to:', process.env.DB_HOST);
    console.log('   Database:', process.env.DB_NAME);
    connection.release();
  }
});

module.exports = promisePool;
