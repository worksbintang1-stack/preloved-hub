const db = require('../config/database');

// Create new order
const createOrder = async (req, res) => {
  let connection;
  
  try {
    const { items, address } = req.body;
    const userId = req.user.userId;

    // Validation
    if (!items || items.length === 0) {
      return res.status(400).json({ 
        success: false, 
        message: 'Items harus diisi' 
      });
    }

    if (!address) {
      return res.status(400).json({ 
        success: false, 
        message: 'Alamat pengiriman harus diisi' 
      });
    }

    // Get connection for transaction
    connection = await db.getConnection();
    await connection.beginTransaction();

    let totalPrice = 0;

    // Validate all products and calculate total
    for (const item of items) {
      const [products] = await connection.query(
        'SELECT price, stock FROM products WHERE id = ?',
        [item.product_id]
      );

      if (products.length === 0) {
        await connection.rollback();
        return res.status(404).json({ 
          success: false, 
          message: `Produk dengan ID ${item.product_id} tidak ditemukan` 
        });
      }

      if (products[0].stock < item.quantity) {
        await connection.rollback();
        return res.status(400).json({ 
          success: false, 
          message: `Stok produk ID ${item.product_id} tidak mencukupi` 
        });
      }

      totalPrice += products[0].price * item.quantity;
    }

    // Create order
    const [orderResult] = await connection.query(
      'INSERT INTO orders (user_id, total_price, address, status) VALUES (?, ?, ?, ?)',
      [userId, totalPrice, address, 'menunggu konfirmasi']
    );

    const orderId = orderResult.insertId;

    // Create order items and update stock
    for (const item of items) {
      const [products] = await connection.query(
        'SELECT price FROM products WHERE id = ?',
        [item.product_id]
      );

      // Insert order item
      await connection.query(
        'INSERT INTO order_items (order_id, product_id, quantity, price) VALUES (?, ?, ?, ?)',
        [orderId, item.product_id, item.quantity, products[0].price]
      );

      // Update product stock
      await connection.query(
        'UPDATE products SET stock = stock - ? WHERE id = ?',
        [item.quantity, item.product_id]
      );
    }

    // Commit transaction
    await connection.commit();

    res.status(201).json({ 
      success: true, 
      message: 'Pesanan berhasil dibuat',
      data: {
        orderId,
        totalPrice,
        address,
        status: 'menunggu konfirmasi'
      }
    });

  } catch (error) {
    if (connection) await connection.rollback();
    console.error('Create order error:', error);
    res.status(500).json({ 
      success: false, 
      message: 'Terjadi kesalahan saat membuat pesanan' 
    });
  } finally {
    if (connection) connection.release();
  }
};

// Get all orders (with items detail)
const getAllOrders = async (req, res) => {
  try {
    let query = `
      SELECT 
        o.id,
        o.user_id,
        o.total_price,
        o.address,
        o.status,
        u.name as customer_name,
        u.email as customer_email
      FROM orders o
      JOIN users u ON o.user_id = u.id
    `;
    let params = [];

    // If user is customer, only show their orders
    if (req.user.role === 'customer') {
      query += ' WHERE o.user_id = ?';
      params.push(req.user.userId);
    }

    query += ' ORDER BY o.id DESC';

    const [orders] = await db.query(query, params);

    // Get items for each order
    for (let order of orders) {
      const [items] = await db.query(
        `SELECT 
          oi.id,
          oi.product_id,
          oi.quantity,
          oi.price,
          p.name as product_name,
          p.image_url as product_image,
          p.category as product_category
        FROM order_items oi
        JOIN products p ON oi.product_id = p.id
        WHERE oi.order_id = ?`,
        [order.id]
      );
      
      order.items = items;
    }

    res.json({ 
      success: true, 
      data: orders 
    });

  } catch (error) {
    console.error('Get orders error:', error);
    res.status(500).json({ 
      success: false, 
      message: 'Terjadi kesalahan saat mengambil data pesanan' 
    });
  }
};

