const express = require('express');
const { readDb } = require('../data/store');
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

module.exports = router;
