require('dotenv').config();
const mongoose = require('mongoose');
const { readDb } = require('../data/store');
const { connectMongo } = require('./mongoose');
const WasteItem = require('../models/waste_item.model');
const QuizQuestion = require('../models/quiz_question.model');
const User = require('../models/user.model');
const QuizResult = require('../models/quiz_result.model');

async function seedMongoCollections() {
  const db = readDb();

  // Ensure the collections exist in MongoDB even before documents are inserted
  await Promise.all([
    User.createCollection().catch(() => {}),
    WasteItem.createCollection().catch(() => {}),
    QuizQuestion.createCollection().catch(() => {}),
    QuizResult.createCollection().catch(() => {}),
  ]);

  const itemCount = await WasteItem.countDocuments();
  if (itemCount === 0 && db.items.length > 0) {
    await WasteItem.insertMany(
      db.items.map(({ id, ...rest }) => ({
        itemId: id,
        ...rest,
      }))
    );
    console.log(`Seeded ${db.items.length} documents into waste_items.`);
  }

  const questionCount = await QuizQuestion.countDocuments();
  if (questionCount === 0 && db.quizzes.length > 0) {
    await QuizQuestion.insertMany(
      db.quizzes.map(({ id, ...rest }) => ({
        questionId: id,
        ...rest,
      }))
    );
    console.log(`Seeded ${db.quizzes.length} documents into quiz_questions.`);
  }
}

if (require.main === module) {
  (async () => {
    const ok = await connectMongo();
    if (!ok) {
      console.error('Set MONGODB_URI in backend/.env before running npm run seed.');
      process.exit(1);
    }
    await seedMongoCollections();
    await mongoose.disconnect();
    console.log('MongoDB seed complete.');
  })().catch((err) => {
    console.error(err);
    process.exit(1);
  });
}

module.exports = { seedMongoCollections };
