const mongoose = require('mongoose');
const { mongoUri } = require('../config');

let connected = false;

async function connectMongo() {
  if (!mongoUri) {
    console.log('MONGODB_URI not set — running with local JSON store (backend/data/db.json).');
    return false;
  }

  try {
    await mongoose.connect(mongoUri, {
      serverSelectionTimeoutMS: 5000,
    });
    connected = true;
    console.log(`Connected to MongoDB: ${mongoose.connection.name}`);
    return true;
  } catch (err) {
    connected = false;
    console.warn(`MongoDB connection failed (${err.message}). Falling back to local JSON store.`);
    return false;
  }
}

function isMongoConnected() {
  return connected && mongoose.connection.readyState === 1;
}

module.exports = {
  connectMongo,
  isMongoConnected,
};
