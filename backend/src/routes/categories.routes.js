const express = require('express');
const { readDb } = require('../data/store');

const router = express.Router();

// GET /api/categories
router.get('/', (_req, res) => {
  const db = readDb();
  const categories = db.categories.map((cat) => ({
    ...cat,
    itemCount: db.items.filter((item) => item.categoryId === cat.id).length,
  }));
  res.json(categories);
});

// GET /api/categories/:id
router.get('/:id', (req, res) => {
  const db = readDb();
  const category = db.categories.find(
    (c) => c.id.toLowerCase() === String(req.params.id).toLowerCase()
  );
  if (!category) {
    return res.status(404).json({ error: 'Category not found' });
  }

  const items = db.items.filter((item) => item.categoryId === category.id);
  res.json({ ...category, items });
});

module.exports = router;
