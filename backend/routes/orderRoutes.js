const express = require('express');
const router = express.Router();
const {
  createOrder,
  getUserOrders,
  getOrderById,
  getAllOrders,
} = require('../controllers/orderController');
const { verifyToken, requireAdmin } = require('../middleware/auth');

// ── Admin routes ──────────────────────────────────────────────────────────────

// GET /api/orders/admin/all  — all orders across all users
router.get('/admin/all', verifyToken, requireAdmin, getAllOrders);


// ── User routes ───────────────────────────────────────────────────────────────

// POST /api/orders  — checkout from cart
router.post('/', verifyToken, createOrder);

// GET /api/orders  — current user's order history
router.get('/', verifyToken, getUserOrders);

// GET /api/orders/:id  — single order detail (must belong to user)
router.get('/:id', verifyToken, getOrderById);

module.exports = router;