const express = require('express');
const cors    = require('cors');
const pool    = require('./db');
require('dotenv').config();

const app  = express();
const PORT = process.env.PORT || 5000;

// Allow all origins (Flutter app on localhost or emulator)
app.use(cors());
app.use(express.json());

// -------------------------
// Health Check
// -------------------------
app.get('/', (req, res) => {
  res.json({ message: 'Lost & Found API is running', status: 'OK' });
});

// =========================================================
// MODULE 1: USERS & AUTHENTICATION
// =========================================================

// CREATE — Register a new student account
app.post('/api/users/signup', async (req, res) => {
  const { id, name, email, regId, password, isAdmin } = req.body;

  if (!name || !email || !password) {
    return res.status(400).json({ error: 'Name, email, and password are required' });
  }

  try {
    const userId      = id || Date.now().toString();
    const adminFlag   = isAdmin || false;
    const userRegId   = regId || 'REG-USER';

    await pool.query(
      'INSERT INTO users (id, name, email, regId, isAdmin, password) VALUES (?, ?, ?, ?, ?, ?)',
      [userId, name.trim(), email.trim().toLowerCase(), userRegId, adminFlag, password]
    );

    res.status(201).json({
      message: 'Account created successfully',
      user: { id: userId, name, email, regId: userRegId, isAdmin: adminFlag }
    });
  } catch (err) {
    if (err.code === 'ER_DUP_ENTRY') {
      return res.status(400).json({ error: 'An account with this email already exists' });
    }
    console.error('Signup error:', err.message);
    res.status(500).json({ error: 'Server error during signup' });
  }
});

// READ — Login / Authenticate user
app.post('/api/users/login', async (req, res) => {
  const { email, password } = req.body;

  if (!email || !password) {
    return res.status(400).json({ error: 'Email and password are required' });
  }

  try {
    const [rows] = await pool.query(
      'SELECT * FROM users WHERE email = ?',
      [email.trim().toLowerCase()]
    );

    if (rows.length === 0) {
      return res.status(401).json({ error: 'Incorrect email or password' });
    }

    const user = rows[0];

    if (user.password !== password) {
      return res.status(401).json({ error: 'Incorrect email or password' });
    }

    res.json({
      message: 'Login successful',
      user: {
        id:      user.id,
        name:    user.name,
        email:   user.email,
        regId:   user.regId,
        isAdmin: user.isAdmin === 1 || user.isAdmin === true
      }
    });
  } catch (err) {
    console.error('Login error:', err.message);
    res.status(500).json({ error: 'Server error during login' });
  }
});

// UPDATE — Edit user profile
app.put('/api/users/:id', async (req, res) => {
  const { id } = req.params;
  const { name, regId, password } = req.body;

  try {
    // Only update password if a non-empty value is provided
    const safePassword = (password && password.trim() !== '') ? password : null;

    const [result] = await pool.query(
      `UPDATE users
         SET name     = COALESCE(?, name),
             regId    = COALESCE(?, regId),
             password = COALESCE(?, password)
       WHERE id = ?`,
      [name || null, regId || null, safePassword, id]
    );

    if (result.affectedRows === 0) {
      return res.status(404).json({ error: 'User not found' });
    }

    res.json({ message: 'Profile updated successfully' });
  } catch (err) {
    console.error('Update user error:', err.message);
    res.status(500).json({ error: 'Server error during profile update' });
  }
});

// DELETE — Remove user account
app.delete('/api/users/:id', async (req, res) => {
  const { id } = req.params;

  try {
    const [result] = await pool.query('DELETE FROM users WHERE id = ?', [id]);

    if (result.affectedRows === 0) {
      return res.status(404).json({ error: 'User not found' });
    }

    res.json({ message: 'Account deleted successfully' });
  } catch (err) {
    console.error('Delete user error:', err.message);
    res.status(500).json({ error: 'Server error during account deletion' });
  }
});

// =========================================================
// MODULE 2: LOST & FOUND ITEMS
// =========================================================

