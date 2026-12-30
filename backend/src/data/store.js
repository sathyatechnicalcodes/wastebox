const fs = require('fs');
const path = require('path');
const { dataFile } = require('../config');

const DEFAULT_DATA = {
  bins: [
    {
      id: 'bin-101',
      name: 'Main Gate Bin',
      location: 'North Entrance',
      wasteType: 'General',
      fillLevel: 82,
      capacityKg: 50,
      lastUpdated: '2026-12-30T09:30:00.000Z',
    },
    {
      id: 'bin-102',
      name: 'Cafeteria Organic',
      location: 'Food Court',
      wasteType: 'Organic',
      fillLevel: 45,
      capacityKg: 40,
      lastUpdated: '2026-12-30T09:45:00.000Z',
    },
    {
      id: 'bin-103',
      name: 'Block A Plastic',
      location: 'Academic Block A',
      wasteType: 'Plastic',
      fillLevel: 91,
      capacityKg: 35,
      lastUpdated: '2026-12-30T10:15:00.000Z',
    },
    {
      id: 'bin-104',
      name: 'Library Paper',
      location: 'Central Library',
      wasteType: 'Paper',
      fillLevel: 20,
      capacityKg: 30,
      lastUpdated: '2026-12-30T10:40:00.000Z',
    },
  ],
  pickups: [
    {
      id: 'pk-201',
      binId: 'bin-103',
      location: 'Academic Block A',
      wasteType: 'Plastic',
      status: 'pending',
      notes: 'Almost overflowing near the stairs.',
      requestedAt: '2026-12-30T10:20:00.000Z',
    },
    {
      id: 'pk-202',
      binId: 'bin-101',
      location: 'North Entrance',
      wasteType: 'General',
      status: 'scheduled',
      notes: 'Afternoon collection round.',
      requestedAt: '2026-12-30T09:50:00.000Z',
    },
  ],
};

function ensureStore() {
  const dir = path.dirname(dataFile);
  if (!fs.existsSync(dir)) {
    fs.mkdirSync(dir, { recursive: true });
  }
  if (!fs.existsSync(dataFile)) {
    fs.writeFileSync(dataFile, JSON.stringify(DEFAULT_DATA, null, 2), 'utf8');
  }
}

function readDb() {
  ensureStore();
  const raw = fs.readFileSync(dataFile, 'utf8');
  return JSON.parse(raw);
}

function writeDb(data) {
  ensureStore();
  fs.writeFileSync(dataFile, JSON.stringify(data, null, 2), 'utf8');
}

function getBinStatus(fillLevel) {
  if (fillLevel >= 80) return 'Full';
  if (fillLevel >= 40) return 'Half';
  return 'Empty';
}

module.exports = {
  readDb,
  writeDb,
  getBinStatus,
};
