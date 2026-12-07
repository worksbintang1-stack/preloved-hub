const db = require('../config/database');
require('dotenv').config();

console.log('🔧 Setting up Aiven Database...');
console.log('Connected to:', process.env.DB_HOST);
console.log('Database:', process.env.DB_NAME);

async function setupDatabase() {
  try {
    // Create users table
    console.log('\n📋 Creating users table...');
    await db.query(`
      CREATE TABLE IF NOT EXISTS users (
        id INT AUTO_INCREMENT PRIMARY KEY,
        name VARCHAR(255) NOT NULL,
        email VARCHAR(255) UNIQUE NOT NULL,
        password VARCHAR(255) NOT NULL,
        role ENUM('customer', 'admin') DEFAULT 'customer',
        phone VARCHAR(20),
        address TEXT,
        createdAt TIMESTAMP DEFAULT CURRENT_TIMESTAMP
      )
    `);
    console.log('✅ Users table created');

    // Create products table
    console.log('📋 Creating products table...');
    await db.query(`
      CREATE TABLE IF NOT EXISTS products (
        id INT AUTO_INCREMENT PRIMARY KEY,
        name VARCHAR(255) NOT NULL,
        description TEXT,
        price DECIMAL(10, 2) NOT NULL,
        stock INT DEFAULT 0,
        category VARCHAR(100),
        imageUrl VARCHAR(500),
        createdAt TIMESTAMP DEFAULT CURRENT_TIMESTAMP,
        updatedAt TIMESTAMP DEFAULT CURRENT_TIMESTAMP ON UPDATE CURRENT_TIMESTAMP
      )
    `);
    console.log('✅ Products table created');

    // Create orders table
    console.log('📋 Creating orders table...');
    await db.query(`
      CREATE TABLE IF NOT EXISTS orders (
        id INT AUTO_INCREMENT PRIMARY KEY,
        userId INT NOT NULL,
        productId INT NOT NULL,
        quantity INT NOT NULL,
        totalPrice DECIMAL(10, 2) NOT NULL,
        customerName VARCHAR(255) NOT NULL,
        customerPhone VARCHAR(20) NOT NULL,
        shippingAddress TEXT NOT NULL,
        status ENUM('pending', 'processing', 'completed', 'cancelled') DEFAULT 'pending',
        createdAt TIMESTAMP DEFAULT CURRENT_TIMESTAMP,
        FOREIGN KEY (userId) REFERENCES users(id) ON DELETE CASCADE,
        FOREIGN KEY (productId) REFERENCES products(id) ON DELETE CASCADE
      )
    `);
    console.log('✅ Orders table created');

    // Create order_items table (for future use)
    console.log('📋 Creating order_items table...');
    await db.query(`
      CREATE TABLE IF NOT EXISTS order_items (
        id INT AUTO_INCREMENT PRIMARY KEY,
        orderId INT NOT NULL,
        productId INT NOT NULL,
        quantity INT NOT NULL,
        price DECIMAL(10, 2) NOT NULL,
        FOREIGN KEY (orderId) REFERENCES orders(id) ON DELETE CASCADE,
        FOREIGN KEY (productId) REFERENCES products(id) ON DELETE CASCADE
      )
    `);
    console.log('✅ Order_items table created');

    // Create default admin user
    console.log('\n👤 Creating default admin user...');
    const bcrypt = require('bcryptjs');
    const hashedPassword = await bcrypt.hash('admin123', 10);
    
    try {
      await db.query(`
        INSERT INTO users (name, email, password, role) 
        VALUES (?, ?, ?, ?)
      `, ['Admin User', 'admin@test.com', hashedPassword, 'admin']);
      console.log('✅ Default admin created: admin@test.com / admin123');
    } catch (err) {
      if (err.code === 'ER_DUP_ENTRY') {
        console.log('ℹ️  Admin user already exists');
      } else {
        throw err;
      }
    }

    // Create default customer user
    console.log('👤 Creating default customer user...');
    const customerPassword = await bcrypt.hash('customer123', 10);
    
    try {
      await db.query(`
        INSERT INTO users (name, email, password, role) 
        VALUES (?, ?, ?, ?)
      `, ['Customer User', 'customer@test.com', customerPassword, 'customer']);
      console.log('✅ Default customer created: customer@test.com / customer123');
    } catch (err) {
      if (err.code === 'ER_DUP_ENTRY') {
        console.log('ℹ️  Customer user already exists');
      } else {
        throw err;
      }
    }

    console.log('\n🎉 Database setup completed successfully!');
    console.log('\n📊 Summary:');
    console.log('   ✓ 4 tables created (users, products, orders, order_items)');
    console.log('   ✓ 2 default users created');
    console.log('   ✓ Database ready for use!');
    console.log('\n🔑 Login credentials:');
    console.log('   Admin:    admin@test.com / admin123');
    console.log('   Customer: customer@test.com / customer123');
    
    process.exit(0);
  } catch (error) {
    console.error('❌ Error setting up database:', error.message);
    console.error(error);
    process.exit(1);
  }
}

setupDatabase();
