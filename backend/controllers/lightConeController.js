const { v4: uuidv4 } = require('uuid');
const path = require('path');
const fs = require('fs');
const { pool } = require('../config/database');

// ── GET /api/light-cones ─────────────────────────────────────────────────────
const getAllLightCones = async (req, res) => {
  try {
    const { star_rating, search } = req.query;

    let query = 'SELECT * FROM light_cones WHERE is_active = 1';
    const params = [];

    if (star_rating) {
      const rating = parseInt(star_rating, 10);
      if (![3, 4, 5].includes(rating)) {
        return res.status(400).json({
          success: false,
          message: 'star_rating filter must be 3, 4, or 5.',
        });
      }
      query += ' AND star_rating = ?';
      params.push(rating);
    }

    if (search && search.trim()) {
      query += ' AND name LIKE ?';
      params.push(`%${search.trim()}%`);
    }

    query += ' ORDER BY star_rating DESC, name ASC';

    const [rows] = await pool.query(query, params);

    return res.status(200).json({
      success: true,
      data: { light_cones: rows },
    });
  } catch (error) {
    console.error('Get light cones error:', error);
    return res.status(500).json({
      success: false,
      message: 'Failed to retrieve light cones.',
    });
  }
};

// ── GET /api/light-cones/:id ─────────────────────────────────────────────────
const getLightConeById = async (req, res) => {
  try {
    const { id } = req.params;
    const [rows] = await pool.query(
      'SELECT * FROM light_cones WHERE id = ? AND is_active = 1',
      [id]
    );

    if (rows.length === 0) {
      return res.status(404).json({
        success: false,
        message: 'Light cone not found.',
      });
    }

    return res.status(200).json({
      success: true,
      data: { light_cone: rows[0] },
    });
  } catch (error) {
    console.error('Get light cone by id error:', error);
    return res.status(500).json({
      success: false,
      message: 'Failed to retrieve light cone.',
    });
  }
};

// ── POST /api/light-cones ────────────────────────────────────────────────────
// Accepts multipart/form-data because admin uploads an image
const createLightCone = async (req, res) => {
  try {
    const { name, star_rating, description, price } = req.body;

    // ── Validation ─────────────────────────────────────────────────────────
    if (!name || name.trim().length < 2) {
      // Clean up uploaded file if validation fails
      if (req.file) fs.unlinkSync(req.file.path);
      return res.status(400).json({
        success: false,
        message: 'Light cone name must be at least 2 characters long.',
      });
    }

    const ratingNum = parseInt(star_rating, 10);
    if (isNaN(ratingNum) || ![3, 4, 5].includes(ratingNum)) {
      if (req.file) fs.unlinkSync(req.file.path);
      return res.status(400).json({
        success: false,
        message: 'Star rating must be 3, 4, or 5.',
      });
    }

    if (!description || description.trim().length < 10) {
      if (req.file) fs.unlinkSync(req.file.path);
      return res.status(400).json({
        success: false,
        message: 'Description must be at least 10 characters long.',
      });
    }

    const priceNum = parseFloat(price);
    if (isNaN(priceNum) || priceNum <= 0) {
      if (req.file) fs.unlinkSync(req.file.path);
      return res.status(400).json({
        success: false,
        message: 'Price must be a positive number.',
      });
    }

    if (!req.file) {
      return res.status(400).json({
        success: false,
        message: 'Light cone image is required.',
      });
    }

    // Build the public image URL served by Express
    const imageUrl = `/uploads/${req.file.filename}`;

    const lightConeId = uuidv4();

    // Light cones always have stock = 1 per the spec
    await pool.query(
      `INSERT INTO light_cones (id, name, star_rating, description, stock, image, price)
       VALUES (?, ?, ?, ?, 1, ?, ?)`,
      [lightConeId, name.trim(), ratingNum, description.trim(), imageUrl, priceNum]
    );

    const [rows] = await pool.query('SELECT * FROM light_cones WHERE id = ?', [lightConeId]);

    return res.status(201).json({
      success: true,
      message: 'Light cone added to the store successfully.',
      data: { light_cone: rows[0] },
    });
  } catch (error) {
    console.error('Create light cone error:', error);
    if (req.file) {
      try { fs.unlinkSync(req.file.path); } catch (_) {}
    }
    return res.status(500).json({
      success: false,
      message: 'Failed to create light cone.',
    });
  }
};

