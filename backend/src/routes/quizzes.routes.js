const express = require('express');
const { readDb, writeDb } = require('../data/store');

const router = express.Router();

// GET /api/quizzes
router.get('/', (_req, res) => {
  const db = readDb();
  const questions = db.quizzes.map(({ id, itemName, question, options }) => ({
    id,
    itemName,
    question,
    options,
  }));
  res.json(questions);
});

// POST /api/quizzes/submit
router.post('/submit', (req, res) => {
  const { answers = [], userId = null } = req.body || {};
  if (!Array.isArray(answers) || answers.length === 0) {
    return res.status(400).json({ error: 'answers array is required' });
  }

  const db = readDb();
  let score = 0;
  const review = db.quizzes.map((q) => {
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

  const total = db.quizzes.length;
  const wrong = total - score;
  const percentage = total === 0 ? 0 : Math.round((score / total) * 100);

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
});

// GET /api/quizzes/results?userId=...
router.get('/results', (req, res) => {
  const { userId } = req.query;
  const db = readDb();
  let results = db.quizResults;

  if (userId) {
    results = results.filter((r) => r.userId === String(userId));
  }

  const completedQuizzes = results.length;
  const bestScore =
    completedQuizzes === 0
      ? null
      : results.reduce((best, r) => (r.percentage >= best.percentage ? r : best), results[0]);
  const averagePercentage =
    completedQuizzes === 0
      ? 0
      : Math.round(results.reduce((sum, r) => sum + r.percentage, 0) / completedQuizzes);

  res.json({
    summary: {
      completedQuizzes,
      bestScore: bestScore ? `${bestScore.score}/${bestScore.total}` : null,
      averagePercentage,
    },
    results,
  });
});

module.exports = router;
