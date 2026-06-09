const { v4: uuidv4 } = require('uuid');
const { pool } = require('../config/database');

// ── Valid resource names per category ────────────────────────────────────────
const VALID_RESOURCES = {
  'Oneiric Shard': ['Oneiric Shard'],
  'Pass': ['Star Rail Special Pass', 'Star Rail Pass'],
  'Misc': [
    'Credit',
    'Fuel',
    'Self-Modeling Resin',
    'Variable Dice',
    "Traveler's Guide",
    'Refined Aether',
    'Lost Crystal',
    'Tears of Dreams',
    'Tracks of Destiny',
    'Tears of Souls',
  ],
};

// Image placeholder map — admin places images in the Flutter assets folder
const IMAGE_PLACEHOLDER_MAP = {
  'Oneiric Shard':        'assets/resources/oneiric_shard.png',
  'Star Rail Special Pass':'assets/resources/star_rail_special_pass.png',
  'Star Rail Pass':        'assets/resources/star_rail_pass.png',
  'Credit':                'assets/resources/credit.png',
  'Fuel':                  'assets/resources/fuel.png',
  'Self-Modeling Resin':   'assets/resources/self_modeling_resin.png',
  'Variable Dice':         'assets/resources/variable_dice.png',
  "Traveler's Guide":      'assets/resources/travelers_guide.png',
  'Refined Aether':        'assets/resources/refined_aether.png',
  'Lost Crystal':          'assets/resources/lost_crystal.png',
  'Tears of Dreams':       'assets/resources/tears_of_dreams.png',
  'Tracks of Destiny':     'assets/resources/tracks_of_destiny.png',
  'Tears of Souls':        'assets/resources/tears_of_souls.png',
};

const RESOURCE_DESCRIPTIONS = {
  'Oneiric Shard':         'A crystallized shard of dreams that powers the Stellar Express. Used to exchange for Star Rail Passes.',
  'Star Rail Special Pass': 'A special boarding pass for the Astral Express. Used to make one attempt at Special Warp.',
  'Star Rail Pass':         'A standard boarding pass for the Astral Express. Used to make one attempt at Regular Warp.',
  'Credit':                 'The universal currency of the galaxy. Used for various upgrades and purchases across the universe.',
  'Fuel':                   'Energy source for the Astral Express. Used to replenish Trailblaze Power.',
  'Self-Modeling Resin':    'A special material that can be molded into any Relic component. Used in the Omni-Synthesizer.',
  'Variable Dice':          'A mystical die with ever-changing faces. Used to replace random effects on Cavern Relics.',
  "Traveler's Guide":       'A comprehensive guide to the galaxy for adventurers. Used to increase Trailblaze EXP.',
  'Refined Aether':         'Purified aetheric energy harvested from the stars. Used to level up Light Cones.',
  'Lost Crystal':           'A crystal holding fractured memories of lost worlds. Used for upgrading character Traces.',
  'Tears of Dreams':        'Crystallized tears from a forgotten dream realm. A rare material for Relic enhancement.',
  'Tracks of Destiny':      'A record of the footprints left by destiny itself. A precious material for breaking character limits.',
  'Tears of Souls':         'Tears shed by those whose souls have been touched by the cosmos. Used for special enhancements.',
};

// ── GET /api/resources ───────────────────────────────────────────────────────
const getAllResources = async (req, res) => {
  try {
    const { category, search } = req.query;

    let query = 'SELECT * FROM resources WHERE is_active = 1';
    const params = [];

    if (category && ['Oneiric Shard', 'Pass', 'Misc'].includes(category)) {
      query += ' AND category = ?';
      params.push(category);
    }

    if (search && search.trim()) {
      query += ' AND name LIKE ?';
      params.push(`%${search.trim()}%`);
    }

    query += ' ORDER BY category, name ASC';

    const [rows] = await pool.query(query, params);

    return res.status(200).json({
      success: true,
      data: { resources: rows },
    });
  } catch (error) {
    console.error('Get resources error:', error);
    return res.status(500).json({
      success: false,
      message: 'Failed to retrieve resources.',
    });
  }
};

// ── GET /api/resources/:id ───────────────────────────────────────────────────
const getResourceById = async (req, res) => {
  try {
    const { id } = req.params;
    const [rows] = await pool.query(
      'SELECT * FROM resources WHERE id = ? AND is_active = 1',
      [id]
    );

    if (rows.length === 0) {
      return res.status(404).json({
        success: false,
        message: 'Resource not found.',
      });
    }

    return res.status(200).json({
      success: true,
      data: { resource: rows[0] },
    });
  } catch (error) {
    console.error('Get resource by id error:', error);
    return res.status(500).json({
      success: false,
      message: 'Failed to retrieve resource.',
    });
  }
};

// ── GET /api/resources/valid-names ───────────────────────────────────────────
const getValidResourceNames = async (req, res) => {
  return res.status(200).json({
    success: true,
    data: { categories: VALID_RESOURCES },
  });
};

