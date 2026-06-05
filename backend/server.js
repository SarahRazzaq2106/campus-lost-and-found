const express = require('express');
const cors    = require('cors');
const fs      = require('fs');
const path    = require('path');
require('dotenv').config();

const app  = express();
const PORT = process.env.PORT || 5000;

app.use(cors());
app.use(express.json());

const dbPath = path.join(__dirname, 'db.json');

// Helper to read database
function readDb() {
  try {
    const data = fs.readFileSync(dbPath, 'utf8');
    return JSON.parse(data);
  } catch (err) {
    console.error("Error reading db.json, returning empty structure", err);
    return { users: [], items: [] };
  }
}

// Helper to write database
function writeDb(data) {
  try {
    fs.writeFileSync(dbPath, JSON.stringify(data, null, 2), 'utf8');
  } catch (err) {
    console.error("Error writing to db.json", err);
  }
}

// -------------------------
// Health Check
// -------------------------
app.get('/', (req, res) => {
  res.json({ message: 'Lost & Found API is running (MOCK DB MODE)', status: 'OK' });
});

// =========================================================
// MODULE 1: USERS & AUTHENTICATION
// =========================================================

// CREATE — Register a new student account
app.post('/api/users/signup', (req, res) => {
  const { id, name, email, regId, password, isAdmin } = req.body;

  if (!name || !email || !password) {
    return res.status(400).json({ error: 'Name, email, and password are required' });
  }

  const db = readDb();
  const normalizedEmail = email.trim().toLowerCase();

  // Check unique email
  const existingUser = db.users.find(u => u.email === normalizedEmail);
  if (existingUser) {
    return res.status(400).json({ error: 'An account with this email already exists' });
  }

  const userId      = id || Date.now().toString();
  const adminFlag   = isAdmin || false;
  const userRegId   = regId || 'REG-USER';

  const newUser = {
    id: userId,
    name: name.trim(),
    email: normalizedEmail,
    regId: userRegId,
    isAdmin: adminFlag,
    password: password
  };

  db.users.push(newUser);
  writeDb(db);

  res.status(201).json({
    message: 'Account created successfully',
    user: { id: userId, name: newUser.name, email: newUser.email, regId: userRegId, isAdmin: adminFlag }
  });
});

// READ — Login / Authenticate user
app.post('/api/users/login', (req, res) => {
  const { email, password } = req.body;

  if (!email || !password) {
    return res.status(400).json({ error: 'Email and password are required' });
  }

  const db = readDb();
  const normalizedEmail = email.trim().toLowerCase();

  const user = db.users.find(u => u.email === normalizedEmail);

  if (!user || user.password !== password) {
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
});

// UPDATE — Edit user profile
app.put('/api/users/:id', (req, res) => {
  const { id } = req.params;
  const { name, regId, password } = req.body;

  const db = readDb();
  const userIndex = db.users.findIndex(u => u.id === id);

  if (userIndex === -1) {
    return res.status(404).json({ error: 'User not found' });
  }

  const user = db.users[userIndex];
  if (name) user.name = name.trim();
  if (regId) user.regId = regId.trim();
  if (password && password.trim() !== '') user.password = password.trim();

  writeDb(db);
  res.json({ message: 'Profile updated successfully' });
});

// DELETE — Remove user account
app.delete('/api/users/:id', (req, res) => {
  const { id } = req.params;

  const db = readDb();
  const originalLength = db.users.length;
  db.users = db.users.filter(u => u.id !== id);

  if (db.users.length === originalLength) {
    return res.status(404).json({ error: 'User not found' });
  }

  writeDb(db);
  res.json({ message: 'Account deleted successfully' });
});

// =========================================================
// MODULE 2: LOST & FOUND ITEMS
// =========================================================

// CREATE — Report a lost or found item
app.post('/api/items', (req, res) => {
  const {
    id, name, itemIdentity, description, location,
    date, category, imageUrl, serialNumber, color, status, ownerId
  } = req.body;

  if (!name || !itemIdentity || !category || !ownerId) {
    return res.status(400).json({ error: 'Name, identity, category, and ownerId are required' });
  }

  const db = readDb();
  const itemId     = id || Date.now().toString();
  const itemStatus = status || 'pending';

  const newItem = {
    id: itemId,
    name: name.trim(),
    itemIdentity: itemIdentity.trim(),
    description: (description || '').trim(),
    location: (location || '').trim(),
    date: date || new Date().toISOString().split('T')[0],
    category: category,
    imageUrl: imageUrl || 'https://via.placeholder.com/150',
    serialNumber: serialNumber || 'N/A',
    color: color || 'Unknown',
    status: itemStatus,
    ownerId: ownerId
  };

  db.items.push(newItem);
  writeDb(db);

  res.status(201).json({
    message: 'Item reported successfully',
    item: { id: itemId, name, itemIdentity, status: itemStatus }
  });
});

// READ — Get all items (optionally filter by status or ownerId)
app.get('/api/items', (req, res) => {
  const { status, ownerId } = req.query;
  const db = readDb();

  let filteredItems = [...db.items];

  if (status && ownerId) {
    filteredItems = filteredItems.filter(item => item.status === status && item.ownerId === ownerId);
  } else if (status) {
    filteredItems = filteredItems.filter(item => item.status === status);
  } else if (ownerId) {
    filteredItems = filteredItems.filter(item => item.ownerId === ownerId);
  }

  // Sort by ID desc
  filteredItems.sort((a, b) => b.id.localeCompare(a.id));

  res.json(filteredItems);
});

// UPDATE — Modify item details or change status (approve/reject)
app.put('/api/items/:id', (req, res) => {
  const { id } = req.params;
  const { name, itemIdentity, description, location, status, serialNumber, color, imageUrl } = req.body;

  const db = readDb();
  const itemIndex = db.items.findIndex(item => item.id === id);

  if (itemIndex === -1) {
    return res.status(404).json({ error: 'Item not found' });
  }

  const item = db.items[itemIndex];
  if (name !== undefined && name !== null) item.name = name.trim();
  if (itemIdentity !== undefined && itemIdentity !== null) item.itemIdentity = itemIdentity.trim();
  if (description !== undefined && description !== null) item.description = description.trim();
  if (location !== undefined && location !== null) item.location = location.trim();
  if (status !== undefined && status !== null) item.status = status;
  if (serialNumber !== undefined && serialNumber !== null) item.serialNumber = serialNumber;
  if (color !== undefined && color !== null) item.color = color;
  if (imageUrl !== undefined && imageUrl !== null) item.imageUrl = imageUrl;

  writeDb(db);
  res.json({ message: 'Item updated successfully' });
});

// DELETE — Remove an item report
app.delete('/api/items/:id', (req, res) => {
  const { id } = req.params;

  const db = readDb();
  const originalLength = db.items.length;
  db.items = db.items.filter(item => item.id !== id);

  if (db.items.length === originalLength) {
    return res.status(404).json({ error: 'Item not found' });
  }

  writeDb(db);
  res.json({ message: 'Item deleted successfully' });
});

// -------------------------
// Start Server
// -------------------------
app.listen(PORT, () => {
  console.log(`\n  Lost & Found Server is running (MOCK DB MODE)`);
  console.log(`  URL: http://localhost:${PORT}`);
  console.log(`  Data persists in: ${dbPath}\n`);
});
