import 'package:material_ui/material_ui.dart';

import '../models/quiz_result.dart';

class EcoBadge {
  const EcoBadge({
    required this.id,
    required this.title,
    required this.subtitle,
    required this.icon,
    required this.unlocked,
  });

  final String id;
  final String title;
  final String subtitle;
  final IconData icon;
  final bool unlocked;
}

List<EcoBadge> evaluateEcoBadges({
  required List<QuizResult> quizResults,
  required int exploredCategoriesCount,
  required int completedTipsCount,
  required bool guideViewed,
}) {
  final completedQuizzes = quizResults.length;
  final bestPercent = quizResults.isEmpty
      ? 0
      : quizResults
          .map((r) => r.percentage)
          .reduce((a, b) => a >= b ? a : b);

  return [
    EcoBadge(
      id: 'first-quiz',
      title: 'First Quiz',
      subtitle: 'Complete 1 waste quiz',
      icon: Icons.quiz_outlined,
      unlocked: completedQuizzes >= 1,
    ),
    EcoBadge(
      id: 'quiz-master',
      title: 'Quiz Master',
      subtitle: 'Score 80% or higher',
      icon: Icons.emoji_events_outlined,
      unlocked: bestPercent >= 80,
    ),
    EcoBadge(
      id: 'segregation-learner',
      title: 'Segregation Learner',
      subtitle: 'Read the segregation guide',
      icon: Icons.menu_book_outlined,
      unlocked: guideViewed,
    ),
    EcoBadge(
      id: 'category-explorer',
      title: 'Category Explorer',
      subtitle: 'Explore Wet, Dry & Hazardous',
      icon: Icons.recycling,
      unlocked: exploredCategoriesCount >= 3,
    ),
    EcoBadge(
      id: 'eco-habit',
      title: 'Eco Habit Starter',
      subtitle: 'Complete 3 daily eco tips',
      icon: Icons.eco_outlined,
      unlocked: completedTipsCount >= 3,
    ),
  ];
}
