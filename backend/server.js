'use strict';

// ============================================================
//  HONKAI STAR RETAIL — Backend API
//  Node.js 22 + Express.js + MySQL 8
// ============================================================

const express = require('express');
const mysql   = require('mysql2/promise');
const bcrypt  = require('bcrypt');
const crypto  = require('crypto');
const cors    = require('cors');

const app  = express();
const PORT = process.env.PORT || 3000;

// ── Middleware ────────────────────────────────────────────────
app.use(cors());
app.use(express.json());
app.use(express.urlencoded({ extended: true }));

// ── Database Pool ─────────────────────────────────────────────
const db = mysql.createPool({
  host            : 'localhost',
  user            : 'root',
  password        : '',        // password MySQL XAMPP kamu (biasanya kosong)
  database        : 'honkai_star_retail',
  waitForConnections: true,
  connectionLimit : 10,
});

// ── Generate Bearer Token alphanumeric min 20 karakter ────────
function generateToken(length = 32) {
  let token = '';
  while (token.length < length) {
    token += crypto.randomBytes(32)
      .toString('base64')
      .replace(/[^a-zA-Z0-9]/g, '');
  }
  return token.slice(0, length).toLowerCase();
  // Contoh hasil: n8x7wfqtsrvxnvsm8dcz4f19mra3b5qc
}

// ── Middleware: Verifikasi Bearer Token ───────────────────────
async function authenticate(req, res, next) {
  const authHeader = req.headers['authorization'] || '';

  if (!authHeader.startsWith('Bearer ')) {
    return res.status(401).json({
      success: false,
      message: 'Token tidak ditemukan atau format salah.',
    });
  }

  const token = authHeader.split(' ')[1];

  if (!token || token.length < 20) {
    return res.status(401).json({
      success: false,
      message: 'Token tidak valid (minimal 20 karakter).',
    });
  }

  try {
    const [rows] = await db.query(
      'SELECT * FROM users WHERE token = ?',
      [token]
    );
    if (rows.length === 0) {
      return res.status(401).json({
        success: false,
        message: 'Token tidak dikenali atau sudah kedaluwarsa.',
      });
    }
    req.user = rows[0];
    next();
  } catch (err) {
    console.error('[authenticate]', err);
    return res.status(500).json({
      success: false,
      message: 'Server error saat autentikasi.',
    });
  }
}

// ── Middleware: Admin only ─────────────────────────────────────
function adminOnly(req, res, next) {
  if (req.user?.role !== 'admin') {
    return res.status(403).json({
      success: false,
      message: 'Akses ditolak: hanya admin.',
    });
  }
  next();
}

// =============================================================
//  AUTH ROUTES
// =============================================================

// POST /api/auth/register
app.post('/api/auth/register', async (req, res) => {
  const { username, email, password } = req.body;

  // Validasi
  if (!username || username.trim().length < 3) {
    return res.status(400).json({
      success: false,
      message: 'Username minimal 3 karakter.',
    });
  }

  const emailRegex = /^[^\s@]+@[^\s@]+\.[^\s@]+$/;
  if (!email || !emailRegex.test(email)) {
    return res.status(400).json({
      success: false,
      message: 'Format email tidak valid.',
    });
  }

  if (!password || password.length < 8) {
    return res.status(400).json({
      success: false,
      message: 'Password minimal 8 karakter.',
    });
  }

  try {
    const [existing] = await db.query(
      'SELECT id FROM users WHERE username = ? OR email = ?',
      [username.trim(), email.trim().toLowerCase()]
    );

    if (existing.length > 0) {
      return res.status(409).json({
        success: false,
        message: 'Username atau email sudah terdaftar.',
      });
    }

    const hash = await bcrypt.hash(password, 10);

    const [result] = await db.query(
      'INSERT INTO users (username, email, password, role) VALUES (?, ?, ?, ?)',
      [username.trim(), email.trim().toLowerCase(), hash, 'user']
    );

    return res.status(201).json({
      success: true,
      message: 'Registrasi berhasil.',
      data   : {
        id      : result.insertId,
        username: username.trim(),
        email   : email.trim().toLowerCase(),
      },
    });
  } catch (err) {
    console.error('[register]', err);
    return res.status(500).json({ success: false, message: 'Server error.' });
  }
});

