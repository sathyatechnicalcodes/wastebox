import 'package:material_ui/material_ui.dart';

import '../data/waste_items.dart';
import '../theme/app_theme.dart';
import '../widgets/waste_icon_badge.dart';

class QuizScreen extends StatefulWidget {
  const QuizScreen({super.key});

  @override
  State<QuizScreen> createState() => _QuizScreenState();
}

class _QuizScreenState extends State<QuizScreen> {
  static const _options = [
    (label: 'Wet Waste', bin: 'Green Bin'),
    (label: 'Dry Waste', bin: 'Blue Bin'),
    (label: 'Hazardous Waste', bin: 'Red Bin'),
  ];

  static const _quizItemNames = [
    'Vegetable Peels',
    'Plastic Bottles',
    'Batteries',
    'Leftover Food',
    'Glass',
    'Expired Medicines',
  ];

  late final List<WasteItemInfo> _questions = _quizItemNames
      .map(
        (name) => kWasteItemsCatalog.firstWhere((item) => item.name == name),
      )
      .toList();

  int _currentIndex = 0;
  int _score = 0;
  String? _selectedCategory;
  bool _finished = false;

  void _selectCategory(String category) {
    if (_selectedCategory != null) return;
    final isCorrect = category == _questions[_currentIndex].mainCategory;
    setState(() {
      _selectedCategory = category;
      if (isCorrect) _score++;
    });
  }

  void _nextQuestion() {
    if (_currentIndex + 1 >= _questions.length) {
      setState(() => _finished = true);
    } else {
      setState(() {
        _currentIndex++;
        _selectedCategory = null;
      });
    }
  }

