const mongoose = require('mongoose');

const quizQuestionSchema = new mongoose.Schema(
  {
    questionId: {
      type: String,
      required: true,
      unique: true,
      trim: true,
    },
    itemName: {
      type: String,
      required: true,
      trim: true,
    },
    question: {
      type: String,
      required: true,
      trim: true,
    },
    options: {
      type: [String],
      required: true,
      validate: {
        validator: (arr) => Array.isArray(arr) && arr.length >= 2,
        message: 'At least two quiz options are required.',
      },
    },
    correctCategory: {
      type: String,
      required: true,
      enum: ['Wet Waste', 'Dry Waste', 'Hazardous Waste'],
    },
    binName: {
      type: String,
      required: true,
      trim: true,
    },
    tip: {
      type: String,
      default: '',
      trim: true,
    },
  },
  {
    collection: 'quiz_questions',
    timestamps: true,
  }
);

module.exports = mongoose.model('QuizQuestion', quizQuestionSchema);