// POST /api/auth/login
app.post('/api/auth/login', async (req, res) => {
  const { email, password } = req.body;

  if (!email || !password) {
    return res.status(400).json({
      success: false,
      message: 'Email dan password wajib diisi.',
    });
  }

  try {
    const [rows] = await db.query(
      'SELECT * FROM users WHERE email = ?',
      [email.trim().toLowerCase()]
    );

    if (rows.length === 0) {
      return res.status(401).json({
        success: false,
        message: 'Email atau password salah.',
      });
    }

    const user  = rows[0];
    const match = await bcrypt.compare(password, user.password);

    if (!match) {
      return res.status(401).json({
        success: false,
        message: 'Email atau password salah.',
      });
    }

    // Generate token alphanumeric 32 karakter (min 20)
    const token = generateToken(32);
    await db.query('UPDATE users SET token = ? WHERE id = ?', [token, user.id]);

    return res.json({
      success: true,
      message: 'Login berhasil.',
      data   : {
        token,
        user: {
          id      : user.id,
          username: user.username,
          email   : user.email,
          role    : user.role,
        },
      },
    });
  } catch (err) {
    console.error('[login]', err);
    return res.status(500).json({ success: false, message: 'Server error.' });
  }
});

// POST /api/auth/logout  (protected)
app.post('/api/auth/logout', authenticate, async (req, res) => {
  try {
    await db.query('UPDATE users SET token = NULL WHERE id = ?', [req.user.id]);
    return res.json({ success: true, message: 'Logout berhasil.' });
  } catch (err) {
    return res.status(500).json({ success: false, message: 'Server error.' });
  }
});

// POST /api/auth/google  (Google OAuth)
app.post('/api/auth/google', async (req, res) => {
  const { google_id, email, username } = req.body;

  if (!google_id || !email) {
    return res.status(400).json({
      success: false,
      message: 'google_id dan email wajib diisi.',
    });
  }

  try {
    let [rows] = await db.query(
      'SELECT * FROM users WHERE google_id = ? OR email = ?',
      [google_id, email]
    );

    let user;
    if (rows.length > 0) {
      user = rows[0];
      await db.query('UPDATE users SET google_id = ? WHERE id = ?', [
        google_id,
        user.id,
      ]);
    } else {
      const [result] = await db.query(
        'INSERT INTO users (username, email, password, role, google_id) VALUES (?, ?, ?, ?, ?)',
        [username || email.split('@')[0], email, '', 'user', google_id]
      );
      const [newRows] = await db.query(
        'SELECT * FROM users WHERE id = ?',
        [result.insertId]
      );
      user = newRows[0];
    }

    const token = generateToken(32);
    await db.query('UPDATE users SET token = ? WHERE id = ?', [token, user.id]);

    return res.json({
      success: true,
      data   : {
        token,
        user: {
          id      : user.id,
          username: user.username,
          email   : user.email,
          role    : user.role,
        },
      },
    });
  } catch (err) {
    console.error('[google-auth]', err);
    return res.status(500).json({ success: false, message: 'Server error.' });
  }
});

// =============================================================
//  RESOURCE ROUTES
// =============================================================

// GET /api/resources  — Public: list semua resource
app.get('/api/resources', async (req, res) => {
  const { type, search, page = 1, limit = 20 } = req.query;
  const offset = (Math.max(1, parseInt(page)) - 1) * parseInt(limit);

  let sql    = 'SELECT * FROM resources WHERE 1=1';
  const params = [];

  if (type) {
    sql += ' AND type = ?';
    params.push(type);
  }
  if (search) {
    sql += ' AND name LIKE ?';
    params.push(`%${search}%`);
  }

  sql += ' ORDER BY created_at DESC LIMIT ? OFFSET ?';
  params.push(parseInt(limit), offset);

  try {
    const [rows] = await db.query(sql, params);

    // Hitung total untuk pagination
    let countSql    = 'SELECT COUNT(*) AS total FROM resources WHERE 1=1';
    const countParams = [];
    if (type) {
      countSql += ' AND type = ?';
      countParams.push(type);
    }
    if (search) {
      countSql += ' AND name LIKE ?';
      countParams.push(`%${search}%`);
    }
    const [[{ total }]] = await db.query(countSql, countParams);

    return res.json({
      success: true,
      data   : rows,
      meta   : {
        total,
        page : parseInt(page),
        limit: parseInt(limit),
      },
    });
  } catch (err) {
    console.error('[GET /resources]', err);
    return res.status(500).json({ success: false, message: 'Server error.' });
  }
});

// GET /api/resources/:id  — Public: detail resource
app.get('/api/resources/:id', async (req, res) => {
  try {
    const [rows] = await db.query(
      'SELECT * FROM resources WHERE id = ?',
      [req.params.id]
    );
    if (rows.length === 0) {
      return res.status(404).json({
        success: false,
        message: 'Resource tidak ditemukan.',
      });
    }
    return res.json({ success: true, data: rows[0] });
  } catch (err) {
    return res.status(500).json({ success: false, message: 'Server error.' });
  }
});

