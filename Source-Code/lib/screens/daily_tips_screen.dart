import 'package:material_ui/material_ui.dart';

import '../data/daily_tips.dart';
import '../theme/app_theme.dart';
import '../widgets/responsive_container.dart';
import '../widgets/waste_icon_badge.dart';

class DailyTipsScreen extends StatefulWidget {
  const DailyTipsScreen({
    super.key,
    this.completedTipIds,
    this.onToggleTip,
    this.onResetTips,
  });

  final Set<String>? completedTipIds;
  final ValueChanged<String>? onToggleTip;
  final VoidCallback? onResetTips;

  @override
  State<DailyTipsScreen> createState() => _DailyTipsScreenState();
}

class _DailyTipsScreenState extends State<DailyTipsScreen> {
  static const _filters = [
    'All',
    'Wet Waste',
    'Dry Waste',
    'Hazardous Waste',
    'Recycling',
  ];

  String _selectedFilter = 'All';
  late final Set<String> _localCompletedIds = {
    ...?widget.completedTipIds,
  };

  Set<String> get _activeCompletedIds => _localCompletedIds;

  @override
  void didUpdateWidget(covariant DailyTipsScreen oldWidget) {
    super.didUpdateWidget(oldWidget);
    if (widget.completedTipIds != oldWidget.completedTipIds &&
        widget.completedTipIds != null) {
      _localCompletedIds
        ..clear()
        ..addAll(widget.completedTipIds!);
    }
  }

  void _resetAll() {
    setState(_localCompletedIds.clear);
    widget.onResetTips?.call();
    ScaffoldMessenger.of(context).showSnackBar(
      const SnackBar(content: Text('Completed tips cleared.')),
    );
  }

  void _toggleCompleted(String id) {
    setState(() {
      if (_localCompletedIds.contains(id)) {
        _localCompletedIds.remove(id);
      } else {
        _localCompletedIds.add(id);
      }
    });
    widget.onToggleTip?.call(id);
  }

  Color _chipAccent(String category) {
    if (category == 'Recycling' || category == 'All') {
      return AppTheme.primaryGreen;
    }
    return wasteCategoryColor(category);
  }

