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

// GET /api/quizzes?includeAnswers=true
router.get('/', async (req, res, next) => {
  try {
    const includeAnswers = String(req.query.includeAnswers || '') === 'true';
    if (isMongoConnected()) {
      const docs = await QuizQuestion.find().sort({ questionId: 1 }).lean();
      return res.json(docs.map((q) => formatQuestion(q, includeAnswers)));
    }

    const db = readDb();
    res.json(db.quizzes.map((q) => formatQuestion(q, includeAnswers)));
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

// POST /api/quizzes
router.post('/', async (req, res, next) => {
  try {
    const {
      itemName,
      question,
      options = ['Wet Waste', 'Dry Waste', 'Hazardous Waste'],
      correctCategory,
      binName = '',
      tip = '',
    } = req.body || {};

    if (!itemName || !question || !correctCategory) {
      return res
        .status(400)
        .json({ error: 'itemName, question, and correctCategory are required' });
    }

    const derivedBin =
      binName ||
      (correctCategory === 'Wet Waste'
        ? 'Green Bin'
        : correctCategory === 'Dry Waste'
          ? 'Blue Bin'
          : 'Red Bin');

    const payload = {
      questionId: `q-${Date.now()}`,
      itemName: String(itemName).trim(),
      question: String(question).trim(),
      options:
        Array.isArray(options) && options.length >= 2
          ? options.map((o) => String(o).trim()).filter(Boolean)
          : ['Wet Waste', 'Dry Waste', 'Hazardous Waste'],
      correctCategory: String(correctCategory).trim(),
      binName: derivedBin,
      tip: String(tip).trim(),
    };

    if (isMongoConnected()) {
      const created = await QuizQuestion.create(payload);
      return res.status(201).json(formatQuestion(created, true));
    }

    const db = readDb();
    const { questionId, ...rest } = payload;
    const doc = { id: questionId, ...rest };
    db.quizzes.push(doc);
    writeDb(db);
    res.status(201).json(doc);
  } catch (err) {
    next(err);
  }
});

// PATCH /api/quizzes/:id
router.patch('/:id', async (req, res, next) => {
  try {
    const { itemName, question, options, correctCategory, binName, tip } = req.body || {};
    const patch = {
      ...(itemName !== undefined ? { itemName: String(itemName).trim() } : {}),
      ...(question !== undefined ? { question: String(question).trim() } : {}),
      ...(Array.isArray(options) && options.length >= 2
        ? { options: options.map((o) => String(o).trim()).filter(Boolean) }
        : {}),
      ...(correctCategory !== undefined
        ? { correctCategory: String(correctCategory).trim() }
        : {}),
      ...(binName !== undefined ? { binName: String(binName).trim() } : {}),
      ...(tip !== undefined ? { tip: String(tip).trim() } : {}),
    };

    if (isMongoConnected()) {
      const updated = await QuizQuestion.findOneAndUpdate(
        { questionId: req.params.id },
        { $set: patch },
        { new: true }
      ).lean();
      if (!updated) {
        return res.status(404).json({ error: 'Quiz question not found' });
      }
      return res.json(formatQuestion(updated, true));
    }

    const db = readDb();
    const index = db.quizzes.findIndex((q) => q.id === req.params.id);
    if (index === -1) {
      return res.status(404).json({ error: 'Quiz question not found' });
    }
    db.quizzes[index] = { ...db.quizzes[index], ...patch };
    writeDb(db);
    res.json(db.quizzes[index]);
  } catch (err) {
    next(err);
  }
});

// DELETE /api/quizzes/:id
router.delete('/:id', async (req, res, next) => {
  try {
    if (isMongoConnected()) {
      const deleted = await QuizQuestion.findOneAndDelete({
        questionId: req.params.id,
      }).lean();
      if (!deleted) {
        return res.status(404).json({ error: 'Quiz question not found' });
      }
      return res.json({ deleted: true, id: req.params.id });
    }

    const db = readDb();
    const index = db.quizzes.findIndex((q) => q.id === req.params.id);
    if (index === -1) {
      return res.status(404).json({ error: 'Quiz question not found' });
    }
    const [removed] = db.quizzes.splice(index, 1);
    writeDb(db);
    res.json({ deleted: true, id: removed.id });
  } catch (err) {
    next(err);
  }
});

module.exports = router;