// CREATE — Report a lost or found item
app.post('/api/items', async (req, res) => {
  const {
    id, name, itemIdentity, description, location,
    date, category, imageUrl, serialNumber, color, status, ownerId
  } = req.body;

  if (!name || !itemIdentity || !category || !ownerId) {
    return res.status(400).json({ error: 'Name, identity, category, and ownerId are required' });
  }

  try {
    const itemId     = id || Date.now().toString();
    const itemStatus = status || 'pending';

    await pool.query(
      `INSERT INTO items
         (id, name, itemIdentity, description, location, date, category, imageUrl, serialNumber, color, status, ownerId)
       VALUES (?, ?, ?, ?, ?, ?, ?, ?, ?, ?, ?, ?)`,
      [
        itemId,
        name.trim(),
        itemIdentity.trim(),
        (description || '').trim(),
        (location || '').trim(),
        date || new Date().toISOString().split('T')[0],
        category,
        imageUrl || 'https://via.placeholder.com/150',
        serialNumber || 'N/A',
        color || 'Unknown',
        itemStatus,
        ownerId
      ]
    );

    res.status(201).json({
      message: 'Item reported successfully',
      item: { id: itemId, name, itemIdentity, status: itemStatus }
    });
  } catch (err) {
    console.error('Add item error:', err.message);
    res.status(500).json({ error: 'Server error while saving item' });
  }
});

// READ — Get all items (optionally filter by status or ownerId)
app.get('/api/items', async (req, res) => {
  const { status, ownerId } = req.query;

  try {
    let sql    = 'SELECT * FROM items';
    const params = [];

    if (status && ownerId) {
      sql += ' WHERE status = ? AND ownerId = ?';
      params.push(status, ownerId);
    } else if (status) {
      sql += ' WHERE status = ?';
      params.push(status);
    } else if (ownerId) {
      sql += ' WHERE ownerId = ?';
      params.push(ownerId);
    }

    sql += ' ORDER BY id DESC';

    const [rows] = await pool.query(sql, params);
    res.json(rows);
  } catch (err) {
    console.error('Fetch items error:', err.message);
    res.status(500).json({ error: 'Server error while fetching items' });
  }
});

// UPDATE — Modify item details or change status (approve/reject)
app.put('/api/items/:id', async (req, res) => {
  const { id } = req.params;
  const { name, itemIdentity, description, location, status, serialNumber, color, imageUrl } = req.body;

  try {
    const [result] = await pool.query(
      `UPDATE items
          SET name         = COALESCE(?, name),
              itemIdentity = COALESCE(?, itemIdentity),
              description  = COALESCE(?, description),
              location     = COALESCE(?, location),
              status       = COALESCE(?, status),
              serialNumber = COALESCE(?, serialNumber),
              color        = COALESCE(?, color),
              imageUrl     = COALESCE(?, imageUrl)
        WHERE id = ?`,
      [name || null, itemIdentity || null, description || null,
       location || null, status || null, serialNumber || null, color || null, imageUrl || null, id]
    );

    if (result.affectedRows === 0) {
      return res.status(404).json({ error: 'Item not found' });
    }

    res.json({ message: 'Item updated successfully' });
  } catch (err) {
    console.error('Update item error:', err.message);
    res.status(500).json({ error: 'Server error while updating item' });
  }
});

// DELETE — Remove an item report
app.delete('/api/items/:id', async (req, res) => {
  const { id } = req.params;

  try {
    const [result] = await pool.query('DELETE FROM items WHERE id = ?', [id]);

    if (result.affectedRows === 0) {
      return res.status(404).json({ error: 'Item not found' });
    }

    res.json({ message: 'Item deleted successfully' });
  } catch (err) {
    console.error('Delete item error:', err.message);
    res.status(500).json({ error: 'Server error while deleting item' });
  }
});

// -------------------------
// Start Server
// -------------------------
app.listen(PORT, () => {
  console.log(`\n  Lost & Found Server is running`);
  console.log(`  URL: http://localhost:${PORT}`);
  console.log(`  Database: ${process.env.DB_NAME || 'lost_found_db'}\n`);
});