  void _restart() {
    setState(() {
      _currentIndex = 0;
      _score = 0;
      _selectedCategory = null;
      _finished = false;
    });
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text('Eco Quiz')),
      body: SafeArea(
        child: Padding(
          padding: const EdgeInsets.all(20),
          child: _finished ? _buildResult(context) : _buildQuestion(context),
        ),
      ),
    );
  }

  Widget _buildQuestion(BuildContext context) {
    final item = _questions[_currentIndex];
    final answered = _selectedCategory != null;
    final answeredCorrectly = _selectedCategory == item.mainCategory;

    return SingleChildScrollView(
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              Text(
                'Question ${_currentIndex + 1} of ${_questions.length}',
                style: const TextStyle(
                  color: AppTheme.mutedText,
                  fontWeight: FontWeight.w700,
                ),
              ),
              Text(
                'Score: $_score',
                style: const TextStyle(
                  color: AppTheme.primaryGreen,
                  fontWeight: FontWeight.w800,
                ),
              ),
            ],
          ),
          const SizedBox(height: 10),
          ClipRRect(
            borderRadius: BorderRadius.circular(999),
            child: LinearProgressIndicator(
              value: (_currentIndex + 1) / _questions.length,
              minHeight: 8,
              color: AppTheme.primaryGreen,
              backgroundColor: AppTheme.softMint,
            ),
          ),
          const SizedBox(height: 22),
          Card(
            color: AppTheme.softMint,
            child: Padding(
              padding: const EdgeInsets.all(22),
              child: Column(
                children: [
                  WasteIconBadge(
                    wasteType: item.mainCategory,
                    size: 72,
                    color: AppTheme.primaryGreen,
                    iconOverride: wasteItemIcon(item.iconKey),
                  ),
                  const SizedBox(height: 14),
                  Text(
                    item.name,
                    textAlign: TextAlign.center,
                    style: Theme.of(context).textTheme.headlineSmall?.copyWith(
                          fontWeight: FontWeight.w800,
                          color: AppTheme.darkText,
                        ),
                  ),
                  const SizedBox(height: 6),
                  const Text(
                    'Which waste category does this item belong to?',
                    textAlign: TextAlign.center,
                    style: TextStyle(
                      color: AppTheme.mutedText,
                      fontSize: 14,
                    ),
                  ),
                ],
              ),
            ),
          ),
          const SizedBox(height: 18),
          ..._options.map((option) {
            final isSelected = _selectedCategory == option.label;
            final isCorrect = option.label == item.mainCategory;
            final optionColor = wasteCategoryColor(option.label);

            Color bg = Colors.white;
            Color border = AppTheme.borderGreen;
            if (answered && isCorrect) {
              bg = optionColor.withValues(alpha: 0.1);
              border = optionColor;
            } else if (answered && isSelected && !isCorrect) {
              bg = const Color(0xFFFDECEC);
              border = Theme.of(context).colorScheme.error;
            }

            return Padding(
              padding: const EdgeInsets.only(bottom: 10),
              child: InkWell(
                borderRadius: BorderRadius.circular(14),
                onTap: () => _selectCategory(option.label),
                child: Container(
                  padding: const EdgeInsets.symmetric(
                    horizontal: 16,
                    vertical: 14,
                  ),
                  decoration: BoxDecoration(
                    color: bg,
                    borderRadius: BorderRadius.circular(14),
                    border: Border.all(color: border, width: 1.5),
                  ),
                  child: Row(
                    children: [
                      WasteIconBadge(
                        wasteType: option.label,
                        size: 38,
                        color: optionColor,
                      ),
                      const SizedBox(width: 12),
                      Expanded(
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Text(
                              option.label,
                              style: const TextStyle(
                                fontWeight: FontWeight.w800,
                                color: AppTheme.darkText,
                                fontSize: 15,
                              ),
                            ),
                            Text(
                              option.bin,
                              style: TextStyle(
                                color: optionColor,
                                fontSize: 12,
                                fontWeight: FontWeight.w600,
                              ),
                            ),
                          ],
                        ),
                      ),
                      if (answered && isCorrect)
                        Icon(Icons.check_circle, color: optionColor)
                      else if (answered && isSelected && !isCorrect)
                        Icon(
                          Icons.cancel,
                          color: Theme.of(context).colorScheme.error,
                        ),
                    ],
                  ),
                ),
              ),
            );
          }),
          if (answered) ...[
            const SizedBox(height: 8),
            Container(
              padding: const EdgeInsets.all(14),
              decoration: BoxDecoration(
                color: answeredCorrectly
                    ? AppTheme.softMint
                    : const Color(0xFFFDECEC),
                borderRadius: BorderRadius.circular(12),
                border: Border.all(
                  color: answeredCorrectly
                      ? AppTheme.borderGreen
                      : const Color(0xFFF4C6C6),
                ),
              ),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    answeredCorrectly
                        ? 'Correct! ${item.name} → ${item.mainCategory}'
                        : 'Not quite — ${item.name} belongs in ${item.mainCategory} (${item.binName}).',
                    style: TextStyle(
                      fontWeight: FontWeight.w800,
                      color: answeredCorrectly
                          ? AppTheme.primaryGreen
                          : Theme.of(context).colorScheme.error,
                    ),
                  ),
                  const SizedBox(height: 4),
                  Text(
                    item.tip,
                    style: const TextStyle(
                      color: AppTheme.darkText,
                      fontSize: 13,
                    ),
                  ),
                ],
              ),
            ),
            const SizedBox(height: 18),
            FilledButton.icon(
              onPressed: _nextQuestion,
              icon: Icon(
                _currentIndex + 1 >= _questions.length
                    ? Icons.emoji_events_outlined
                    : Icons.arrow_forward_rounded,
              ),
              label: Text(
                _currentIndex + 1 >= _questions.length
                    ? 'See Score'
                    : 'Next Question',
              ),
            ),
          ],
        ],
      ),
    );
  }

  Widget _buildResult(BuildContext context) {
    final perfect = _score == _questions.length;
    final good = _score >= (_questions.length * 0.7).ceil();

    return Center(
      child: Card(
        color: AppTheme.softMint,
        child: Padding(
          padding: const EdgeInsets.all(28),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              const Icon(
                Icons.emoji_events_rounded,
                color: AppTheme.primaryGreen,
                size: 56,
              ),
              const SizedBox(height: 14),
              Text(
                'You scored $_score / ${_questions.length}',
                style: Theme.of(context).textTheme.headlineSmall?.copyWith(
                      fontWeight: FontWeight.w800,
                      color: AppTheme.darkText,
                    ),
              ),
              const SizedBox(height: 8),
              Text(
                perfect
                    ? 'Amazing! You sorted every waste item correctly.'
                    : good
                        ? 'Great job! Keep practicing smart segregation.'
                        : 'Good try! Check the Categories tab and play again.',
                textAlign: TextAlign.center,
                style: const TextStyle(color: AppTheme.mutedText),
              ),
              const SizedBox(height: 22),
              FilledButton.icon(
                onPressed: _restart,
                icon: const Icon(Icons.replay_rounded),
                label: const Text('Play Again'),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
