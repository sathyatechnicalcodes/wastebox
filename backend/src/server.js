require('dotenv').config();
const express = require('express');
const cors = require('cors');
const { port, corsOrigin } = require('./config');
const { connectMongo, isMongoConnected } = require('./db/mongoose');
const { seedMongoCollections } = require('./db/seed');
const authRouter = require('./routes/auth.routes');
const binsRouter = require('./routes/bins.routes');
const categoriesRouter = require('./routes/categories.routes');
const itemsRouter = require('./routes/items.routes');
const pickupsRouter = require('./routes/pickups.routes');
const quizzesRouter = require('./routes/quizzes.routes');
const statsRouter = require('./routes/stats.routes');

const app = express();

app.use(cors({ origin: corsOrigin === '*' ? true : corsOrigin }));
app.use(express.json());

app.get('/api/health', (_req, res) => {
  res.json({
    status: 'ok',
    service: 'wastebox-backend',
    database: isMongoConnected() ? 'mongodb' : 'json',
    timestamp: new Date().toISOString(),
  });
});

app.use('/api/auth', authRouter);
app.use('/api/categories', categoriesRouter);
app.use('/api/items', itemsRouter);
app.use('/api/quizzes', quizzesRouter);
app.use('/api/bins', binsRouter);
app.use('/api/pickups', pickupsRouter);
app.use('/api/stats', statsRouter);

app.use((req, res) => {
  res.status(404).json({ error: `Route not found: ${req.method} ${req.originalUrl}` });
});

app.use((err, _req, res, _next) => {
  console.error(err);
  res.status(500).json({ error: 'Internal server error' });
});

async function startServer() {
  const mongoOk = await connectMongo();
  if (mongoOk) {
    await seedMongoCollections();
  }
  app.listen(port, () => {
    console.log(
      `WasteBox API running at http://localhost:${port} (db: ${mongoOk ? 'mongodb' : 'json'})`
    );
  });
}

startServer().catch((err) => {
  console.error('Failed to start WasteBox API:', err);
  process.exit(1);
});
