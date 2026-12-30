import 'package:material_ui/material_ui.dart';

import '../data/badges.dart';
import '../data/daily_tips.dart';
import '../models/quiz_result.dart';
import '../theme/app_theme.dart';
import '../widgets/activity_progress_tile.dart';
import '../widgets/eco_badge_card.dart';
import '../widgets/responsive_container.dart';
import '../widgets/waste_icon_badge.dart';

class ProfileScreen extends StatelessWidget {
  const ProfileScreen({
    super.key,
    required this.totalBins,
    required this.totalPickups,
    required this.quizResults,
    required this.completedTipsCount,
    required this.exploredCategoriesCount,
    required this.guideViewed,
    required this.onOpenQuiz,
    required this.onOpenGuide,
    required this.onOpenTips,
    required this.onOpenReport,
    required this.onLogout,
    this.userName,
    this.userEmail,
  });

  final int totalBins;
  final int totalPickups;
  final List<QuizResult> quizResults;
  final int completedTipsCount;
  final int exploredCategoriesCount;
  final bool guideViewed;
  final VoidCallback onOpenQuiz;
  final VoidCallback onOpenGuide;
  final VoidCallback onOpenTips;
  final VoidCallback onOpenReport;
  final VoidCallback onLogout;
  final String? userName;
  final String? userEmail;

  String _formatDate(DateTime date) {
    final day = date.day.toString().padLeft(2, '0');
    final month = date.month.toString().padLeft(2, '0');
    final hour = date.hour.toString().padLeft(2, '0');
    final minute = date.minute.toString().padLeft(2, '0');
    return '$day/$month/${date.year} • $hour:$minute';
  }

