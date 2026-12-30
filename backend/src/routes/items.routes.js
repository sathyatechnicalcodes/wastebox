const express = require('express');
const { readDb, writeDb } = require('../data/store');

const router = express.Router();

// GET /api/items?q=paper&category=dry
router.get('/', (req, res) => {
  const { q, category } = req.query;
  const db = readDb();
  let items = db.items;

  if (category && category !== 'all') {
    const normalizedCategory = String(category).trim().toLowerCase();
    items = items.filter(
      (item) =>
        item.categoryId.toLowerCase() === normalizedCategory ||
        item.category.toLowerCase() === normalizedCategory
    );
  }

  if (q && String(q).trim()) {
    const needle = String(q).trim().toLowerCase();
    items = items.filter(
      (item) =>
        item.name.toLowerCase().includes(needle) ||
        item.category.toLowerCase().includes(needle) ||
        item.binName.toLowerCase().includes(needle) ||
        item.description.toLowerCase().includes(needle) ||
        (Array.isArray(item.keywords) &&
          item.keywords.some((kw) => kw.toLowerCase().includes(needle)))
    );
  }

  res.json(items);
});

// GET /api/items/:id
router.get('/:id', (req, res) => {
  const db = readDb();
  const item = db.items.find((i) => i.id === req.params.id);
  if (!item) {
    return res.status(404).json({ error: 'Waste item not found' });
  }
  res.json(item);
});

// POST /api/items
router.post('/', (req, res) => {
  const {
    name,
    categoryId = 'dry',
    description = '',
    disposalInstructions = [],
    tip = '',
    keywords = [],
  } = req.body || {};

  if (!name) {
    return res.status(400).json({ error: 'name is required' });
  }

  const db = readDb();
  const category = db.categories.find((c) => c.id === categoryId);
  if (!category) {
    return res.status(400).json({ error: 'Invalid categoryId. Use wet, dry, or hazardous.' });
  }

  const item = {
    id: `item-${Date.now()}`,
    name: String(name).trim(),
    categoryId: category.id,
    category: category.name,
    binName: category.binName,
    disposalTag: category.disposalTag,
    description: String(description).trim(),
    disposalInstructions: Array.isArray(disposalInstructions)
      ? disposalInstructions.map((step) => String(step).trim()).filter(Boolean)
      : [],
    tip: String(tip).trim(),
    keywords: Array.isArray(keywords)
      ? keywords.map((kw) => String(kw).trim().toLowerCase()).filter(Boolean)
      : [],
  };

  db.items.push(item);
  writeDb(db);
  res.status(201).json(item);
});

module.exports = router;