// POST /api/resources  — Protected (Admin): buat resource
app.post('/api/resources', authenticate, adminOnly, async (req, res) => {
  const { name, type, description, stock, image, price } = req.body;

  if (!name || name.trim().length === 0) {
    return res.status(400).json({ success: false, message: 'Nama wajib diisi.' });
  }

  const validTypes = ['character', 'weapon', 'lightcone', 'material', 'consumable'];
  if (!type || !validTypes.includes(type)) {
    return res.status(400).json({
      success: false,
      message: `Tipe harus salah satu dari: ${validTypes.join(', ')}.`,
    });
  }

  if (stock === undefined || isNaN(parseInt(stock)) || parseInt(stock) < 0) {
    return res.status(400).json({
      success: false,
      message: 'Stok harus bilangan bulat non-negatif.',
    });
  }

  if (price === undefined || isNaN(parseFloat(price)) || parseFloat(price) < 0) {
    return res.status(400).json({
      success: false,
      message: 'Harga harus angka non-negatif.',
    });
  }

  try {
    const [result] = await db.query(
      'INSERT INTO resources (name, type, description, stock, image, price) VALUES (?, ?, ?, ?, ?, ?)',
      [
        name.trim(),
        type,
        description || null,
        parseInt(stock),
        image || null,
        parseFloat(price),
      ]
    );
    const [rows] = await db.query(
      'SELECT * FROM resources WHERE id = ?',
      [result.insertId]
    );
    return res.status(201).json({
      success: true,
      message: 'Resource berhasil dibuat.',
      data   : rows[0],
    });
  } catch (err) {
    console.error('[POST /resources]', err);
    return res.status(500).json({ success: false, message: 'Server error.' });
  }
});

// PUT /api/resources/:id  — Protected (Admin): update resource
app.put('/api/resources/:id', authenticate, adminOnly, async (req, res) => {
  const { name, type, description, stock, image, price } = req.body;
  const id = req.params.id;

  if (stock !== undefined && (isNaN(parseInt(stock)) || parseInt(stock) < 0)) {
    return res.status(400).json({
      success: false,
      message: 'Stok tidak boleh negatif.',
    });
  }

  if (price !== undefined && (isNaN(parseFloat(price)) || parseFloat(price) < 0)) {
    return res.status(400).json({
      success: false,
      message: 'Harga tidak boleh negatif.',
    });
  }

  try {
    const [existing] = await db.query(
      'SELECT id FROM resources WHERE id = ?',
      [id]
    );
    if (existing.length === 0) {
      return res.status(404).json({
        success: false,
        message: 'Resource tidak ditemukan.',
      });
    }

    await db.query(
      `UPDATE resources SET
        name        = COALESCE(?, name),
        type        = COALESCE(?, type),
        description = COALESCE(?, description),
        stock       = COALESCE(?, stock),
        image       = COALESCE(?, image),
        price       = COALESCE(?, price)
       WHERE id = ?`,
      [
        name  || null,
        type  || null,
        description !== undefined ? description : null,
        stock !== undefined ? parseInt(stock) : null,
        image !== undefined ? image : null,
        price !== undefined ? parseFloat(price) : null,
        id,
      ]
    );

    const [rows] = await db.query(
      'SELECT * FROM resources WHERE id = ?',
      [id]
    );
    return res.json({
      success: true,
      message: 'Resource berhasil diperbarui.',
      data   : rows[0],
    });
  } catch (err) {
    console.error('[PUT /resources]', err);
    return res.status(500).json({ success: false, message: 'Server error.' });
  }
});

// DELETE /api/resources/:id  — Protected (Admin): hapus resource
app.delete('/api/resources/:id', authenticate, adminOnly, async (req, res) => {
  try {
    const [existing] = await db.query(
      'SELECT id FROM resources WHERE id = ?',
      [req.params.id]
    );
    if (existing.length === 0) {
      return res.status(404).json({
        success: false,
        message: 'Resource tidak ditemukan.',
      });
    }
    await db.query('DELETE FROM resources WHERE id = ?', [req.params.id]);
    return res.json({ success: true, message: 'Resource berhasil dihapus.' });
  } catch (err) {
    return res.status(500).json({ success: false, message: 'Server error.' });
  }
});

// =============================================================
//  CART ROUTES (Protected)
// =============================================================

// GET /api/cart
app.get('/api/cart', authenticate, async (req, res) => {
  try {
    const [rows] = await db.query(
      `SELECT
         c.id,
         c.quantity,
         r.id    AS resource_id,
         r.name,
         r.type,
         r.price,
         r.image,
         (c.quantity * r.price) AS subtotal
       FROM carts c
       JOIN resources r ON c.resource_id = r.id
       WHERE c.user_id = ?`,
      [req.user.id]
    );
    const total = rows.reduce(
      (sum, item) => sum + parseFloat(item.subtotal),
      0
    );
    return res.json({
      success: true,
      data   : rows,
      total  : total.toFixed(2),
    });
  } catch (err) {
    return res.status(500).json({ success: false, message: 'Server error.' });
  }
});

