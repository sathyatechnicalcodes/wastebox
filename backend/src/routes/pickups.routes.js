const express = require('express');
const { readDb, writeDb } = require('../data/store');

const router = express.Router();

const ALLOWED_STATUSES = ['pending', 'scheduled', 'completed'];

// GET /api/pickups
router.get('/', (_req, res) => {
  const db = readDb();
  res.json(db.pickups);
});

// POST /api/pickups
router.post('/', (req, res) => {
  const { binId = '', location, wasteType = 'General', notes = '' } = req.body || {};
  if (!location) {
    return res.status(400).json({ error: 'location is required' });
  }

  const db = readDb();
  const pickup = {
    id: `pk-${Date.now()}`,
    binId: String(binId),
    location: String(location).trim(),
    wasteType: String(wasteType).trim() || 'General',
    status: 'pending',
    notes: String(notes).trim(),
    requestedAt: new Date().toISOString(),
  };

  db.pickups.unshift(pickup);
  writeDb(db);
  res.status(201).json(pickup);
});

// PATCH /api/pickups/:id
router.patch('/:id', (req, res) => {
  const db = readDb();
  const index = db.pickups.findIndex((p) => p.id === req.params.id);
  if (index === -1) {
    return res.status(404).json({ error: 'Pickup request not found' });
  }

  const { status, notes } = req.body || {};
  const updated = {
    ...db.pickups[index],
    ...(status && ALLOWED_STATUSES.includes(status) ? { status } : {}),
    ...(notes !== undefined ? { notes: String(notes).trim() } : {}),
  };

  db.pickups[index] = updated;
  writeDb(db);
  res.json(updated);
});

// DELETE /api/pickups/:id
router.delete('/:id', (req, res) => {
  const db = readDb();
  const index = db.pickups.findIndex((p) => p.id === req.params.id);
  if (index === -1) {
    return res.status(404).json({ error: 'Pickup request not found' });
  }

  const [removed] = db.pickups.splice(index, 1);
  writeDb(db);
  res.json({ deleted: true, id: removed.id });
});

module.exports = router;
