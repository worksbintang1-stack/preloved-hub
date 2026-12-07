const express = require('express');
const router = express.Router();
const authMiddleware = require('../middleware/auth');
const roleMiddleware = require('../middleware/role');
const {
  createOrder,
  getAllOrders,
  getOrderById,
  updateOrderStatus,
  cancelOrder
} = require('../controllers/orderController');

// All order routes require authentication
router.use(authMiddleware);

// POST /api/orders - Create new order
router.post('/', createOrder);

// GET /api/orders - Get orders (customer: own orders, admin: all orders)
router.get('/', getAllOrders);

// GET /api/orders/:id - Get order by ID
router.get('/:id', getOrderById);

// PUT /api/orders/:id/status - Update order status (admin only)
router.put('/:id/status', roleMiddleware('admin'), updateOrderStatus);

// PUT /api/orders/:id/cancel - Cancel order
router.put('/:id/cancel', cancelOrder);

module.exports = router;
