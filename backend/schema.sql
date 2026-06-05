-- ============================================================
-- Lost & Found Management System - Database Schema
-- Run this file in MySQL Workbench to set up the database
-- ============================================================

CREATE DATABASE IF NOT EXISTS lost_found_db;
USE lost_found_db;

-- -------------------------
-- Table 1: Users
-- -------------------------
CREATE TABLE IF NOT EXISTS users (
    id          VARCHAR(255)  PRIMARY KEY,
    name        VARCHAR(255)  NOT NULL,
    email       VARCHAR(255)  NOT NULL UNIQUE,
    regId       VARCHAR(255)  NOT NULL DEFAULT 'REG-USER',
    isAdmin     BOOLEAN       NOT NULL DEFAULT FALSE,
    password    VARCHAR(255)  NOT NULL
);

-- -------------------------
-- Table 2: Items
-- -------------------------
CREATE TABLE IF NOT EXISTS items (
    id           VARCHAR(255)  PRIMARY KEY,
    name         VARCHAR(255)  NOT NULL,
    itemIdentity VARCHAR(255)  NOT NULL,
    description  TEXT          NOT NULL,
    location     VARCHAR(255)  NOT NULL DEFAULT '',
    date         VARCHAR(50)   NOT NULL,
    category     VARCHAR(50)   NOT NULL,
    imageUrl     VARCHAR(500)  NOT NULL DEFAULT 'https://via.placeholder.com/150',
    serialNumber VARCHAR(255)  NOT NULL DEFAULT 'N/A',
    color        VARCHAR(100)  NOT NULL DEFAULT 'Unknown',
    status       VARCHAR(50)   NOT NULL DEFAULT 'pending',
    ownerId      VARCHAR(255)  NOT NULL
);

-- -------------------------
-- Default Admin Account
-- Email: admin@uni.edu | Password: admin123
-- -------------------------
INSERT INTO users (id, name, email, regId, isAdmin, password)
VALUES ('admin_001', 'University Admin', 'admin@uni.edu', 'ADMIN-001', TRUE, 'admin123')
ON DUPLICATE KEY UPDATE id = id;

-- -------------------------
-- Sample Seed Data
-- -------------------------
INSERT INTO items (id, name, itemIdentity, description, location, date, category, imageUrl, serialNumber, color, status, ownerId)
VALUES
  ('item_001', 'Blue Water Bottle',  'Tupperware Bottle',  'Lost my blue Tupperware water bottle near the cafeteria seating area.',  'Cafeteria',      '2024-04-12', 'Lost',  'https://via.placeholder.com/150', 'N/A',    'Blue',  'approved', 'system'),
  ('item_002', 'Apple AirPods',      'AirPods Pro',        'Found a pair of white AirPods on the table at Library, 2nd floor.',      'Library',        '2024-04-13', 'Found', 'https://via.placeholder.com/150', 'SN12345','White', 'approved', 'system'),
  ('item_003', 'Spiral Notebook',    'Physics Notebook',   'Black spiral notebook with handwritten physics notes inside cover.',      'Room 304',       '2024-04-10', 'Lost',  'https://via.placeholder.com/150', 'N/A',    'Black', 'approved', 'system'),
  ('item_004', 'Student ID Card',    'COMSATS ID',         'Found a student ID card near the main gate security desk.',              'Main Gate',      '2024-04-15', 'Found', 'https://via.placeholder.com/150', 'N/A',    'White', 'approved', 'system'),
  ('item_005', 'USB Drive',          '16GB SanDisk',       'Lost a small black SanDisk USB drive in Computer Lab 2.',                'Computer Lab 2', '2024-04-16', 'Lost',  'https://via.placeholder.com/150', 'N/A',    'Black', 'approved', 'system')
ON DUPLICATE KEY UPDATE id = id;
