const path = require('path');

module.exports = {
  port: Number(process.env.PORT) || 5000,
  corsOrigin: process.env.CORS_ORIGIN || '*',
  dataFile: path.join(__dirname, '..', 'data', 'db.json'),
};