// Get single order by ID
const getOrderById = async (req, res) => {
  try {
    const { id } = req.params;

    const [orders] = await db.query(
      `SELECT 
        o.id,
        o.user_id,
        o.total_price,
        o.address,
        o.status,
        u.name as customer_name,
        u.email as customer_email
      FROM orders o
      JOIN users u ON o.user_id = u.id
      WHERE o.id = ?`,
      [id]
    );

    if (orders.length === 0) {
      return res.status(404).json({ 
        success: false, 
        message: 'Pesanan tidak ditemukan' 
      });
    }

    const order = orders[0];

    // Check if customer is trying to access other's order
    if (req.user.role === 'customer' && order.user_id !== req.user.userId) {
      return res.status(403).json({ 
        success: false, 
        message: 'Anda tidak memiliki akses ke pesanan ini' 
      });
    }

    // Get order items
    const [items] = await db.query(
      `SELECT 
        oi.id,
        oi.product_id,
        oi.quantity,
        oi.price,
        p.name as product_name,
        p.image_url as product_image,
        p.category as product_category
      FROM order_items oi
      JOIN products p ON oi.product_id = p.id
      WHERE oi.order_id = ?`,
      [id]
    );

    order.items = items;

    res.json({ 
      success: true, 
      data: order 
    });

  } catch (error) {
    console.error('Get order error:', error);
    res.status(500).json({ 
      success: false, 
      message: 'Terjadi kesalahan saat mengambil data pesanan' 
    });
  }
};

// Update order status (Admin only)
const updateOrderStatus = async (req, res) => {
  try {
    const { id } = req.params;
    const { status } = req.body;

    // Validation
    const validStatuses = ['menunggu konfirmasi', 'diproses', 'dikirim', 'selesai', 'dibatalkan'];
    if (!status || !validStatuses.includes(status)) {
      return res.status(400).json({ 
        success: false, 
        message: 'Status tidak valid' 
      });
    }

    // Check if order exists
    const [existingOrder] = await db.query(
      'SELECT id FROM orders WHERE id = ?',
      [id]
    );

    if (existingOrder.length === 0) {
      return res.status(404).json({ 
        success: false, 
        message: 'Pesanan tidak ditemukan' 
      });
    }

    // Update status
    await db.query(
      'UPDATE orders SET status = ? WHERE id = ?',
      [status, id]
    );

    res.json({ 
      success: true, 
      message: 'Status pesanan berhasil diupdate' 
    });

  } catch (error) {
    console.error('Update order status error:', error);
    res.status(500).json({ 
      success: false, 
      message: 'Terjadi kesalahan saat mengupdate status pesanan' 
    });
  }
};

// Cancel order (Customer can cancel their own pending orders)
const cancelOrder = async (req, res) => {
  let connection;
  
  try {
    const { id } = req.params;

    // Get order
    const [orders] = await db.query(
      'SELECT * FROM orders WHERE id = ?',
      [id]
    );

    if (orders.length === 0) {
      return res.status(404).json({ 
        success: false, 
        message: 'Pesanan tidak ditemukan' 
      });
    }

    const order = orders[0];

    // Check authorization
    if (req.user.role === 'customer' && order.user_id !== req.user.userId) {
      return res.status(403).json({ 
        success: false, 
        message: 'Anda tidak memiliki akses untuk membatalkan pesanan ini' 
      });
    }

    // Can only cancel pending orders
    if (order.status !== 'menunggu konfirmasi') {
      return res.status(400).json({ 
        success: false, 
        message: 'Hanya pesanan dengan status "menunggu konfirmasi" yang dapat dibatalkan' 
      });
    }

    // Start transaction to restore stock
    connection = await db.getConnection();
    await connection.beginTransaction();

    // Get order items
    const [items] = await connection.query(
      'SELECT product_id, quantity FROM order_items WHERE order_id = ?',
      [id]
    );

    // Restore stock for each item
    for (const item of items) {
      await connection.query(
        'UPDATE products SET stock = stock + ? WHERE id = ?',
        [item.quantity, item.product_id]
      );
    }

    // Update order status
    await connection.query(
      'UPDATE orders SET status = ? WHERE id = ?',
      ['dibatalkan', id]
    );

    await connection.commit();

    res.json({ 
      success: true, 
      message: 'Pesanan berhasil dibatalkan' 
    });

  } catch (error) {
    if (connection) await connection.rollback();
    console.error('Cancel order error:', error);
    res.status(500).json({ 
      success: false, 
      message: 'Terjadi kesalahan saat membatalkan pesanan' 
    });
  } finally {
    if (connection) connection.release();
  }
};

module.exports = {
  createOrder,
  getAllOrders,
  getOrderById,
  updateOrderStatus,
  cancelOrder
};
