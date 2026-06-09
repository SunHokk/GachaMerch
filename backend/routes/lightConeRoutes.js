const express = require('express');
const router = express.Router();
const {
  getAllLightCones,
  getLightConeById,
  createLightCone,
  updateLightCone,
  deleteLightCone,
} = require('../controllers/lightConeController');
const { verifyToken, requireAdmin } = require('../middleware/auth');
const { handleUploadError } = require('../middleware/upload');

// ── Public / User routes (bearer token required) ─────────────────────────────

// GET /api/light-cones?star_rating=&search=
router.get('/', verifyToken, getAllLightCones);

// GET /api/light-cones/:id
router.get('/:id', verifyToken, getLightConeById);

// ── Admin-only routes ─────────────────────────────────────────────────────────

// POST /api/light-cones  (multipart/form-data with image upload)
router.post('/', verifyToken, requireAdmin, handleUploadError, createLightCone);

// PUT /api/light-cones/:id  (multipart/form-data; image optional)
router.put('/:id', verifyToken, requireAdmin, handleUploadError, updateLightCone);

// DELETE /api/light-cones/:id
router.delete('/:id', verifyToken, requireAdmin, deleteLightCone);

module.exports = router;