// ── PUT /api/light-cones/:id ─────────────────────────────────────────────────
const updateLightCone = async (req, res) => {
  try {
    const { id } = req.params;
    const { name, star_rating, description, price, stock } = req.body;

    const [existing] = await pool.query(
      'SELECT * FROM light_cones WHERE id = ? AND is_active = 1',
      [id]
    );

    if (existing.length === 0) {
      if (req.file) fs.unlinkSync(req.file.path);
      return res.status(404).json({
        success: false,
        message: 'Light cone not found.',
      });
    }

    const updates = {};

    if (name !== undefined) {
      if (name.trim().length < 2) {
        if (req.file) fs.unlinkSync(req.file.path);
        return res.status(400).json({
          success: false,
          message: 'Light cone name must be at least 2 characters long.',
        });
      }
      updates.name = name.trim();
    }

    if (star_rating !== undefined) {
      const ratingNum = parseInt(star_rating, 10);
      if (isNaN(ratingNum) || ![3, 4, 5].includes(ratingNum)) {
        if (req.file) fs.unlinkSync(req.file.path);
        return res.status(400).json({
          success: false,
          message: 'Star rating must be 3, 4, or 5.',
        });
      }
      updates.star_rating = ratingNum;
    }

    if (description !== undefined) {
      if (description.trim().length < 10) {
        if (req.file) fs.unlinkSync(req.file.path);
        return res.status(400).json({
          success: false,
          message: 'Description must be at least 10 characters long.',
        });
      }
      updates.description = description.trim();
    }

    if (price !== undefined) {
      const priceNum = parseFloat(price);
      if (isNaN(priceNum) || priceNum <= 0) {
        if (req.file) fs.unlinkSync(req.file.path);
        return res.status(400).json({
          success: false,
          message: 'Price must be a positive number.',
        });
      }
      updates.price = priceNum;
    }

    if (stock !== undefined) {
      const stockNum = parseInt(stock, 10);
      if (isNaN(stockNum) || stockNum < 0) {
        if (req.file) fs.unlinkSync(req.file.path);
        return res.status(400).json({
          success: false,
          message: 'Stock must be a non-negative integer.',
        });
      }
      updates.stock = stockNum;
    }

    // Handle new image upload
    if (req.file) {
      // Delete old uploaded image if it's from our uploads folder
      const oldImage = existing[0].image;
      if (oldImage && oldImage.startsWith('/uploads/')) {
        const oldPath = path.join(__dirname, '..', oldImage);
        if (fs.existsSync(oldPath)) {
          try { fs.unlinkSync(oldPath); } catch (_) {}
        }
      }
      updates.image = `/uploads/${req.file.filename}`;
    }

    if (Object.keys(updates).length === 0) {
      return res.status(400).json({
        success: false,
        message: 'No valid fields provided for update.',
      });
    }

    const setClause = Object.keys(updates).map((key) => `${key} = ?`).join(', ');
    const values = [...Object.values(updates), id];

    await pool.query(`UPDATE light_cones SET ${setClause} WHERE id = ?`, values);

    const [updated] = await pool.query('SELECT * FROM light_cones WHERE id = ?', [id]);

    return res.status(200).json({
      success: true,
      message: 'Light cone updated successfully.',
      data: { light_cone: updated[0] },
    });
  } catch (error) {
    console.error('Update light cone error:', error);
    if (req.file) {
      try { fs.unlinkSync(req.file.path); } catch (_) {}
    }
    return res.status(500).json({
      success: false,
      message: 'Failed to update light cone.',
    });
  }
};

// ── DELETE /api/light-cones/:id ──────────────────────────────────────────────
// Soft delete — sets is_active = 0
const deleteLightCone = async (req, res) => {
  try {
    const { id } = req.params;

    const [existing] = await pool.query(
      'SELECT * FROM light_cones WHERE id = ? AND is_active = 1',
      [id]
    );

    if (existing.length === 0) {
      return res.status(404).json({
        success: false,
        message: 'Light cone not found.',
      });
    }

    await pool.query('UPDATE light_cones SET is_active = 0 WHERE id = ?', [id]);

    return res.status(200).json({
      success: true,
      message: `Light cone "${existing[0].name}" removed from the store.`,
    });
  } catch (error) {
    console.error('Delete light cone error:', error);
    return res.status(500).json({
      success: false,
      message: 'Failed to delete light cone.',
    });
  }
};

module.exports = {
  getAllLightCones,
  getLightConeById,
  createLightCone,
  updateLightCone,
  deleteLightCone,
};