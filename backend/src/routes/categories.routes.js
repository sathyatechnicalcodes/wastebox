const express = require('express');
const { readDb, writeDb } = require('../data/store');
const { isMongoConnected } = require('../db/mongoose');
const WasteItem = require('../models/waste_item.model');

const router = express.Router();

function formatItem(doc) {
  return {
    id: doc.itemId || doc.id || String(doc._id),
    name: doc.name,
    categoryId: doc.categoryId,
    category: doc.category,
    binName: doc.binName,
    disposalTag: doc.disposalTag,
    description: doc.description,
    disposalInstructions: doc.disposalInstructions || [],
    tip: doc.tip || '',
    keywords: doc.keywords || [],
  };
}

// GET /api/categories
router.get('/', async (_req, res, next) => {
  try {
    const db = readDb();
    const items = isMongoConnected() ? await WasteItem.find().lean() : db.items;

    const categories = db.categories.map((cat) => ({
      ...cat,
      itemCount: items.filter((item) => item.categoryId === cat.id).length,
    }));
    res.json(categories);
  } catch (err) {
    next(err);
  }
});

// GET /api/categories/:id
router.get('/:id', async (req, res, next) => {
  try {
    const db = readDb();
    const category = db.categories.find(
      (c) => c.id.toLowerCase() === String(req.params.id).toLowerCase()
    );
    if (!category) {
      return res.status(404).json({ error: 'Category not found' });
    }

    const items = isMongoConnected()
      ? (await WasteItem.find({ categoryId: category.id }).lean()).map(formatItem)
      : db.items.filter((item) => item.categoryId === category.id);

    res.json({ ...category, items });
  } catch (err) {
    next(err);
  }
});

// POST /api/categories
router.post('/', (req, res) => {
  const { name, binName, disposalTag = 'General', description = '', color = '#1E8449' } =
    req.body || {};
  if (!name || !binName) {
    return res.status(400).json({ error: 'name and binName are required' });
  }

  const slug = String(name)
    .trim()
    .toLowerCase()
    .replace(/[^a-z0-9]+/g, '-')
    .replace(/^-|-$/g, '');

  const db = readDb();
  if (db.categories.some((c) => c.id === slug)) {
    return res.status(409).json({ error: 'Category already exists' });
  }

  const category = {
    id: slug || `cat-${Date.now()}`,
    name: String(name).trim(),
    binName: String(binName).trim(),
    disposalTag: String(disposalTag).trim() || 'General',
    description: String(description).trim(),
    color: String(color).trim() || '#1E8449',
  };

  db.categories.push(category);
  writeDb(db);
  res.status(201).json({ ...category, itemCount: 0 });
});

// PATCH /api/categories/:id
router.patch('/:id', (req, res) => {
  const db = readDb();
  const index = db.categories.findIndex(
    (c) => c.id.toLowerCase() === String(req.params.id).toLowerCase()
  );
  if (index === -1) {
    return res.status(404).json({ error: 'Category not found' });
  }

  const { name, binName, disposalTag, description, color } = req.body || {};
  db.categories[index] = {
    ...db.categories[index],
    ...(name !== undefined ? { name: String(name).trim() } : {}),
    ...(binName !== undefined ? { binName: String(binName).trim() } : {}),
    ...(disposalTag !== undefined ? { disposalTag: String(disposalTag).trim() } : {}),
    ...(description !== undefined ? { description: String(description).trim() } : {}),
    ...(color !== undefined ? { color: String(color).trim() } : {}),
  };

  writeDb(db);
  res.json(db.categories[index]);
});

// DELETE /api/categories/:id
router.delete('/:id', (req, res) => {
  const db = readDb();
  const index = db.categories.findIndex(
    (c) => c.id.toLowerCase() === String(req.params.id).toLowerCase()
  );
  if (index === -1) {
    return res.status(404).json({ error: 'Category not found' });
  }

  const [removed] = db.categories.splice(index, 1);
  writeDb(db);
  res.json({ deleted: true, id: removed.id });
});

module.exports = router;