// POST /api/cart
app.post('/api/cart', authenticate, async (req, res) => {
  const { resource_id, quantity = 1 } = req.body;

  if (!resource_id || isNaN(parseInt(quantity)) || parseInt(quantity) < 1) {
    return res.status(400).json({
      success: false,
      message: 'resource_id dan quantity (min 1) wajib diisi.',
    });
  }

  try {
    const [resource] = await db.query(
      'SELECT * FROM resources WHERE id = ?',
      [resource_id]
    );
    if (resource.length === 0) {
      return res.status(404).json({
        success: false,
        message: 'Resource tidak ditemukan.',
      });
    }
    if (resource[0].stock < parseInt(quantity)) {
      return res.status(400).json({
        success: false,
        message: 'Stok tidak mencukupi.',
      });
    }

    const [existing] = await db.query(
      'SELECT id, quantity FROM carts WHERE user_id = ? AND resource_id = ?',
      [req.user.id, resource_id]
    );

    if (existing.length > 0) {
      await db.query(
        'UPDATE carts SET quantity = quantity + ? WHERE id = ?',
        [parseInt(quantity), existing[0].id]
      );
    } else {
      await db.query(
        'INSERT INTO carts (user_id, resource_id, quantity) VALUES (?, ?, ?)',
        [req.user.id, resource_id, parseInt(quantity)]
      );
    }

    return res.json({ success: true, message: 'Item ditambahkan ke keranjang.' });
  } catch (err) {
    return res.status(500).json({ success: false, message: 'Server error.' });
  }
});

// DELETE /api/cart/:id
app.delete('/api/cart/:id', authenticate, async (req, res) => {
  try {
    await db.query(
      'DELETE FROM carts WHERE id = ? AND user_id = ?',
      [req.params.id, req.user.id]
    );
    return res.json({ success: true, message: 'Item dihapus dari keranjang.' });
  } catch (err) {
    return res.status(500).json({ success: false, message: 'Server error.' });
  }
});

// POST /api/cart/checkout
app.post('/api/cart/checkout', authenticate, async (req, res) => {
  const conn = await db.getConnection();
  try {
    await conn.beginTransaction();

    const [items] = await conn.query(
      `SELECT c.quantity, r.id AS resource_id, r.price, r.stock
       FROM carts c
       JOIN resources r ON c.resource_id = r.id
       WHERE c.user_id = ?`,
      [req.user.id]
    );

    if (items.length === 0) {
      await conn.rollback();
      return res.status(400).json({
        success: false,
        message: 'Keranjang kosong.',
      });
    }

    const total = items.reduce(
      (s, i) => s + i.quantity * parseFloat(i.price),
      0
    );

    const [tx] = await conn.query(
      'INSERT INTO transactions (user_id, total_price, status) VALUES (?, ?, ?)',
      [req.user.id, total.toFixed(2), 'completed']
    );

    for (const item of items) {
      if (item.stock < item.quantity) {
        await conn.rollback();
        return res.status(400).json({
          success: false,
          message: `Stok resource #${item.resource_id} tidak mencukupi.`,
        });
      }
      await conn.query(
        'INSERT INTO transaction_items (transaction_id, resource_id, quantity, unit_price) VALUES (?, ?, ?, ?)',
        [tx.insertId, item.resource_id, item.quantity, item.price]
      );
      await conn.query(
        'UPDATE resources SET stock = stock - ? WHERE id = ?',
        [item.quantity, item.resource_id]
      );
    }

    await conn.query('DELETE FROM carts WHERE user_id = ?', [req.user.id]);
    await conn.commit();

    return res.json({
      success       : true,
      message       : 'Checkout berhasil.',
      transaction_id: tx.insertId,
      total,
    });
  } catch (err) {
    await conn.rollback();
    console.error('[checkout]', err);
    return res.status(500).json({ success: false, message: 'Server error.' });
  } finally {
    conn.release();
  }
});

// =============================================================
//  START SERVER
// =============================================================
app.listen(PORT, () => {
  console.log(`\n🚀 Honkai Star Retail API → http://localhost:${PORT}`);
  console.log(`   POST /api/auth/register`);
  console.log(`   POST /api/auth/login`);
  console.log(`   GET  /api/resources`);
  console.log(`   GET  /api/resources/:id`);
  console.log(`   POST/PUT/DELETE /api/resources  (Admin + Bearer Token)\n`);
});

module.exports = app;