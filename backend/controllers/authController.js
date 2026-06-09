const bcrypt = require('bcryptjs');
const jwt = require('jsonwebtoken');
const { v4: uuidv4 } = require('uuid');
const { OAuth2Client } = require('google-auth-library');
const { pool } = require('../config/database');
require('dotenv').config();

const googleClient = new OAuth2Client(process.env.GOOGLE_CLIENT_ID);

// ── Helper: generate JWT ─────────────────────────────────────────────────────
// Token will always be alphanumeric and well over 20 characters
const generateToken = (user) => {
  return jwt.sign(
    {
      id:       user.id,
      email:    user.email,
      username: user.username,
      role:     user.role,
    },
    process.env.JWT_SECRET,
    { expiresIn: process.env.JWT_EXPIRES_IN || '7d' }
  );
};

// ── POST /api/auth/register ──────────────────────────────────────────────────
const register = async (req, res) => {
  try {
    const { username, email, password, role } = req.body;

    // Validation
    if (!username || username.trim().length < 3) {
      return res.status(400).json({
        success: false,
        message: 'Username must be at least 3 characters long.',
      });
    }

    if (!email || !/^[^\s@]+@[^\s@]+\.[^\s@]+$/.test(email)) {
      return res.status(400).json({
        success: false,
        message: 'Please provide a valid email address.',
      });
    }

    if (!password || password.length < 8) {
      return res.status(400).json({
        success: false,
        message: 'Password must be at least 8 characters long.',
      });
    }

    // Only allow 'user' role via public register; admin must be seeded
    const assignedRole = role === 'admin' ? 'user' : (role || 'user');

    // Check duplicate email
    const [existing] = await pool.query(
      'SELECT id FROM users WHERE email = ?',
      [email.toLowerCase()]
    );
    if (existing.length > 0) {
      return res.status(409).json({
        success: false,
        message: 'An account with this email already exists.',
      });
    }

    const hashedPassword = await bcrypt.hash(password, 10);
    const userId = uuidv4();

    await pool.query(
      `INSERT INTO users (id, username, email, password, role)
       VALUES (?, ?, ?, ?, ?)`,
      [userId, username.trim(), email.toLowerCase(), hashedPassword, assignedRole]
    );

    const [rows] = await pool.query('SELECT * FROM users WHERE id = ?', [userId]);
    const newUser = rows[0];
    const token = generateToken(newUser);

    return res.status(201).json({
      success: true,
      message: 'Account created successfully.',
      data: {
        token,
        user: {
          id:       newUser.id,
          username: newUser.username,
          email:    newUser.email,
          role:     newUser.role,
        },
      },
    });
  } catch (error) {
    console.error('Register error:', error);
    return res.status(500).json({
      success: false,
      message: 'Internal server error during registration.',
    });
  }
};

// ── POST /api/auth/login ─────────────────────────────────────────────────────
const login = async (req, res) => {
  try {
    const { email, password } = req.body;

    if (!email || !password) {
      return res.status(400).json({
        success: false,
        message: 'Email and password are required.',
      });
    }

    const [rows] = await pool.query(
      'SELECT * FROM users WHERE email = ? AND oauth_provider IS NULL',
      [email.toLowerCase()]
    );

    if (rows.length === 0) {
      return res.status(401).json({
        success: false,
        message: 'Invalid email or password.',
      });
    }

    const user = rows[0];
    const isPasswordValid = await bcrypt.compare(password, user.password);

    if (!isPasswordValid) {
      return res.status(401).json({
        success: false,
        message: 'Invalid email or password.',
      });
    }

    const token = generateToken(user);

    return res.status(200).json({
      success: true,
      message: 'Login successful.',
      data: {
        token,
        user: {
          id:       user.id,
          username: user.username,
          email:    user.email,
          role:     user.role,
        },
      },
    });
  } catch (error) {
    console.error('Login error:', error);
    return res.status(500).json({
      success: false,
      message: 'Internal server error during login.',
    });
  }
};

// ── POST /api/auth/google ────────────────────────────────────────────────────
// Accepts the Google ID token sent by the Flutter app after Sign-In
const googleLogin = async (req, res) => {
  try {
    const { idToken, role } = req.body;

    if (!idToken) {
      return res.status(400).json({
        success: false,
        message: 'Google ID token is required.',
      });
    }

    // Verify the token with Google
    const ticket = await googleClient.verifyIdToken({
      idToken,
      audience: process.env.GOOGLE_CLIENT_ID,
    });

    const payload = ticket.getPayload();
    const { sub: googleId, email, name: username, picture } = payload;

    if (!email) {
      return res.status(400).json({
        success: false,
        message: 'Google account does not have a public email.',
      });
    }

    // Only 'user' role for OAuth sign-in
    const assignedRole = 'user';

    // Find or create the user
    const [existing] = await pool.query(
      'SELECT * FROM users WHERE oauth_provider = ? AND oauth_id = ?',
      ['google', googleId]
    );

    let user;

    if (existing.length > 0) {
      user = existing[0];
    } else {
      // Check if email already registered via password
      const [emailCheck] = await pool.query(
        'SELECT * FROM users WHERE email = ?',
        [email.toLowerCase()]
      );

      if (emailCheck.length > 0) {
        // Link Google to existing account
        await pool.query(
          'UPDATE users SET oauth_provider = ?, oauth_id = ? WHERE email = ?',
          ['google', googleId, email.toLowerCase()]
        );
        user = emailCheck[0];
      } else {
        // Brand new user via Google
        const userId = uuidv4();
        await pool.query(
          `INSERT INTO users (id, username, email, role, oauth_provider, oauth_id)
           VALUES (?, ?, ?, ?, 'google', ?)`,
          [userId, username || email.split('@')[0], email.toLowerCase(), assignedRole, googleId]
        );
        const [newRows] = await pool.query('SELECT * FROM users WHERE id = ?', [userId]);
        user = newRows[0];
      }
    }

    const token = generateToken(user);

    return res.status(200).json({
      success: true,
      message: 'Google login successful.',
      data: {
        token,
        user: {
          id:       user.id,
          username: user.username,
          email:    user.email,
          role:     user.role,
        },
      },
    });
  } catch (error) {
    console.error('Google login error:', error);
    return res.status(500).json({
      success: false,
      message: 'Failed to authenticate with Google.',
    });
  }
};

// ── GET /api/auth/me ─────────────────────────────────────────────────────────
const getMe = async (req, res) => {
  try {
    const [rows] = await pool.query(
      'SELECT id, username, email, role, created_at FROM users WHERE id = ?',
      [req.user.id]
    );

    if (rows.length === 0) {
      return res.status(404).json({
        success: false,
        message: 'User not found.',
      });
    }

    return res.status(200).json({
      success: true,
      data: { user: rows[0] },
    });
  } catch (error) {
    console.error('Get me error:', error);
    return res.status(500).json({
      success: false,
      message: 'Internal server error.',
    });
  }
};

module.exports = { register, login, googleLogin, getMe };