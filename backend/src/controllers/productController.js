const db = require('../config/database');
const { uploadToCloudinary } = require('../middleware/upload');

// Get all products (with optional category filter)
const getAllProducts = async (req, res) => {
  try {
    const { category } = req.query;

    let query = 'SELECT * FROM products';
    let params = [];

    if (category) {
      query += ' WHERE category = ?';
      params.push(category);
    }

    const [products] = await db.query(query, params);

    res.json({ 
      success: true, 
      data: products 
    });

  } catch (error) {
    console.error('Get products error:', error);
    res.status(500).json({ 
      success: false, 
      message: 'Terjadi kesalahan saat mengambil data produk' 
    });
  }
};

// Get single product by ID
const getProductById = async (req, res) => {
  try {
    const { id } = req.params;

    const [products] = await db.query(
      'SELECT * FROM products WHERE id = ?',
      [id]
    );

    if (products.length === 0) {
      return res.status(404).json({ 
        success: false, 
        message: 'Produk tidak ditemukan' 
      });
    }

    res.json({ 
      success: true, 
      data: products[0] 
    });

  } catch (error) {
    console.error('Get product error:', error);
    res.status(500).json({ 
      success: false, 
      message: 'Terjadi kesalahan saat mengambil data produk' 
    });
  }
};

// Create new product (Admin only)
const createProduct = async (req, res) => {
  try {
    const { name, category, price, stock, description, image_url } = req.body;

    // Validation
    if (!name || !category || !price || !stock) {
      return res.status(400).json({ 
        success: false, 
        message: 'Nama, kategori, harga, dan stok harus diisi' 
      });
    }

    let imageUrl = image_url || null;

    // Upload image to Cloudinary if file exists
    if (req.file) {
      imageUrl = await uploadToCloudinary(req.file);
    }

    // Insert product
    const [result] = await db.query(
      'INSERT INTO products (name, category, price, stock, description, image_url) VALUES (?, ?, ?, ?, ?, ?)',
      [name, category, parseInt(price), parseInt(stock), description || '', imageUrl]
    );

    res.status(201).json({ 
      success: true, 
      message: 'Produk berhasil ditambahkan',
      data: {
        id: result.insertId,
        name,
        category,
        price: parseInt(price),
        stock: parseInt(stock),
        description: description || '',
        image_url: imageUrl
      }
    });

  } catch (error) {
    console.error('Create product error:', error);
    res.status(500).json({ 
      success: false, 
      message: 'Terjadi kesalahan saat menambahkan produk' 
    });
  }
};

// Update product (Admin only)
const updateProduct = async (req, res) => {
  try {
    const { id } = req.params;
    const { name, category, price, stock, description, image_url } = req.body;

    // Check if product exists
    const [existingProduct] = await db.query(
      'SELECT * FROM products WHERE id = ?',
      [id]
    );

    if (existingProduct.length === 0) {
      return res.status(404).json({ 
        success: false, 
        message: 'Produk tidak ditemukan' 
      });
    }

    let imageUrl = image_url ?? existingProduct[0].image_url;

    // Upload new image if file exists
    if (req.file) {
      imageUrl = await uploadToCloudinary(req.file);
    }

    // Update product
    await db.query(
      'UPDATE products SET name = ?, category = ?, price = ?, stock = ?, description = ?, image_url = ? WHERE id = ?',
      [
        name || existingProduct[0].name,
        category || existingProduct[0].category,
        price !== undefined ? parseInt(price) : existingProduct[0].price,
        stock !== undefined ? parseInt(stock) : existingProduct[0].stock,
        description !== undefined ? description : existingProduct[0].description,
        imageUrl,
        id
      ]
    );

    res.json({ 
      success: true, 
      message: 'Produk berhasil diupdate' 
    });

  } catch (error) {
    console.error('Update product error:', error);
    res.status(500).json({ 
      success: false, 
      message: 'Terjadi kesalahan saat mengupdate produk' 
    });
  }
};

// Delete product (Admin only)
const deleteProduct = async (req, res) => {
  try {
    const { id } = req.params;

    // Check if product exists
    const [existingProduct] = await db.query(
      'SELECT id FROM products WHERE id = ?',
      [id]
    );

    if (existingProduct.length === 0) {
      return res.status(404).json({ 
        success: false, 
        message: 'Produk tidak ditemukan' 
      });
    }

    // Check if product is used in any orders
    const [orderItems] = await db.query(
      'SELECT COUNT(*) as count FROM order_items WHERE product_id = ?',
      [id]
    );

    if (orderItems[0].count > 0) {
      return res.status(400).json({ 
        success: false, 
        message: 'Produk tidak dapat dihapus karena sudah ada dalam pesanan. Sebaiknya ubah stok menjadi 0.' 
      });
    }

    // Delete product
    await db.query('DELETE FROM products WHERE id = ?', [id]);

    res.json({ 
      success: true, 
      message: 'Produk berhasil dihapus' 
    });

  } catch (error) {
    console.error('Delete product error:', error);
    
    // Check if error is foreign key constraint
    if (error.code === 'ER_ROW_IS_REFERENCED_2') {
      return res.status(400).json({ 
        success: false, 
        message: 'Produk tidak dapat dihapus karena sudah ada dalam pesanan' 
      });
    }
    
    res.status(500).json({ 
      success: false, 
      message: 'Terjadi kesalahan saat menghapus produk' 
    });
  }
};

module.exports = {
  getAllProducts,
  getProductById,
  createProduct,
  updateProduct,
  deleteProduct
};
