const mongoose = require('mongoose');

const sessionSchema = new mongoose.Schema(
  {
    token: {
      type: String,
      required: true,
      unique: true,
      index: true,
    },
    userId: {
      type: String,
      required: true,
      index: true,
    },
    createdAt: {
      type: Date,
      default: Date.now,
    },
  },
  {
    collection: 'sessions',
    timestamps: false,
  }
);

module.exports = mongoose.model('Session', sessionSchema);
