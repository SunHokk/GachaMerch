const mysql = require('mysql2/promise');
require('dotenv').config();

// Create connection pool
const pool = mysql.createPool({
  host: process.env.DB_HOST || 'localhost',
  port: process.env.DB_PORT || 3306,
  user: process.env.DB_USER || 'root',
  password: process.env.DB_PASSWORD || '',
  database: process.env.DB_NAME || 'honkai_star_retail',
  waitForConnections: true,
  connectionLimit: 10,
  queueLimit: 0,
});

// Initialize database schema
const initializeDatabase = async () => {
  const connection = await pool.getConnection();
  try {
    // ── Users table ──────────────────────────────────────────────────────────
    await connection.query(`
      CREATE TABLE IF NOT EXISTS users (
        id           VARCHAR(36)  PRIMARY KEY,
        username     VARCHAR(100) NOT NULL,
        email        VARCHAR(255) NOT NULL UNIQUE,
        password     VARCHAR(255),
        role         ENUM('user','admin') NOT NULL DEFAULT 'user',
        oauth_provider VARCHAR(50),
        oauth_id     VARCHAR(255),
        created_at   TIMESTAMP    NOT NULL DEFAULT CURRENT_TIMESTAMP,
        updated_at   TIMESTAMP    NOT NULL DEFAULT CURRENT_TIMESTAMP ON UPDATE CURRENT_TIMESTAMP
      )
    `);

    // ── Resources table (galactic resources) ────────────────────────────────
    await connection.query(`
      CREATE TABLE IF NOT EXISTS resources (
        id           VARCHAR(36)   PRIMARY KEY,
        name         VARCHAR(255)  NOT NULL,
        category     ENUM('Oneiric Shard','Pass','Misc') NOT NULL,
        description  TEXT          NOT NULL,
        stock        INT           NOT NULL DEFAULT 0,
        image        VARCHAR(500)  NOT NULL,
        price        DECIMAL(10,2) NOT NULL,
        is_active    TINYINT(1)    NOT NULL DEFAULT 1,
        created_at   TIMESTAMP     NOT NULL DEFAULT CURRENT_TIMESTAMP,
        updated_at   TIMESTAMP     NOT NULL DEFAULT CURRENT_TIMESTAMP ON UPDATE CURRENT_TIMESTAMP
      )
    `);

    // ── Light cones table ────────────────────────────────────────────────────
    await connection.query(`
      CREATE TABLE IF NOT EXISTS light_cones (
        id           VARCHAR(36)   PRIMARY KEY,
        name         VARCHAR(255)  NOT NULL,
        star_rating  TINYINT       NOT NULL CHECK (star_rating IN (3, 4, 5)),
        description  TEXT          NOT NULL,
        stock        INT           NOT NULL DEFAULT 1,
        image        VARCHAR(500)  NOT NULL,
        price        DECIMAL(10,2) NOT NULL,
        is_active    TINYINT(1)    NOT NULL DEFAULT 1,
        created_at   TIMESTAMP     NOT NULL DEFAULT CURRENT_TIMESTAMP,
        updated_at   TIMESTAMP     NOT NULL DEFAULT CURRENT_TIMESTAMP ON UPDATE CURRENT_TIMESTAMP
      )
    `);

    // ── Orders table ─────────────────────────────────────────────────────────
    await connection.query(`
      CREATE TABLE IF NOT EXISTS orders (
        id           VARCHAR(36)   PRIMARY KEY,
        user_id      VARCHAR(36)   NOT NULL,
        total_amount DECIMAL(10,2) NOT NULL,
        status       ENUM('pending','completed','cancelled') NOT NULL DEFAULT 'pending',
        created_at   TIMESTAMP     NOT NULL DEFAULT CURRENT_TIMESTAMP,
        updated_at   TIMESTAMP     NOT NULL DEFAULT CURRENT_TIMESTAMP ON UPDATE CURRENT_TIMESTAMP,
        FOREIGN KEY (user_id) REFERENCES users(id) ON DELETE CASCADE
      )
    `);

    // ── Order items table ────────────────────────────────────────────────────
    await connection.query(`
      CREATE TABLE IF NOT EXISTS order_items (
        id           VARCHAR(36)   PRIMARY KEY,
        order_id     VARCHAR(36)   NOT NULL,
        item_type    ENUM('resource','light_cone') NOT NULL,
        item_id      VARCHAR(36)   NOT NULL,
        item_name    VARCHAR(255)  NOT NULL,
        quantity     INT           NOT NULL DEFAULT 1,
        unit_price   DECIMAL(10,2) NOT NULL,
        subtotal     DECIMAL(10,2) NOT NULL,
        created_at   TIMESTAMP     NOT NULL DEFAULT CURRENT_TIMESTAMP,
        FOREIGN KEY (order_id) REFERENCES orders(id) ON DELETE CASCADE
      )
    `);

    // ── Seed default admin account ───────────────────────────────────────────
    const bcrypt = require('bcryptjs');
    const { v4: uuidv4 } = require('uuid');

    const [admins] = await connection.query(
      `SELECT id FROM users WHERE email = 'admin@honkaistarretail.com'`
    );

    if (admins.length === 0) {
      const adminId = uuidv4();
      const hashedPassword = await bcrypt.hash('Admin@123', 10);
      await connection.query(`
        INSERT INTO users (id, username, email, password, role)
        VALUES (?, 'StarAdmin', 'admin@honkaistarretail.com', ?, 'admin')
      `, [adminId, hashedPassword]);
      console.log('Default admin seeded — email: admin@honkaistarretail.com | password: Admin@123');
    }

    // ── Seed default user account ────────────────────────────────────────────
    const [users] = await connection.query(
      `SELECT id FROM users WHERE email = 'user@honkaistarretail.com'`
    );

    if (users.length === 0) {
      const userId = uuidv4();
      const hashedPassword = await bcrypt.hash('User@123', 10);
      await connection.query(`
        INSERT INTO users (id, username, email, password, role)
        VALUES (?, 'Trailblazer', 'user@honkaistarretail.com', ?, 'user')
      `, [userId, hashedPassword]);
      console.log('Default user seeded  — email: user@honkaistarretail.com  | password: User@123');
    }

    console.log('Database schema initialized successfully.');
  } catch (error) {
    console.error('Database initialization error:', error);
    throw error;
  } finally {
    connection.release();
  }
};

module.exports = { pool, initializeDatabase };