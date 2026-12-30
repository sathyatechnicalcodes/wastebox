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

// GET /api/items?q=paper&category=dry
router.get('/', async (req, res, next) => {
  try {
    const { q, category } = req.query;
    const db = readDb();
    let items = isMongoConnected()
      ? (await WasteItem.find().sort({ name: 1 }).lean()).map(formatItem)
      : db.items;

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
  } catch (err) {
    next(err);
  }
});

// GET /api/items/:id
router.get('/:id', async (req, res, next) => {
  try {
    if (isMongoConnected()) {
      const doc = await WasteItem.findOne({ itemId: req.params.id }).lean();
      if (!doc) {
        return res.status(404).json({ error: 'Waste item not found' });
      }
      return res.json(formatItem(doc));
    }

    const db = readDb();
    const item = db.items.find((i) => i.id === req.params.id);
    if (!item) {
      return res.status(404).json({ error: 'Waste item not found' });
    }
    res.json(item);
  } catch (err) {
    next(err);
  }
});

// POST /api/items
router.post('/', async (req, res, next) => {
  try {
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

    const itemPayload = {
      itemId: `item-${Date.now()}`,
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

    if (isMongoConnected()) {
      const created = await WasteItem.create(itemPayload);
      return res.status(201).json(formatItem(created));
    }

    const { itemId, ...rest } = itemPayload;
    const item = { id: itemId, ...rest };
    db.items.push(item);
    writeDb(db);
    res.status(201).json(item);
  } catch (err) {
    next(err);
  }
});

module.exports = router;