// ── POST /api/resources ──────────────────────────────────────────────────────
const createResource = async (req, res) => {
  try {
    const { name, category, stock, price } = req.body;

    // ── Validation ────────────────────────────────────────────────────────────
    if (!category || !['Oneiric Shard', 'Pass', 'Misc'].includes(category)) {
      return res.status(400).json({
        success: false,
        message: 'Category must be one of: Oneiric Shard, Pass, Misc.',
      });
    }

    if (!name || !name.trim()) {
      return res.status(400).json({
        success: false,
        message: 'Resource name is required.',
      });
    }

    if (!VALID_RESOURCES[category].includes(name.trim())) {
      return res.status(400).json({
        success: false,
        message: `Invalid resource name for category "${category}". Valid names: ${VALID_RESOURCES[category].join(', ')}.`,
      });
    }

    const stockNum = parseInt(stock, 10);
    if (isNaN(stockNum) || stockNum < 1) {
      return res.status(400).json({
        success: false,
        message: 'Stock must be a positive integer (minimum 1).',
      });
    }

    const priceNum = parseFloat(price);
    if (isNaN(priceNum) || priceNum <= 0) {
      return res.status(400).json({
        success: false,
        message: 'Price must be a positive number.',
      });
    }

    // Use placeholder image path
    const image = IMAGE_PLACEHOLDER_MAP[name.trim()] || 'assets/resources/placeholder.png';
    const description = RESOURCE_DESCRIPTIONS[name.trim()] || `${name.trim()} — a galactic resource.`;

    const resourceId = uuidv4();

    await pool.query(
      `INSERT INTO resources (id, name, category, description, stock, image, price)
       VALUES (?, ?, ?, ?, ?, ?, ?)`,
      [resourceId, name.trim(), category, description, stockNum, image, priceNum]
    );

    const [rows] = await pool.query('SELECT * FROM resources WHERE id = ?', [resourceId]);

    return res.status(201).json({
      success: true,
      message: 'Resource added to the store successfully.',
      data: { resource: rows[0] },
    });
  } catch (error) {
    console.error('Create resource error:', error);
    return res.status(500).json({
      success: false,
      message: 'Failed to create resource.',
    });
  }
};

// ── PUT /api/resources/:id ───────────────────────────────────────────────────
const updateResource = async (req, res) => {
  try {
    const { id } = req.params;
    const { stock, price } = req.body;

    const [existing] = await pool.query(
      'SELECT * FROM resources WHERE id = ? AND is_active = 1',
      [id]
    );

    if (existing.length === 0) {
      return res.status(404).json({
        success: false,
        message: 'Resource not found.',
      });
    }

    const updates = {};

    if (stock !== undefined) {
      const stockNum = parseInt(stock, 10);
      if (isNaN(stockNum) || stockNum < 0) {
        return res.status(400).json({
          success: false,
          message: 'Stock must be a non-negative integer.',
        });
      }
      updates.stock = stockNum;
    }

    if (price !== undefined) {
      const priceNum = parseFloat(price);
      if (isNaN(priceNum) || priceNum <= 0) {
        return res.status(400).json({
          success: false,
          message: 'Price must be a positive number.',
        });
      }
      updates.price = priceNum;
    }

    if (Object.keys(updates).length === 0) {
      return res.status(400).json({
        success: false,
        message: 'No valid fields provided for update. You can update: stock, price.',
      });
    }

    const setClause = Object.keys(updates).map((key) => `${key} = ?`).join(', ');
    const values = [...Object.values(updates), id];

    await pool.query(`UPDATE resources SET ${setClause} WHERE id = ?`, values);

    const [updated] = await pool.query('SELECT * FROM resources WHERE id = ?', [id]);

    return res.status(200).json({
      success: true,
      message: 'Resource updated successfully.',
      data: { resource: updated[0] },
    });
  } catch (error) {
    console.error('Update resource error:', error);
    return res.status(500).json({
      success: false,
      message: 'Failed to update resource.',
    });
  }
};

// ── DELETE /api/resources/:id ────────────────────────────────────────────────
// Soft delete — sets is_active = 0
const deleteResource = async (req, res) => {
  try {
    const { id } = req.params;

    const [existing] = await pool.query(
      'SELECT * FROM resources WHERE id = ? AND is_active = 1',
      [id]
    );

    if (existing.length === 0) {
      return res.status(404).json({
        success: false,
        message: 'Resource not found.',
      });
    }

    await pool.query('UPDATE resources SET is_active = 0 WHERE id = ?', [id]);

    return res.status(200).json({
      success: true,
      message: `Resource "${existing[0].name}" removed from the store.`,
    });
  } catch (error) {
    console.error('Delete resource error:', error);
    return res.status(500).json({
      success: false,
      message: 'Failed to delete resource.',
    });
  }
};

module.exports = {
  getAllResources,
  getResourceById,
  getValidResourceNames,
  createResource,
  updateResource,
  deleteResource,
};