const mongoose = require('mongoose');

const wasteItemSchema = new mongoose.Schema(
  {
    itemId: {
      type: String,
      required: true,
      unique: true,
      trim: true,
    },
    name: {
      type: String,
      required: true,
      trim: true,
    },
    categoryId: {
      type: String,
      required: true,
      enum: ['wet', 'dry', 'hazardous'],
    },
    category: {
      type: String,
      required: true,
      enum: ['Wet Waste', 'Dry Waste', 'Hazardous Waste'],
    },
    binName: {
      type: String,
      required: true,
      trim: true,
    },
    disposalTag: {
      type: String,
      required: true,
      trim: true,
    },
    description: {
      type: String,
      default: '',
      trim: true,
    },
    disposalInstructions: {
      type: [String],
      default: [],
    },
    tip: {
      type: String,
      default: '',
      trim: true,
    },
    keywords: {
      type: [String],
      default: [],
    },
  },
  {
    collection: 'waste_items',
    timestamps: true,
  }
);

module.exports = mongoose.model('WasteItem', wasteItemSchema);
