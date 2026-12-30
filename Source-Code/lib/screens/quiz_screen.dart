import 'package:material_ui/material_ui.dart';

import '../theme/app_theme.dart';

class QuizScreen extends StatefulWidget {
  const QuizScreen({super.key});

  @override
  State<QuizScreen> createState() => _QuizScreenState();
}

class _QuizScreenState extends State<QuizScreen> {
  static const _questions = [
    (
      question: 'Which bin should a used AA battery go into?',
      options: ['Organic Bin', 'E-Waste Bin', 'Paper Bin'],
      correctIndex: 1,
      tip: 'Batteries contain chemicals and must go in E-Waste.',
    ),
    (
      question: 'What should you do before recycling a plastic bottle?',
      options: ['Rinse & empty it', 'Fill with water', 'Mix with food'],
      correctIndex: 0,
      tip: 'Clean bottles prevent contaminating the recycling batch.',
    ),
    (
      question: 'Where do fruit peels and vegetable scraps belong?',
      options: ['Organic Bin', 'E-Waste Bin', 'General Dry Bin'],
      correctIndex: 0,
      tip: 'Organic waste can be composted into rich soil.',
    ),
    (
      question: 'Which of these is best placed in the Paper Bin?',
      options: ['Greasy pizza box', 'Dry newspaper', 'Broken charger'],
      correctIndex: 1,
      tip: 'Only clean, dry paper and cardboard can be recycled.',
    ),
    (
      question: 'Why should we separate wet and dry waste at home?',
      options: [
        'Makes recycling easier',
        'Takes more plastic bags',
        'No real benefit',
      ],
      correctIndex: 0,
      tip: 'Segregation keeps recyclables clean and cuts landfill waste.',
    ),
  ];

  int _currentIndex = 0;
  int _score = 0;
  int? _selectedOption;
  bool _finished = false;

  void _selectOption(int index) {
    if (_selectedOption != null) return;
    final isCorrect = index == _questions[_currentIndex].correctIndex;
    setState(() {
      _selectedOption = index;
      if (isCorrect) _score++;
    });
  }

  void _nextQuestion() {
    if (_currentIndex + 1 >= _questions.length) {
      setState(() => _finished = true);
    } else {
      setState(() {
        _currentIndex++;
        _selectedOption = null;
      });
    }
  }

  void _restart() {
    setState(() {
      _currentIndex = 0;
      _score = 0;
      _selectedOption = null;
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
    final answered = _selectedOption != null;

    return Column(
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
        const SizedBox(height: 24),
        Card(
          color: AppTheme.softMint,
          child: Padding(
            padding: const EdgeInsets.all(20),
            child: Text(
              item.question,
              style: Theme.of(context).textTheme.titleLarge?.copyWith(
                    fontWeight: FontWeight.w800,
                    color: AppTheme.darkText,
                  ),
            ),
          ),
        ),
        const SizedBox(height: 18),
        ...List.generate(item.options.length, (index) {
          final isSelected = _selectedOption == index;
          final isCorrect = index == item.correctIndex;
          Color bg = Colors.white;
          Color border = AppTheme.borderGreen;
          if (answered && isCorrect) {
            bg = AppTheme.softMint;
            border = AppTheme.primaryGreen;
          } else if (answered && isSelected && !isCorrect) {
            bg = const Color(0xFFFDECEC);
            border = Theme.of(context).colorScheme.error;
          }

          return Padding(
            padding: const EdgeInsets.only(bottom: 10),
            child: InkWell(
              borderRadius: BorderRadius.circular(14),
              onTap: () => _selectOption(index),
              child: Container(
                padding: const EdgeInsets.symmetric(
                  horizontal: 16,
                  vertical: 16,
                ),
                decoration: BoxDecoration(
                  color: bg,
                  borderRadius: BorderRadius.circular(14),
                  border: Border.all(color: border, width: 1.4),
                ),
                child: Row(
                  children: [
                    Expanded(
                      child: Text(
                        item.options[index],
                        style: const TextStyle(
                          fontWeight: FontWeight.w700,
                          color: AppTheme.darkText,
                        ),
                      ),
                    ),
                    if (answered && isCorrect)
                      const Icon(
                        Icons.check_circle,
                        color: AppTheme.primaryGreen,
                      )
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
              color: AppTheme.softMint,
              borderRadius: BorderRadius.circular(12),
              border: Border.all(color: AppTheme.borderGreen),
            ),
            child: Text(
              item.tip,
              style: const TextStyle(
                color: AppTheme.darkText,
                fontSize: 13,
              ),
            ),
          ),
          const Spacer(),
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
    );
  }

  Widget _buildResult(BuildContext context) {
    return Center(
      child: Card(
        color: AppTheme.softMint,
        child: Padding(
          padding: const EdgeInsets.all(28),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              const Icon(
                Icons.recycling,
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
              const Text(
                'Thanks for practicing smart waste sorting with WasteBox!',
                textAlign: TextAlign.center,
                style: TextStyle(color: AppTheme.mutedText),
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
