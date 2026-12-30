const crypto = require('crypto');
const express = require('express');
const { readDb, writeDb } = require('../data/store');
const { isMongoConnected } = require('../db/mongoose');
const Session = require('../models/session.model');
const User = require('../models/user.model');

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
    id: String(user.id || user._id),
    name: user.name,
    email: user.email,
    createdAt: user.createdAt,
  };
}

function extractBearerToken(req) {
  const header = req.headers.authorization || '';
  return header.startsWith('Bearer ') ? header.slice(7).trim() : '';
}

async function createSession(userId) {
  const token = crypto.randomBytes(24).toString('hex');
  if (isMongoConnected()) {
    await Session.create({ token, userId: String(userId) });
    return token;
  }
  const db = readDb();
  db.sessions.push({
    token,
    userId: String(userId),
    createdAt: new Date().toISOString(),
  });
  writeDb(db);
  return token;
}

// POST /api/auth/register
router.post('/register', async (req, res, next) => {
  try {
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

    if (isMongoConnected()) {
      const existing = await User.findOne({ email: normalizedEmail }).lean();
      if (existing) {
        return res.status(409).json({ error: 'An account with this email already exists' });
      }
      const created = await User.create({
        name: trimmedName,
        email: normalizedEmail,
        passwordHash: hashPassword(rawPassword),
      });
      const token = await createSession(created._id);
      return res.status(201).json({ user: sanitizeUser(created), token });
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
    writeDb(db);
    const token = await createSession(user.id);

    res.status(201).json({ user: sanitizeUser(user), token });
  } catch (err) {
    next(err);
  }
});

// POST /api/auth/login
router.post('/login', async (req, res, next) => {
  try {
    const { email, password } = req.body || {};
    const normalizedEmail = String(email || '').trim().toLowerCase();
    const rawPassword = String(password || '');

    if (!normalizedEmail || !rawPassword) {
      return res.status(400).json({ error: 'email and password are required' });
    }

    if (isMongoConnected()) {
      const user = await User.findOne({ email: normalizedEmail }).lean();
      if (!user || !verifyPassword(rawPassword, user.passwordHash)) {
        return res.status(401).json({ error: 'Invalid email or password' });
      }
      const token = await createSession(user._id);
      return res.json({ user: sanitizeUser(user), token });
    }

    const db = readDb();
    const user = db.users.find((u) => u.email === normalizedEmail);
    if (!user || !verifyPassword(rawPassword, user.passwordHash)) {
      return res.status(401).json({ error: 'Invalid email or password' });
    }

    const token = await createSession(user.id);
    res.json({ user: sanitizeUser(user), token });
  } catch (err) {
    next(err);
  }
});

// POST /api/auth/logout
router.post('/logout', async (req, res, next) => {
  try {
    const token = extractBearerToken(req);
    if (token) {
      if (isMongoConnected()) {
        await Session.deleteOne({ token });
      } else {
        const db = readDb();
        db.sessions = db.sessions.filter((s) => s.token !== token);
        writeDb(db);
      }
    }
    res.json({ loggedOut: true });
  } catch (err) {
    next(err);
  }
});

// GET /api/auth/me
router.get('/me', async (req, res, next) => {
  try {
    const token = extractBearerToken(req);
    if (!token) {
      return res.status(401).json({ error: 'Missing Bearer token' });
    }

    if (isMongoConnected()) {
      const session = await Session.findOne({ token }).lean();
      if (!session) {
        return res.status(401).json({ error: 'Invalid or expired token' });
      }
      const user = await User.findById(session.userId).lean().catch(() => null);
      if (!user) {
        return res.status(404).json({ error: 'User not found' });
      }
      return res.json({ user: sanitizeUser(user) });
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
  } catch (err) {
    next(err);
  }
});

// GET /api/auth/users (sanitized list for admin dashboard)
router.get('/users', async (_req, res, next) => {
  try {
    if (isMongoConnected()) {
      const users = await User.find().sort({ createdAt: -1 }).lean();
      return res.json(users.map(sanitizeUser));
    }

    const db = readDb();
    const users = [...db.users]
      .sort((a, b) => String(b.createdAt).localeCompare(String(a.createdAt)))
      .map(sanitizeUser);
    res.json(users);
  } catch (err) {
    next(err);
  }
});

module.exports = router;
