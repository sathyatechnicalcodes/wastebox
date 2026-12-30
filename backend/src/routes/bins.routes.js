const express = require('express');
const { readDb, writeDb, getBinStatus } = require('../data/store');

const router = express.Router();

const ALLOWED_TYPES = [
  'General',
  'Organic',
  'Plastic',
  'Paper',
  'E-Waste',
  'Wet Waste',
  'Dry Waste',
  'Hazardous Waste',
];

function serializeBin(bin) {
  return { ...bin, status: getBinStatus(bin.fillLevel) };
}

// GET /api/bins?status=Full&wasteType=Plastic
router.get('/', (req, res) => {
  const { status, wasteType } = req.query;
  const db = readDb();
  let bins = db.bins.map(serializeBin);

  if (status && status !== 'All') {
    bins = bins.filter((b) => b.status.toLowerCase() === String(status).toLowerCase());
  }
  if (wasteType && wasteType !== 'All') {
    bins = bins.filter((b) => b.wasteType.toLowerCase() === String(wasteType).toLowerCase());
  }

  res.json(bins);
});

// GET /api/bins/:id
router.get('/:id', (req, res) => {
  const db = readDb();
  const bin = db.bins.find((b) => b.id === req.params.id);
  if (!bin) {
    return res.status(404).json({ error: 'Bin not found' });
  }
  res.json(serializeBin(bin));
});

// POST /api/bins
router.post('/', (req, res) => {
  const { name, location, wasteType = 'General', fillLevel = 0, capacityKg = 40 } = req.body || {};
  if (!name || !location) {
    return res.status(400).json({ error: 'name and location are required' });
  }

  const parsedFill = Math.max(0, Math.min(100, Number(fillLevel) || 0));
  const parsedCapacity = Math.max(1, Number(capacityKg) || 40);
  const normalizedType = ALLOWED_TYPES.includes(wasteType) ? wasteType : 'General';

  const db = readDb();
  const newBin = {
    id: `bin-${Date.now()}`,
    name: String(name).trim(),
    location: String(location).trim(),
    wasteType: normalizedType,
    fillLevel: parsedFill,
    capacityKg: parsedCapacity,
    lastUpdated: new Date().toISOString(),
  };

  db.bins.unshift(newBin);
  writeDb(db);
  res.status(201).json(serializeBin(newBin));
});

// PATCH /api/bins/:id
router.patch('/:id', (req, res) => {
  const db = readDb();
  const index = db.bins.findIndex((b) => b.id === req.params.id);
  if (index === -1) {
    return res.status(404).json({ error: 'Bin not found' });
  }

  const current = db.bins[index];
  const { name, location, wasteType, fillLevel, capacityKg } = req.body || {};

  const updated = {
    ...current,
    ...(name !== undefined ? { name: String(name).trim() } : {}),
    ...(location !== undefined ? { location: String(location).trim() } : {}),
    ...(wasteType !== undefined && ALLOWED_TYPES.includes(wasteType) ? { wasteType } : {}),
    ...(fillLevel !== undefined ? { fillLevel: Math.max(0, Math.min(100, Number(fillLevel) || 0)) } : {}),
    ...(capacityKg !== undefined ? { capacityKg: Math.max(1, Number(capacityKg) || current.capacityKg) } : {}),
    lastUpdated: new Date().toISOString(),
  };

  db.bins[index] = updated;
  writeDb(db);
  res.json(serializeBin(updated));
});

// DELETE /api/bins/:id
router.delete('/:id', (req, res) => {
  const db = readDb();
  const index = db.bins.findIndex((b) => b.id === req.params.id);
  if (index === -1) {
    return res.status(404).json({ error: 'Bin not found' });
  }

  const [removed] = db.bins.splice(index, 1);
  writeDb(db);
  res.json({ deleted: true, id: removed.id });
});

module.exports = router;
