const path = require('path');

module.exports = {
  port: Number(process.env.PORT) || 5000,
  corsOrigin: process.env.CORS_ORIGIN || '*',
  mongoUri: process.env.MONGODB_URI || '',
  dataFile: path.join(__dirname, '..', 'data', 'db.json'),
};
