const crypto = require('crypto');
const express = require('express');
const { readDb, writeDb } = require('../data/store');

const router = express.Router();

function hashPassword(password) {
  const salt = crypto.randomBytes(16).toString('hex');
  const hash = crypto.scryptSync(password, salt, 64).toString('hex');
  return `${salt}:${hash}`;
}

function verifyPassword(password, storedHash) {
  const [salt, originalHex] = String(storedHash).split(':');
  if (!salt || !originalHex) return false;
  const candidate = crypto.scryptSync(password, salt, 64);
  const original = Buffer.from(originalHex, 'hex');
  if (candidate.length !== original.length) return false;
  return crypto.timingSafeEqual(candidate, original);
}

function sanitizeUser(user) {
  return {
    id: user.id,
    name: user.name,
    email: user.email,
    createdAt: user.createdAt,
  };
}

function createSession(db, userId) {
  const token = crypto.randomBytes(24).toString('hex');
  db.sessions.push({
    token,
    userId,
    createdAt: new Date().toISOString(),
  });
  return token;
}

// POST /api/auth/register
router.post('/register', (req, res) => {
  const { name, email, password, confirmPassword } = req.body || {};
  const trimmedName = String(name || '').trim();
  const normalizedEmail = String(email || '').trim().toLowerCase();
  const rawPassword = String(password || '');

  if (!trimmedName || !normalizedEmail || !rawPassword) {
    return res.status(400).json({ error: 'name, email, and password are required' });
  }
  if (!normalizedEmail.includes('@') || !normalizedEmail.includes('.')) {
    return res.status(400).json({ error: 'Please provide a valid email address' });
  }
  if (rawPassword.length < 6) {
    return res.status(400).json({ error: 'Password must be at least 6 characters' });
  }
  if (confirmPassword !== undefined && String(confirmPassword) !== rawPassword) {
    return res.status(400).json({ error: 'Passwords do not match' });
  }

  const db = readDb();
  const exists = db.users.some((u) => u.email === normalizedEmail);
  if (exists) {
    return res.status(409).json({ error: 'An account with this email already exists' });
  }

  const user = {
    id: `usr-${Date.now()}`,
    name: trimmedName,
    email: normalizedEmail,
    passwordHash: hashPassword(rawPassword),
    createdAt: new Date().toISOString(),
  };

  db.users.push(user);
  const token = createSession(db, user.id);
  writeDb(db);

  res.status(201).json({ user: sanitizeUser(user), token });
});

// POST /api/auth/login
router.post('/login', (req, res) => {
  const { email, password } = req.body || {};
  const normalizedEmail = String(email || '').trim().toLowerCase();
  const rawPassword = String(password || '');

  if (!normalizedEmail || !rawPassword) {
    return res.status(400).json({ error: 'email and password are required' });
  }

  const db = readDb();
  const user = db.users.find((u) => u.email === normalizedEmail);
  if (!user || !verifyPassword(rawPassword, user.passwordHash)) {
    return res.status(401).json({ error: 'Invalid email or password' });
  }

  const token = createSession(db, user.id);
  writeDb(db);

  res.json({ user: sanitizeUser(user), token });
});

// GET /api/auth/me
router.get('/me', (req, res) => {
  const header = req.headers.authorization || '';
  const token = header.startsWith('Bearer ') ? header.slice(7).trim() : '';
  if (!token) {
    return res.status(401).json({ error: 'Missing Bearer token' });
  }

  const db = readDb();
  const session = db.sessions.find((s) => s.token === token);
  if (!session) {
    return res.status(401).json({ error: 'Invalid or expired token' });
  }

  const user = db.users.find((u) => u.id === session.userId);
  if (!user) {
    return res.status(404).json({ error: 'User not found' });
  }

  res.json({ user: sanitizeUser(user) });
});

module.exports = router;