  @override
  Widget build(BuildContext context) {
    final tipOfTheDay = kDailyTips.first;
    final doneCount = _activeCompletedIds.length;
    final progress = kDailyTips.isEmpty ? 0.0 : doneCount / kDailyTips.length;
    final visibleTips = _selectedFilter == 'All'
        ? kDailyTips
        : kDailyTips.where((tip) => tip.category == _selectedFilter).toList();

    return Scaffold(
      appBar: AppBar(
        title: const Text('Daily Eco Tips'),
        actions: [
          if (doneCount > 0)
            TextButton.icon(
              onPressed: _resetAll,
              icon: const Icon(Icons.replay_rounded, size: 18),
              label: const Text('Reset'),
            ),
        ],
      ),
      body: ResponsiveContainer(
        maxWidth: 820,
        child: ListView(
          padding: const EdgeInsets.fromLTRB(16, 8, 16, 24),
          children: [
          // Tip of the Day Banner
          Container(
            padding: const EdgeInsets.all(20),
            decoration: BoxDecoration(
              color: AppTheme.primaryGreen,
              borderRadius: BorderRadius.circular(22),
            ),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Row(
                  children: [
                    Container(
                      padding: const EdgeInsets.all(8),
                      decoration: BoxDecoration(
                        color: Colors.white.withValues(alpha: 0.18),
                        borderRadius: BorderRadius.circular(10),
                      ),
                      child: const Icon(
                        Icons.lightbulb_outline_rounded,
                        color: Colors.white,
                        size: 20,
                      ),
                    ),
                    const SizedBox(width: 10),
                    const Expanded(
                      child: Text(
                        'TIP OF THE DAY',
                        style: TextStyle(
                          color: Colors.white70,
                          fontSize: 12,
                          fontWeight: FontWeight.w700,
                          letterSpacing: 0.8,
                        ),
                      ),
                    ),
                    Container(
                      padding: const EdgeInsets.symmetric(
                        horizontal: 10,
                        vertical: 4,
                      ),
                      decoration: BoxDecoration(
                        color: Colors.white.withValues(alpha: 0.18),
                        borderRadius: BorderRadius.circular(999),
                      ),
                      child: Text(
                        '$doneCount/${kDailyTips.length} done',
                        style: const TextStyle(
                          color: Colors.white,
                          fontSize: 11,
                          fontWeight: FontWeight.w700,
                        ),
                      ),
                    ),
                  ],
                ),
                const SizedBox(height: 14),
                Text(
                  tipOfTheDay.title,
                  style: const TextStyle(
                    color: Colors.white,
                    fontSize: 20,
                    fontWeight: FontWeight.w800,
                  ),
                ),
                const SizedBox(height: 6),
                Text(
                  tipOfTheDay.body,
                  style: const TextStyle(
                    color: Colors.white70,
                    fontSize: 13.5,
                    height: 1.4,
                  ),
                ),
                const SizedBox(height: 14),
                ClipRRect(
                  borderRadius: BorderRadius.circular(999),
                  child: LinearProgressIndicator(
                    value: progress,
                    minHeight: 7,
                    color: Colors.white,
                    backgroundColor: Colors.white.withValues(alpha: 0.25),
                  ),
                ),
              ],
            ),
          ),
          const SizedBox(height: 16),

          // Filter Chips
          SingleChildScrollView(
            scrollDirection: Axis.horizontal,
            child: Row(
              children: _filters.map((filter) {
                final selected = _selectedFilter == filter;
                return Padding(
                  padding: const EdgeInsets.only(right: 8),
                  child: ChoiceChip(
                    label: Text(filter),
                    selected: selected,
                    selectedColor: AppTheme.primaryGreen,
                    backgroundColor: AppTheme.softMint,
                    labelStyle: TextStyle(
                      color: selected ? Colors.white : AppTheme.darkText,
                      fontWeight: FontWeight.w600,
                    ),
                    side: BorderSide(
                      color: selected
                          ? AppTheme.primaryGreen
                          : AppTheme.borderGreen,
                    ),
                    onSelected: (_) =>
                        setState(() => _selectedFilter = filter),
                  ),
                );
              }).toList(),
            ),
          ),
          const SizedBox(height: 16),

          // Tips List
          Text(
            'Waste & Recycling Tips (${visibleTips.length})',
            style: Theme.of(context).textTheme.titleMedium?.copyWith(
                  fontWeight: FontWeight.w800,
                  color: AppTheme.darkText,
                ),
          ),
          const SizedBox(height: 10),
          ...visibleTips.map((tip) {
            final accent = _chipAccent(tip.category);
            final done = _activeCompletedIds.contains(tip.id);

            return Card(
              margin: const EdgeInsets.only(bottom: 12),
              color: done ? AppTheme.softMint : Colors.white,
              child: Padding(
                padding: const EdgeInsets.all(14),
                child: Row(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    WasteIconBadge(
                      wasteType: tip.category,
                      color: accent,
                      iconOverride: tip.icon,
                      size: 46,
                    ),
                    const SizedBox(width: 12),
                    Expanded(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text(
                            tip.title,
                            style: TextStyle(
                              fontWeight: FontWeight.w800,
                              fontSize: 15,
                              color: AppTheme.darkText,
                              decoration:
                                  done ? TextDecoration.lineThrough : null,
                            ),
                          ),
                          const SizedBox(height: 4),
                          Text(
                            tip.body,
                            style: const TextStyle(
                              color: AppTheme.mutedText,
                              fontSize: 13,
                              height: 1.4,
                            ),
                          ),
                          const SizedBox(height: 8),
                          Container(
                            padding: const EdgeInsets.symmetric(
                              horizontal: 10,
                              vertical: 3,
                            ),
                            decoration: BoxDecoration(
                              color: accent.withValues(alpha: 0.1),
                              borderRadius: BorderRadius.circular(999),
                            ),
                            child: Text(
                              tip.category,
                              style: TextStyle(
                                color: accent,
                                fontSize: 11,
                                fontWeight: FontWeight.w700,
                              ),
                            ),
                          ),
                        ],
                      ),
                    ),
                    IconButton(
                      onPressed: () => _toggleCompleted(tip.id),
                      tooltip: done ? 'Mark not done' : 'Mark done',
                      icon: Icon(
                        done
                            ? Icons.check_circle_rounded
                            : Icons.radio_button_unchecked_rounded,
                        color: done
                            ? AppTheme.primaryGreen
                            : AppTheme.mutedText,
                      ),
                    ),
                  ],
                ),
              ),
            );
          }),
          ],
        ),
      ),
    );
  }
}
