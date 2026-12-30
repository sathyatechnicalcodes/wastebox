const express = require('express');
const { readDb, writeDb } = require('../data/store');
const { isMongoConnected } = require('../db/mongoose');
const QuizQuestion = require('../models/quiz_question.model');
const QuizResult = require('../models/quiz_result.model');

const router = express.Router();

function formatQuestion(doc, includeAnswer = false) {
  const base = {
    id: doc.questionId || doc.id || String(doc._id),
    itemName: doc.itemName,
    question: doc.question,
    options: doc.options,
  };
  if (includeAnswer) {
    return {
      ...base,
      correctCategory: doc.correctCategory,
      binName: doc.binName,
      tip: doc.tip || '',
    };
  }
  return base;
}

// GET /api/quizzes
router.get('/', async (_req, res, next) => {
  try {
    if (isMongoConnected()) {
      const docs = await QuizQuestion.find().sort({ questionId: 1 }).lean();
      return res.json(docs.map((q) => formatQuestion(q)));
    }

    const db = readDb();
    res.json(db.quizzes.map((q) => formatQuestion(q)));
  } catch (err) {
    next(err);
  }
});

// POST /api/quizzes/submit
router.post('/submit', async (req, res, next) => {
  try {
    const { answers = [], userId = null } = req.body || {};
    if (!Array.isArray(answers) || answers.length === 0) {
      return res.status(400).json({ error: 'answers array is required' });
    }

    const rawQuestions = isMongoConnected()
      ? (await QuizQuestion.find().sort({ questionId: 1 }).lean()).map((q) =>
          formatQuestion(q, true)
        )
      : readDb().quizzes.map((q) => formatQuestion(q, true));

    let score = 0;
    const review = rawQuestions.map((q) => {
      const match = answers.find((a) => a && a.questionId === q.id);
      const selectedCategory = match ? String(match.selectedCategory || '') : null;
      const isCorrect = selectedCategory === q.correctCategory;
      if (isCorrect) score++;

      return {
        questionId: q.id,
        itemName: q.itemName,
        selectedCategory,
        correctCategory: q.correctCategory,
        binName: q.binName,
        isCorrect,
        tip: q.tip,
      };
    });

    const total = rawQuestions.length;
    const wrong = total - score;
    const percentage = total === 0 ? 0 : Math.round((score / total) * 100);

    if (isMongoConnected()) {
      const saved = await QuizResult.create({
        userId: userId ? String(userId) : null,
        score,
        wrong,
        total,
        percentage,
      });
      return res.status(201).json({
        id: String(saved._id),
        userId: saved.userId,
        score: saved.score,
        wrong: saved.wrong,
        total: saved.total,
        percentage: saved.percentage,
        completedAt: saved.completedAt,
        review,
      });
    }

    const db = readDb();
    const result = {
      id: `qr-${Date.now()}`,
      userId: userId ? String(userId) : null,
      score,
      wrong,
      total,
      percentage,
      completedAt: new Date().toISOString(),
    };

    db.quizResults.unshift(result);
    writeDb(db);

    res.status(201).json({ ...result, review });
  } catch (err) {
    next(err);
  }
});

// GET /api/quizzes/results?userId=...
router.get('/results', async (req, res, next) => {
  try {
    const { userId } = req.query;
    let results;

    if (isMongoConnected()) {
      const filter = userId ? { userId: String(userId) } : {};
      const docs = await QuizResult.find(filter)
        .sort({ completedAt: -1 })
        .lean();
      results = docs.map((d) => ({
        id: String(d._id),
        userId: d.userId,
        score: d.score,
        wrong: d.wrong,
        total: d.total,
        percentage: d.percentage,
        completedAt: d.completedAt,
      }));
    } else {
      const db = readDb();
      results = userId
        ? db.quizResults.filter((r) => r.userId === String(userId))
        : db.quizResults;
    }

    const completedQuizzes = results.length;
    const bestScore =
      completedQuizzes === 0
        ? null
        : results.reduce(
            (best, r) => (r.percentage >= best.percentage ? r : best),
            results[0]
          );
    const averagePercentage =
      completedQuizzes === 0
        ? 0
        : Math.round(
            results.reduce((sum, r) => sum + r.percentage, 0) / completedQuizzes
          );

    res.json({
      summary: {
        completedQuizzes,
        bestScore: bestScore ? `${bestScore.score}/${bestScore.total}` : null,
        averagePercentage,
      },
      results,
    });
  } catch (err) {
    next(err);
  }
});

module.exports = router;