  Future<void> _confirmLogout(BuildContext context) async {
    final confirmed = await showDialog<bool>(
      context: context,
      builder: (dialogContext) => AlertDialog(
        title: const Text(
          'Log out?',
          style: TextStyle(
            color: AppTheme.darkText,
            fontWeight: FontWeight.w800,
          ),
        ),
        content: const Text(
          'You can sign back in anytime to continue tracking your WasteBox progress.',
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.of(dialogContext).pop(false),
            child: const Text('Cancel'),
          ),
          FilledButton(
            onPressed: () => Navigator.of(dialogContext).pop(true),
            style: FilledButton.styleFrom(
              backgroundColor: Theme.of(context).colorScheme.error,
            ),
            child: const Text('Log Out'),
          ),
        ],
      ),
    );
    if (confirmed == true) {
      onLogout();
    }
  }

  @override
  Widget build(BuildContext context) {
    final displayName = (userName != null && userName!.trim().isNotEmpty)
        ? userName!.trim()
        : 'WasteBox User';
    final displayEmail = (userEmail != null && userEmail!.trim().isNotEmpty)
        ? userEmail!.trim()
        : 'eco@wastebox.app';

    final completedCount = quizResults.length;
    final bestScore = quizResults.isEmpty
        ? null
        : quizResults.reduce((a, b) => a.percentage >= b.percentage ? a : b);
    final avgPercent = quizResults.isEmpty
        ? 0
        : (quizResults.fold<int>(0, (sum, r) => sum + r.percentage) /
                quizResults.length)
            .round();

    const quizGoal = 3;
    const categoryGoal = 3;
    final totalTips = kDailyTips.length;
    final quizGoalProgress = (completedCount / quizGoal).clamp(0.0, 1.0);
    final tipsProgress =
        totalTips == 0 ? 0.0 : (completedTipsCount / totalTips).clamp(0.0, 1.0);
    final categoriesProgress =
        (exploredCategoriesCount / categoryGoal).clamp(0.0, 1.0);
    final overallProgress =
        (quizGoalProgress + tipsProgress + categoriesProgress) / 3;
    final overallPercent = (overallProgress * 100).round();

    final badges = evaluateEcoBadges(
      quizResults: quizResults,
      exploredCategoriesCount: exploredCategoriesCount,
      completedTipsCount: completedTipsCount,
      guideViewed: guideViewed,
    );
    final earnedBadgesCount = badges.where((b) => b.unlocked).length;

    return Scaffold(
      appBar: AppBar(title: const Text('Profile')),
      body: ResponsiveContainer(
        maxWidth: 820,
        child: ListView(
          padding: const EdgeInsets.all(20),
          children: [
          // User Name & Email Card
          Card(
            color: AppTheme.primaryGreen,
            child: Padding(
              padding: const EdgeInsets.all(20),
              child: Row(
                children: [
                  Container(
                    width: 58,
                    height: 58,
                    decoration: BoxDecoration(
                      color: Colors.white,
                      borderRadius: BorderRadius.circular(18),
                    ),
                    child: const Icon(
                      Icons.person_rounded,
                      color: AppTheme.primaryGreen,
                      size: 32,
                    ),
                  ),
                  const SizedBox(width: 14),
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          displayName,
                          style:
                              Theme.of(context).textTheme.titleLarge?.copyWith(
                                    fontWeight: FontWeight.w800,
                                    color: Colors.white,
                                  ),
                        ),
                        const SizedBox(height: 3),
                        Row(
                          children: [
                            const Icon(
                              Icons.email_outlined,
                              color: Colors.white70,
                              size: 14,
                            ),
                            const SizedBox(width: 5),
                            Expanded(
                              child: Text(
                                displayEmail,
                                overflow: TextOverflow.ellipsis,
                                style: const TextStyle(
                                  color: Colors.white70,
                                  fontSize: 13,
                                ),
                              ),
                            ),
                          ],
                        ),
                      ],
                    ),
                  ),
                ],
              ),
            ),
          ),
          const SizedBox(height: 16),

          // Quiz Progress Stats
          Text(
            'Quiz Progress',
            style: Theme.of(context).textTheme.titleMedium?.copyWith(
                  fontWeight: FontWeight.w800,
                  color: AppTheme.darkText,
                ),
          ),
          const SizedBox(height: 10),
          Row(
            children: [
              Expanded(
                child: Card(
                  color: AppTheme.softMint,
                  child: Padding(
                    padding: const EdgeInsets.symmetric(
                      vertical: 16,
                      horizontal: 10,
                    ),
                    child: Column(
                      children: [
                        const Icon(
                          Icons.fact_check_outlined,
                          color: AppTheme.primaryGreen,
                        ),
                        const SizedBox(height: 6),
                        Text(
                          '$completedCount',
                          style: Theme.of(context)
                              .textTheme
                              .headlineSmall
                              ?.copyWith(
                                fontWeight: FontWeight.w800,
                                color: AppTheme.darkText,
                              ),
                        ),
                        const Text(
                          'Completed Quizzes',
                          textAlign: TextAlign.center,
                          style: TextStyle(
                            color: AppTheme.mutedText,
                            fontSize: 11,
                            fontWeight: FontWeight.w600,
                          ),
                        ),
                      ],
                    ),
                  ),
                ),
              ),
              const SizedBox(width: 10),
              Expanded(
                child: Card(
                  color: AppTheme.softMint,
                  child: Padding(
                    padding: const EdgeInsets.symmetric(
                      vertical: 16,
                      horizontal: 10,
                    ),
                    child: Column(
                      children: [
                        const Icon(
                          Icons.emoji_events_outlined,
                          color: AppTheme.primaryGreen,
                        ),
                        const SizedBox(height: 6),
                        Text(
                          bestScore == null
                              ? '-'
                              : '${bestScore.score}/${bestScore.total}',
                          style: Theme.of(context)
                              .textTheme
                              .headlineSmall
                              ?.copyWith(
                                fontWeight: FontWeight.w800,
                                color: AppTheme.primaryGreen,
                              ),
                        ),
                        const Text(
                          'Best Score',
                          textAlign: TextAlign.center,
                          style: TextStyle(
                            color: AppTheme.mutedText,
                            fontSize: 11,
                            fontWeight: FontWeight.w600,
                          ),
                        ),
                      ],
                    ),
                  ),
                ),
              ),
              const SizedBox(width: 10),
              Expanded(
                child: Card(
                  color: AppTheme.softMint,
                  child: Padding(
                    padding: const EdgeInsets.symmetric(
                      vertical: 16,
                      horizontal: 10,
                    ),
                    child: Column(
                      children: [
                        const Icon(
                          Icons.percent_rounded,
                          color: AppTheme.primaryGreen,
                        ),
                        const SizedBox(height: 6),
                        Text(
                          completedCount == 0 ? '-' : '$avgPercent%',
                          style: Theme.of(context)
                              .textTheme
                              .headlineSmall
                              ?.copyWith(
                                fontWeight: FontWeight.w800,
                                color: AppTheme.darkText,
                              ),
                        ),
                        const Text(
                          'Average Score',
                          textAlign: TextAlign.center,
                          style: TextStyle(
                            color: AppTheme.mutedText,
                            fontSize: 11,
                            fontWeight: FontWeight.w600,
                          ),
                        ),
                      ],
                    ),
                  ),
                ),
              ),
            ],
          ),
          const SizedBox(height: 18),

          // Progress & Activities Indicators
          Text(
            'Progress & Activities',
            style: Theme.of(context).textTheme.titleMedium?.copyWith(
                  fontWeight: FontWeight.w800,
                  color: AppTheme.darkText,
                ),
          ),
          const SizedBox(height: 10),
          Card(
            child: Padding(
              padding: const EdgeInsets.all(16),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Row(
                    children: [
                      SizedBox(
                        width: 58,
                        height: 58,
                        child: Stack(
                          alignment: Alignment.center,
                          children: [
                            CircularProgressIndicator(
                              value: overallProgress,
                              strokeWidth: 6,
                              color: AppTheme.primaryGreen,
                              backgroundColor: AppTheme.softMint,
                            ),
                            Text(
                              '$overallPercent%',
                              style: const TextStyle(
                                fontSize: 13,
                                fontWeight: FontWeight.w800,
                                color: AppTheme.darkText,
                              ),
                            ),
                          ],
                        ),
                      ),
                      const SizedBox(width: 14),
                      const Expanded(
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Text(
                              'Overall Eco Progress',
                              style: TextStyle(
                                fontSize: 15,
                                fontWeight: FontWeight.w800,
                                color: AppTheme.darkText,
                              ),
                            ),
                            SizedBox(height: 3),
                            Text(
                              'Complete quizzes, check off daily tips, and explore categories.',
                              style: TextStyle(
                                fontSize: 12,
                                color: AppTheme.mutedText,
                              ),
                            ),
                          ],
                        ),
                      ),
                    ],
                  ),
                  const SizedBox(height: 16),
                  const Divider(height: 1, color: AppTheme.borderGreen),
                  const SizedBox(height: 14),
                  ActivityProgressTile(
                    title: 'Quiz Accuracy',
                    subtitle: completedCount == 0 ? 'No quiz yet' : '$avgPercent% avg',
                    value: avgPercent / 100,
                    icon: Icons.trending_up_rounded,
                  ),
                  const SizedBox(height: 14),
                  ActivityProgressTile(
                    title: 'Quizzes Completed',
                    subtitle: '$completedCount / $quizGoal',
                    value: quizGoalProgress,
                    icon: Icons.quiz_outlined,
                  ),
                  const SizedBox(height: 14),
                  ActivityProgressTile(
                    title: 'Daily Eco Tips Done',
                    subtitle: '$completedTipsCount / $totalTips',
                    value: tipsProgress,
                    icon: Icons.lightbulb_outline_rounded,
                  ),
                  const SizedBox(height: 14),
                  ActivityProgressTile(
                    title: 'Categories Explored',
                    subtitle: '$exploredCategoriesCount / $categoryGoal',
                    value: categoriesProgress,
                    icon: Icons.category_outlined,
                    accentColor: const Color(0xFF1D6FA5),
                  ),
                ],
              ),
            ),
          ),
          const SizedBox(height: 18),

          // Eco Badges Section
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              Text(
                'Eco Badges',
                style: Theme.of(context).textTheme.titleMedium?.copyWith(
                      fontWeight: FontWeight.w800,
                      color: AppTheme.darkText,
                    ),
              ),
              Container(
                padding: const EdgeInsets.symmetric(
                  horizontal: 10,
                  vertical: 4,
                ),
                decoration: BoxDecoration(
                  color: AppTheme.softMint,
                  borderRadius: BorderRadius.circular(999),
                  border: Border.all(color: AppTheme.borderGreen),
                ),
                child: Text(
                  '$earnedBadgesCount / ${badges.length} earned',
                  style: const TextStyle(
                    fontSize: 12,
                    fontWeight: FontWeight.w700,
                    color: AppTheme.primaryGreen,
                  ),
                ),
              ),
            ],
          ),
          const SizedBox(height: 10),
          ...badges.map(
            (badge) => Padding(
              padding: const EdgeInsets.only(bottom: 10),
              child: EcoBadgeCard(badge: badge),
            ),
          ),
          const SizedBox(height: 10),

          // Quiz Scores History
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              Text(
                'Quiz Scores',
                style: Theme.of(context).textTheme.titleMedium?.copyWith(
                      fontWeight: FontWeight.w800,
                      color: AppTheme.darkText,
                    ),
              ),
              TextButton(
                onPressed: onOpenQuiz,
                child: const Text('Take quiz'),
              ),
            ],
          ),
          const SizedBox(height: 6),
          if (quizResults.isEmpty)
            Card(
              child: Padding(
                padding: const EdgeInsets.all(18),
                child: Row(
                  children: [
                    const WasteIconBadge(
                      wasteType: 'Wet Waste',
                      iconOverride: Icons.quiz_outlined,
                    ),
                    const SizedBox(width: 12),
                    const Expanded(
                      child: Text(
                        'No quizzes completed yet. Finish a quiz to record your score here!',
                        style: TextStyle(
                          color: AppTheme.mutedText,
                          fontSize: 13,
                        ),
                      ),
                    ),
                  ],
                ),
              ),
            )
          else
            ...List.generate(quizResults.length, (index) {
              final result = quizResults[index];
              return Card(
                margin: const EdgeInsets.only(bottom: 10),
                child: ListTile(
                  leading: const WasteIconBadge(
                    wasteType: 'Wet Waste',
                    iconOverride: Icons.emoji_events_outlined,
                  ),
                  title: Text(
                    'Quiz #${quizResults.length - index} • ${result.score} / ${result.total}',
                    style: const TextStyle(
                      fontWeight: FontWeight.w800,
                      color: AppTheme.darkText,
                    ),
                  ),
                  subtitle: Text(
                    '${result.score} correct • ${result.wrong} wrong • ${_formatDate(result.completedAt)}',
                    style: const TextStyle(
                      color: AppTheme.mutedText,
                      fontSize: 12,
                    ),
                  ),
                  trailing: Container(
                    padding: const EdgeInsets.symmetric(
                      horizontal: 10,
                      vertical: 4,
                    ),
                    decoration: BoxDecoration(
                      color: AppTheme.softMint,
                      borderRadius: BorderRadius.circular(999),
                      border: Border.all(color: AppTheme.borderGreen),
                    ),
                    child: Text(
                      '${result.percentage}%',
                      style: const TextStyle(
                        color: AppTheme.primaryGreen,
                        fontWeight: FontWeight.w800,
                        fontSize: 12,
                      ),
                    ),
                  ),
                ),
              );
            }),
          const SizedBox(height: 16),

          // Bin Activity Counts
          Row(
            children: [
              Expanded(
                child: Card(
                  child: Padding(
                    padding: const EdgeInsets.all(14),
                    child: Row(
                      children: [
                        const Icon(
                          Icons.delete_outline,
                          color: AppTheme.primaryGreen,
                        ),
                        const SizedBox(width: 10),
                        Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Text(
                              '$totalBins',
                              style: const TextStyle(
                                fontSize: 18,
                                fontWeight: FontWeight.w800,
                              ),
                            ),
                            const Text(
                              'Bins Tracked',
                              style: TextStyle(
                                color: AppTheme.mutedText,
                                fontSize: 12,
                              ),
                            ),
                          ],
                        ),
                      ],
                    ),
                  ),
                ),
              ),
              const SizedBox(width: 12),
              Expanded(
                child: Card(
                  child: Padding(
                    padding: const EdgeInsets.all(14),
                    child: Row(
                      children: [
                        const Icon(
                          Icons.local_shipping_outlined,
                          color: AppTheme.primaryGreen,
                        ),
                        const SizedBox(width: 10),
                        Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Text(
                              '$totalPickups',
                              style: const TextStyle(
                                fontSize: 18,
                                fontWeight: FontWeight.w800,
                              ),
                            ),
                            const Text(
                              'Pickups',
                              style: TextStyle(
                                color: AppTheme.mutedText,
                                fontSize: 12,
                              ),
                            ),
                          ],
                        ),
                      ],
                    ),
                  ),
                ),
              ),
            ],
          ),
          const SizedBox(height: 18),

          // Quick Menu
          Card(
            child: Column(
              children: [
                ListTile(
                  leading: const Icon(
                    Icons.add_circle_outline,
                    color: AppTheme.primaryGreen,
                  ),
                  title: const Text('Report Waste / Add Bin'),
                  trailing: const Icon(Icons.chevron_right_rounded),
                  onTap: onOpenReport,
                ),
                const Divider(height: 1, color: AppTheme.borderGreen),
                ListTile(
                  leading: const Icon(
                    Icons.lightbulb_outline_rounded,
                    color: AppTheme.primaryGreen,
                  ),
                  title: const Text('Daily Eco Tips'),
                  trailing: const Icon(Icons.chevron_right_rounded),
                  onTap: onOpenTips,
                ),
                const Divider(height: 1, color: AppTheme.borderGreen),
                ListTile(
                  leading: const Icon(
                    Icons.menu_book_outlined,
                    color: AppTheme.primaryGreen,
                  ),
                  title: const Text('Waste Segregation Guide'),
                  trailing: const Icon(Icons.chevron_right_rounded),
                  onTap: onOpenGuide,
                ),
                const Divider(height: 1, color: AppTheme.borderGreen),
                ListTile(
                  leading: Icon(
                    Icons.logout_rounded,
                    color: Theme.of(context).colorScheme.error,
                  ),
                  title: Text(
                    'Log Out',
                    style: TextStyle(
                      color: Theme.of(context).colorScheme.error,
                      fontWeight: FontWeight.w700,
                    ),
                  ),
                  onTap: () => _confirmLogout(context),
                ),
              ],
            ),
          ),
          ],
        ),
      ),
    );
  }
}
