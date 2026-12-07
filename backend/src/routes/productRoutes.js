const express = require('express');
const router = express.Router();
const authMiddleware = require('../middleware/auth');
const roleMiddleware = require('../middleware/role');
const { upload } = require('../middleware/upload');
const {
  getAllProducts,
  getProductById,
  createProduct,
  updateProduct,
  deleteProduct
} = require('../controllers/productController');

// GET /api/products - Get all products (public)
router.get('/', getAllProducts);

// GET /api/products/:id - Get product by ID (public)
router.get('/:id', getProductById);

// POST /api/products - Create product (admin only)
router.post('/', authMiddleware, roleMiddleware('admin'), upload.single('image'), createProduct);

// PUT /api/products/:id - Update product (admin only)
router.put('/:id', authMiddleware, roleMiddleware('admin'), upload.single('image'), updateProduct);

// DELETE /api/products/:id - Delete product (admin only)
router.delete('/:id', authMiddleware, roleMiddleware('admin'), deleteProduct);

module.exports = router;
