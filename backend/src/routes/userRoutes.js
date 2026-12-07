const express = require('express');
const router = express.Router();
const authMiddleware = require('../middleware/auth');
const roleMiddleware = require('../middleware/role');
const {
  getProfile,
  updateProfile,
  getAllUsers,
  getUserById
} = require('../controllers/userController');

// All user routes require authentication
router.use(authMiddleware);

// GET /api/users/profile - Get current user profile
router.get('/profile', getProfile);

// PUT /api/users/profile - Update current user profile
router.put('/profile', updateProfile);

// GET /api/users - Get all users (admin only)
router.get('/', roleMiddleware('admin'), getAllUsers);

// GET /api/users/:id - Get user by ID (admin only)
router.get('/:id', roleMiddleware('admin'), getUserById);

module.exports = router;
