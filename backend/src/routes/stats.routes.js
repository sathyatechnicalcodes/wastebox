const express = require('express');
const { readDb, getBinStatus } = require('../data/store');

const router = express.Router();

// GET /api/stats
router.get('/', (_req, res) => {
  const db = readDb();
  const totalBins = db.bins.length;
  const fullBins = db.bins.filter((b) => getBinStatus(b.fillLevel) === 'Full').length;
  const averageFillLevel =
    totalBins === 0
      ? 0
      : Math.round(db.bins.reduce((sum, b) => sum + b.fillLevel, 0) / totalBins);
  const pendingPickups = db.pickups.filter((p) => p.status !== 'completed').length;
  const estimatedRecyclableKg = Math.round(
    db.bins
      .filter((b) =>
        ['Plastic', 'Paper', 'E-Waste', 'Dry Waste'].includes(b.wasteType)
      )
      .reduce((sum, b) => sum + (b.capacityKg * b.fillLevel) / 100, 0)
  );

  res.json({
    totalBins,
    fullBins,
    averageFillLevel,
    pendingPickups,
    estimatedRecyclableKg,
  });
});

module.exports = router;
