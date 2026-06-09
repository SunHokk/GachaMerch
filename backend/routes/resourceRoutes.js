const express = require('express');
const router = express.Router();
const {
  getAllResources,
  getResourceById,
  getValidResourceNames,
  createResource,
  updateResource,
  deleteResource,
} = require('../controllers/resourceController');
const { verifyToken, requireAdmin } = require('../middleware/auth');

// ── Public / User routes (bearer token required) ─────────────────────────────

// GET /api/resources/valid-names  — list of categories & valid names for admin UI
router.get('/valid-names', verifyToken, getValidResourceNames);

// GET /api/resources?category=&search=
router.get('/', verifyToken, getAllResources);

// GET /api/resources/:id
router.get('/:id', verifyToken, getResourceById);

// ── Admin-only routes ─────────────────────────────────────────────────────────

// POST /api/resources
router.post('/', verifyToken, requireAdmin, createResource);

// PUT /api/resources/:id
router.put('/:id', verifyToken, requireAdmin, updateResource);

// DELETE /api/resources/:id
router.delete('/:id', verifyToken, requireAdmin, deleteResource);

module.exports = router;