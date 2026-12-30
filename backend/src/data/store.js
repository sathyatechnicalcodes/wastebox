const fs = require('fs');
const path = require('path');
const { dataFile } = require('../config');

const DEFAULT_DATA = {
  users: [],
  sessions: [],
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
  categories: [
    {
      id: 'wet',
      name: 'Wet Waste',
      binName: 'Green Bin',
      disposalTag: 'Compostable',
      description: 'Biodegradable organic waste from kitchens and gardens.',
      color: '#1E8449',
    },
    {
      id: 'dry',
      name: 'Dry Waste',
      binName: 'Blue Bin',
      disposalTag: 'Recyclable',
      description: 'Clean, moisture-free waste suitable for recycling or recovery.',
      color: '#1D6FA5',
    },
    {
      id: 'hazardous',
      name: 'Hazardous Waste',
      binName: 'Red Bin',
      disposalTag: 'Hazardous',
      description: 'Toxic, chemical, or electrical waste needing special disposal.',
      color: '#C43737',
    },
  ],
  items: [
    {
      id: 'item-veg-peels',
      name: 'Vegetable Peels',
      categoryId: 'wet',
      category: 'Wet Waste',
      binName: 'Green Bin',
      disposalTag: 'Compostable',
      description: 'Skins, stalks, and trimmings from potatoes, carrots, onions, and greens.',
      disposalInstructions: [
        'Remove rubber bands, ties, or plastic stickers.',
        'Drain excess water before placing in the bin.',
        'Drop into the Green Bin or home compost pit.',
      ],
      tip: 'Great for composting — breaks down naturally into rich soil.',
      keywords: ['vegetable', 'peels', 'food', 'kitchen', 'wet'],
    },
    {
      id: 'item-fruit-waste',
      name: 'Fruit Waste',
      categoryId: 'wet',
      category: 'Wet Waste',
      binName: 'Green Bin',
      disposalTag: 'Compostable',
      description: 'Banana peels, apple cores, mango skins, and spoiled fruit pieces.',
      disposalInstructions: [
        'Peel off store stickers from fruit skins.',
        'Keep fruit waste free of plastic wraps or trays.',
        'Place in the Green Bin for composting.',
      ],
      tip: 'Remove any plastic fruit stickers before composting.',
      keywords: ['fruit', 'peel', 'banana', 'apple', 'food', 'wet'],
    },
    {
      id: 'item-leftover-food',
      name: 'Leftover Food',
      categoryId: 'wet',
      category: 'Wet Waste',
      binName: 'Green Bin',
      disposalTag: 'Compostable',
      description: 'Cooked rice, bread, curry, pasta, and unfinished meals.',
      disposalInstructions: [
        'Empty food out of containers, foil, or plastic bags.',
        'Drain excess liquid or oil if possible.',
        'Place directly into the Green Bin with a closed lid.',
      ],
      tip: 'Keep leftover food separate from dry paper and plastic.',
      keywords: ['leftover', 'food', 'rice', 'meal', 'wet'],
    },
    {
      id: 'item-paper',
      name: 'Paper',
      categoryId: 'dry',
      category: 'Dry Waste',
      binName: 'Blue Bin',
      disposalTag: 'Recyclable',
      description: 'Clean writing sheets, notebooks, envelopes, and office paper.',
      disposalInstructions: [
        'Remove metal clips, staples, or plastic covers.',
        'Ensure paper is clean and completely dry.',
        'Stack flat and place in the Blue Bin.',
      ],
      tip: 'Keep paper dry so fibers can be recycled.',
      keywords: ['paper', 'notebook', 'office', 'sheets', 'dry'],
    },
    {
      id: 'item-cardboard',
      name: 'Cardboard',
      categoryId: 'dry',
      category: 'Dry Waste',
      binName: 'Blue Bin',
      disposalTag: 'Recyclable',
      description: 'Delivery cartons, shoe boxes, and clean packaging cardboard.',
      disposalInstructions: [
        'Empty the box and peel off thick plastic tape.',
        'Flatten cartons to save bin space.',
        'Place clean cardboard inside the Blue Bin.',
      ],
      tip: 'Avoid recycling grease-soaked pizza boxes.',
      keywords: ['cardboard', 'carton', 'box', 'paper', 'dry'],
    },
    {
      id: 'item-plastic-bottles',
      name: 'Plastic Bottles',
      categoryId: 'dry',
      category: 'Dry Waste',
      binName: 'Blue Bin',
      disposalTag: 'Recyclable',
      description: 'Empty water, juice, and soft-drink PET bottles.',
      disposalInstructions: [
        'Pour out any remaining liquid completely.',
        'Rinse and crush the bottle flat.',
        'Place in the Blue Bin for plastic recycling.',
      ],
      tip: 'Rinsing keeps recycling batches clean.',
      keywords: ['plastic', 'bottle', 'bottles', 'pet', 'dry'],
    },
    {
      id: 'item-glass',
      name: 'Glass',
      categoryId: 'dry',
      category: 'Dry Waste',
      binName: 'Blue Bin',
      disposalTag: 'Recyclable',
      description: 'Clean glass bottles, food jars, and beverage containers.',
      disposalInstructions: [
        'Empty and rinse glass jars or bottles.',
        'Remove metal lids separately if possible.',
        'Place unbroken glass in the Blue Bin; wrap broken glass safely.',
      ],
      tip: 'Always wrap sharp broken glass before disposal.',
      keywords: ['glass', 'jar', 'bottle', 'container', 'dry'],
    },
    {
      id: 'item-batteries',
      name: 'Batteries',
      categoryId: 'hazardous',
      category: 'Hazardous Waste',
      binName: 'Red Bin',
      disposalTag: 'Hazardous',
      description: 'Used AA/AAA, button cell, rechargeable, and phone batteries.',
      disposalInstructions: [
        'Do not crush, puncture, or open battery casings.',
        'Tape metal terminals to prevent sparks.',
        'Drop into the Red Bin or authorized e-waste point.',
      ],
      tip: 'Never throw batteries into regular household trash.',
      keywords: ['batteries', 'battery', 'aa', 'aaa', 'lithium', 'hazardous'],
    },
    {
      id: 'item-medicines',
      name: 'Expired Medicines',
      categoryId: 'hazardous',
      category: 'Hazardous Waste',
      binName: 'Red Bin',
      disposalTag: 'Hazardous',
      description: 'Outdated tablets, syrups, ointments, and unused prescriptions.',
      disposalInstructions: [
        'Keep medicines in sealed original packs.',
        'Never flush down sinks or toilets.',
        'Place in the Red Bin or pharmacy take-back box.',
      ],
      tip: 'Prevents chemical contamination of water supplies.',
      keywords: ['medicine', 'medicines', 'tablet', 'medical', 'hazardous'],
    },
    {
      id: 'item-paint-chemicals',
      name: 'Paint & Chemicals',
      categoryId: 'hazardous',
      category: 'Hazardous Waste',
      binName: 'Red Bin',
      disposalTag: 'Hazardous',
      description: 'Leftover paint tins, thinners, pesticides, and harsh cleaners.',
      disposalInstructions: [
        'Keep lids tightly sealed to prevent leaks.',
        'Never pour chemicals down drains.',
        'Store away from heat and use Red Bin collection.',
      ],
      tip: 'Keep away from children and wet/dry bins.',
      keywords: ['paint', 'chemical', 'chemicals', 'cleaner', 'hazardous'],
    },
  ],
  quizzes: [
    {
      id: 'q-1',
      itemName: 'Vegetable Peels',
      question: 'Which waste category do Vegetable Peels belong to?',
      options: ['Wet Waste', 'Dry Waste', 'Hazardous Waste'],
      correctCategory: 'Wet Waste',
      binName: 'Green Bin',
      tip: 'Vegetable peels break down naturally into compost.',
    },
    {
      id: 'q-2',
      itemName: 'Plastic Bottles',
      question: 'Which waste category do Plastic Bottles belong to?',
      options: ['Wet Waste', 'Dry Waste', 'Hazardous Waste'],
      correctCategory: 'Dry Waste',
      binName: 'Blue Bin',
      tip: 'Rinse and crush bottles before recycling in the Blue Bin.',
    },
    {
      id: 'q-3',
      itemName: 'Batteries',
      question: 'Which waste category do used Batteries belong to?',
      options: ['Wet Waste', 'Dry Waste', 'Hazardous Waste'],
      correctCategory: 'Hazardous Waste',
      binName: 'Red Bin',
      tip: 'Batteries contain toxic metals and must go in the Red Bin.',
    },
    {
      id: 'q-4',
      itemName: 'Leftover Food',
      question: 'Which waste category does Leftover Food belong to?',
      options: ['Wet Waste', 'Dry Waste', 'Hazardous Waste'],
      correctCategory: 'Wet Waste',
      binName: 'Green Bin',
      tip: 'Keep cooked food separate from dry recyclables.',
    },
    {
      id: 'q-5',
      itemName: 'Glass',
      question: 'Which waste category does clean Glass belong to?',
      options: ['Wet Waste', 'Dry Waste', 'Hazardous Waste'],
      correctCategory: 'Dry Waste',
      binName: 'Blue Bin',
      tip: 'Rinse jars before recycling; wrap broken glass safely.',
    },
    {
      id: 'q-6',
      itemName: 'Expired Medicines',
      question: 'Which waste category do Expired Medicines belong to?',
      options: ['Wet Waste', 'Dry Waste', 'Hazardous Waste'],
      correctCategory: 'Hazardous Waste',
      binName: 'Red Bin',
      tip: 'Never flush medicines; keep sealed for hazardous disposal.',
    },
  ],
  quizResults: [],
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

function normalizeDb(parsed) {
  return {
    users: Array.isArray(parsed.users) ? parsed.users : [],
    sessions: Array.isArray(parsed.sessions) ? parsed.sessions : [],
    bins: Array.isArray(parsed.bins) ? parsed.bins : DEFAULT_DATA.bins,
    pickups: Array.isArray(parsed.pickups) ? parsed.pickups : DEFAULT_DATA.pickups,
    categories: Array.isArray(parsed.categories) ? parsed.categories : DEFAULT_DATA.categories,
    items: Array.isArray(parsed.items) ? parsed.items : DEFAULT_DATA.items,
    quizzes: Array.isArray(parsed.quizzes) ? parsed.quizzes : DEFAULT_DATA.quizzes,
    quizResults: Array.isArray(parsed.quizResults) ? parsed.quizResults : [],
  };
}

function readDb() {
  ensureStore();
  const raw = fs.readFileSync(dataFile, 'utf8');
  return normalizeDb(JSON.parse(raw));
}

function writeDb(data) {
  ensureStore();
  fs.writeFileSync(dataFile, JSON.stringify(normalizeDb(data), null, 2), 'utf8');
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
