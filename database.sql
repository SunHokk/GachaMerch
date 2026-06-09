-- ============================================================
-- Honkai Star Retail — Database Setup Script
-- ============================================================
-- Instructions:
-- 1. Open phpMyAdmin
-- 2. Click on the SQL tab
-- 3. Paste this entire script and click Go
-- 4. Then run "npm run dev" in the backend folder
--    to start the server and seed the default accounts
-- ============================================================
-- Default Accounts (seeded automatically by the backend):
--   Admin     : admin@honkaistarretail.com / Admin@123
--   Trailblazer: user@honkaistarretail.com  / User@123
-- ============================================================

CREATE DATABASE IF NOT EXISTS honkai_star_retail
  CHARACTER SET utf8mb4
  COLLATE utf8mb4_unicode_ci;

USE honkai_star_retail;

-- ── Users ─────────────────────────────────────────────────────────────────
CREATE TABLE IF NOT EXISTS users (
  id             VARCHAR(36)  PRIMARY KEY,
  username       VARCHAR(100) NOT NULL,
  email          VARCHAR(255) NOT NULL UNIQUE,
  password       VARCHAR(255),
  role           ENUM('user','admin') NOT NULL DEFAULT 'user',
  oauth_provider VARCHAR(50),
  oauth_id       VARCHAR(255),
  created_at     TIMESTAMP    NOT NULL DEFAULT CURRENT_TIMESTAMP,
  updated_at     TIMESTAMP    NOT NULL DEFAULT CURRENT_TIMESTAMP ON UPDATE CURRENT_TIMESTAMP
);

-- ── Galactic Resources ────────────────────────────────────────────────────
CREATE TABLE IF NOT EXISTS resources (
  id          VARCHAR(36)   PRIMARY KEY,
  name        VARCHAR(255)  NOT NULL,
  category    ENUM('Oneiric Shard','Pass','Misc') NOT NULL,
  description TEXT          NOT NULL,
  stock       INT           NOT NULL DEFAULT 0,
  image       VARCHAR(500)  NOT NULL,
  price       DECIMAL(10,2) NOT NULL,
  is_active   TINYINT(1)    NOT NULL DEFAULT 1,
  created_at  TIMESTAMP     NOT NULL DEFAULT CURRENT_TIMESTAMP,
  updated_at  TIMESTAMP     NOT NULL DEFAULT CURRENT_TIMESTAMP ON UPDATE CURRENT_TIMESTAMP
);

-- ── Light Cones ───────────────────────────────────────────────────────────
CREATE TABLE IF NOT EXISTS light_cones (
  id          VARCHAR(36)   PRIMARY KEY,
  name        VARCHAR(255)  NOT NULL,
  star_rating TINYINT       NOT NULL CHECK (star_rating IN (3, 4, 5)),
  description TEXT          NOT NULL,
  stock       INT           NOT NULL DEFAULT 1,
  image       VARCHAR(500)  NOT NULL,
  price       DECIMAL(10,2) NOT NULL,
  is_active   TINYINT(1)    NOT NULL DEFAULT 1,
  created_at  TIMESTAMP     NOT NULL DEFAULT CURRENT_TIMESTAMP,
  updated_at  TIMESTAMP     NOT NULL DEFAULT CURRENT_TIMESTAMP ON UPDATE CURRENT_TIMESTAMP
);

-- ── Orders ────────────────────────────────────────────────────────────────
CREATE TABLE IF NOT EXISTS orders (
  id           VARCHAR(36)   PRIMARY KEY,
  user_id      VARCHAR(36)   NOT NULL,
  total_amount DECIMAL(10,2) NOT NULL,
  status       ENUM('pending','completed','cancelled') NOT NULL DEFAULT 'pending',
  created_at   TIMESTAMP     NOT NULL DEFAULT CURRENT_TIMESTAMP,
  updated_at   TIMESTAMP     NOT NULL DEFAULT CURRENT_TIMESTAMP ON UPDATE CURRENT_TIMESTAMP,
  FOREIGN KEY (user_id) REFERENCES users(id) ON DELETE CASCADE
);

-- ── Order Items ───────────────────────────────────────────────────────────
CREATE TABLE IF NOT EXISTS order_items (
  id         VARCHAR(36)   PRIMARY KEY,
  order_id   VARCHAR(36)   NOT NULL,
  item_type  ENUM('resource','light_cone') NOT NULL,
  item_id    VARCHAR(36)   NOT NULL,
  item_name  VARCHAR(255)  NOT NULL,
  quantity   INT           NOT NULL DEFAULT 1,
  unit_price DECIMAL(10,2) NOT NULL,
  subtotal   DECIMAL(10,2) NOT NULL,
  created_at TIMESTAMP     NOT NULL DEFAULT CURRENT_TIMESTAMP,
  FOREIGN KEY (order_id) REFERENCES orders(id) ON DELETE CASCADE
);

-- ── Seed accounts are handled automatically by the backend ────────────────
-- Simply run "npm run dev" after importing this file.
-- The backend will detect that no accounts exist and create them with
-- properly bcrypt-hashed passwords automatically.
--
-- Default Admin:      admin@honkaistarretail.com / Admin@123
-- Default Trailblazer: user@honkaistarretail.com / User@123