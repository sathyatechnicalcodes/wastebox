import 'package:material_ui/material_ui.dart';

import '../data/daily_tips.dart';
import '../data/waste_categories.dart';
import '../data/waste_items.dart';
import '../models/waste_bin.dart';
import '../theme/app_theme.dart';
import '../widgets/responsive_container.dart';
import '../widgets/stat_card.dart';
import '../widgets/waste_icon_badge.dart';
import 'category_detail_screen.dart';
import 'daily_tips_screen.dart';
import 'item_detail_screen.dart';

class DashboardScreen extends StatefulWidget {
  const DashboardScreen({
    super.key,
    required this.bins,
    required this.pickups,
    required this.onReportTap,
    required this.onViewBinsTap,
    this.onQuizTap,
    this.onOpenTips,
    this.onCategoryExplored,
    this.items,
    this.databaseLabel,
    this.onRefreshData,
    this.userName,
    this.userEmail,
  });

  final List<WasteBin> bins;
  final List<PickupRequest> pickups;
  final VoidCallback onReportTap;
  final VoidCallback onViewBinsTap;
  final VoidCallback? onQuizTap;
  final VoidCallback? onOpenTips;
  final ValueChanged<String>? onCategoryExplored;
  final List<WasteItemInfo>? items;
  final String? databaseLabel;
  final VoidCallback? onRefreshData;
  final String? userName;
  final String? userEmail;

  @override
  State<DashboardScreen> createState() => _DashboardScreenState();
}

class _DashboardScreenState extends State<DashboardScreen> {
  final _searchController = TextEditingController();
  String _query = '';

  @override
  void dispose() {
    _searchController.dispose();
    super.dispose();
  }

  void _openQuizDialog() {
    showDialog<void>(
      context: context,
      builder: (dialogContext) => AlertDialog(
        title: const Row(
          children: [
            Icon(Icons.quiz_outlined, color: AppTheme.primaryGreen),
            SizedBox(width: 8),
            Text(
              'Daily Eco Quiz',
              style: TextStyle(
                color: AppTheme.darkText,
                fontWeight: FontWeight.w800,
              ),
            ),
          ],
        ),
        content: const Text(
          'Which bin should a used AA battery go into?',
          style: TextStyle(color: AppTheme.darkText, fontSize: 15),
        ),
        actions: [
          TextButton(
            onPressed: () {
              Navigator.of(dialogContext).pop();
              ScaffoldMessenger.of(context).showSnackBar(
                const SnackBar(
                  content: Text('Not quite — batteries belong in Hazardous Waste.'),
                ),
              );
            },
            child: const Text('Wet Waste'),
          ),
          FilledButton(
            onPressed: () {
              Navigator.of(dialogContext).pop();
              ScaffoldMessenger.of(context).showSnackBar(
                const SnackBar(
                  content: Text('Correct! Always place batteries in the Red Bin.'),
                ),
              );
            },
            child: const Text('Hazardous Waste'),
          ),
        ],
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final colors = Theme.of(context).colorScheme;
    final fullCount = widget.bins.where((b) => b.status == 'Full').length;
    final pendingPickups =
        widget.pickups.where((p) => p.status != 'completed').length;
    final recyclableKg = widget.bins
        .where((b) =>
            b.wasteType == 'Plastic' ||
            b.wasteType == 'Paper' ||
            b.wasteType == 'E-Waste')
        .fold<int>(0, (sum, b) => sum + ((b.capacityKg * b.fillLevel) ~/ 100));

    final greetingName =
        (widget.userName != null && widget.userName!.trim().isNotEmpty)
            ? widget.userName!.trim()
            : 'Eco Hero';

    final normalizedQuery = _query.trim().toLowerCase();
    final filteredCategories = normalizedQuery.isEmpty
        ? kMainWasteCategories
        : kMainWasteCategories
            .where((c) =>
                c.name.toLowerCase().contains(normalizedQuery) ||
                c.binName.toLowerCase().contains(normalizedQuery))
            .toList();
    final matchingItems = normalizedQuery.isEmpty
        ? const <WasteItemInfo>[]
        : (widget.items ?? kWasteItemsCatalog)
            .where((item) => item.matches(normalizedQuery))
            .take(4)
            .toList();
    final filteredTips = normalizedQuery.isEmpty
        ? kDailyTips
        : kDailyTips
            .where((t) =>
                t.title.toLowerCase().contains(normalizedQuery) ||
                t.body.toLowerCase().contains(normalizedQuery))
            .toList();

    return SafeArea(
      child: ResponsiveContainer(
        maxWidth: 820,
        child: ListView(
          padding: const EdgeInsets.fromLTRB(20, 16, 20, 24),
          children: [
            // Header with Welcome Message
            Row(
              children: [
                const WasteBoxLogo(size: 44),
                const SizedBox(width: 12),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        'Welcome, $greetingName',
                        maxLines: 1,
                        overflow: TextOverflow.ellipsis,
                        style: Theme.of(context).textTheme.titleLarge?.copyWith(
                              fontWeight: FontWeight.w800,
                              color: AppTheme.darkText,
                            ),
                      ),
                      Text(
                        (widget.userEmail != null &&
                                widget.userEmail!.isNotEmpty)
                            ? widget.userEmail!
                            : 'WasteBox • Clean & smart tracker',
                        maxLines: 1,
                        overflow: TextOverflow.ellipsis,
                        style: Theme.of(context)
                            .textTheme
                            .bodySmall
                            ?.copyWith(color: AppTheme.mutedText),
                      ),
                    ],
                  ),
                ),
                if (widget.onRefreshData != null)
                  IconButton(
                    onPressed: widget.onRefreshData,
                    tooltip: 'Sync with backend',
                    icon: const Icon(
                      Icons.sync_rounded,
                      color: AppTheme.primaryGreen,
                    ),
                  ),
                Container(
                  padding: const EdgeInsets.all(10),
                  decoration: BoxDecoration(
                    color: AppTheme.softMint,
                    borderRadius: BorderRadius.circular(12),
                    border: Border.all(color: AppTheme.borderGreen),
                  ),
                  child: const Icon(
                    Icons.eco_outlined,
                    color: AppTheme.primaryGreen,
                    size: 20,
                  ),
                ),
              ],
            ),
            if (widget.databaseLabel != null) ...[
              const SizedBox(height: 10),
              Align(
                alignment: Alignment.centerLeft,
                child: Container(
                  padding:
                      const EdgeInsets.symmetric(horizontal: 10, vertical: 4),
                  decoration: BoxDecoration(
                    color: AppTheme.softMint,
                    borderRadius: BorderRadius.circular(999),
                    border: Border.all(color: AppTheme.borderGreen),
                  ),
                  child: Row(
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      const Icon(
                        Icons.storage_rounded,
                        size: 14,
                        color: AppTheme.primaryGreen,
                      ),
                      const SizedBox(width: 6),
                      Text(
                        widget.databaseLabel!,
                        style: const TextStyle(
                          fontSize: 11,
                          fontWeight: FontWeight.w700,
                          color: AppTheme.primaryGreen,
                        ),
                      ),
                    ],
                  ),
                ),
              ),
            ],
            const SizedBox(height: 14),

            // Status Message Banner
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
                        padding: const EdgeInsets.all(7),
                        decoration: BoxDecoration(
                          color: Colors.white.withValues(alpha: 0.18),
                          borderRadius: BorderRadius.circular(10),
                        ),
                        child: const Icon(
                          Icons.campaign_outlined,
                          color: Colors.white,
                          size: 18,
                        ),
                      ),
                      const SizedBox(width: 8),
                      const Text(
                        'WASTEBOX MESSAGE',
                        style: TextStyle(
                          color: Colors.white70,
                          fontSize: 12,
                          fontWeight: FontWeight.w700,
                          letterSpacing: 0.8,
                        ),
                      ),
                    ],
                  ),
                  const SizedBox(height: 12),
                  Text(
                    fullCount == 0
                        ? 'Great job! Every bin is clean.'
                        : '$fullCount bin(s) need pickup soon',
                    style: const TextStyle(
                      color: Colors.white,
                      fontSize: 20,
                      fontWeight: FontWeight.w800,
                    ),
                  ),
                  const SizedBox(height: 4),
                  const Text(
                    'Keep your campus clean by sorting waste and reporting full bins early.',
                    style: TextStyle(color: Colors.white70, fontSize: 13),
                  ),
                  const SizedBox(height: 14),
                  Wrap(
                    spacing: 10,
                    runSpacing: 8,
                    children: [
                      FilledButton.icon(
                        onPressed: widget.onReportTap,
                        style: FilledButton.styleFrom(
                          backgroundColor: Colors.white,
                          foregroundColor: AppTheme.primaryGreen,
                        ),
                        icon: const Icon(Icons.add_circle_outline, size: 18),
                        label: const Text('Report waste'),
                      ),
                      OutlinedButton.icon(
                        onPressed: widget.onViewBinsTap,
                        style: OutlinedButton.styleFrom(
                          foregroundColor: Colors.white,
                          side: const BorderSide(color: Colors.white70),
                        ),
                        icon: const Icon(Icons.delete_outline, size: 18),
                        label: const Text('View bins'),
                      ),
                    ],
                  ),
                ],
              ),
            ),
            const SizedBox(height: 16),

            // Search Bar
            TextField(
              controller: _searchController,
              onChanged: (value) => setState(() => _query = value),
              decoration: InputDecoration(
                hintText: 'Search paper, plastic, food, batteries, tips...',
                prefixIcon: const Icon(
                  Icons.search_rounded,
                  color: AppTheme.primaryGreen,
                ),
                suffixIcon: _query.isNotEmpty
                    ? IconButton(
                        onPressed: () {
                          _searchController.clear();
                          setState(() => _query = '');
                        },
                        tooltip: 'Clear search',
                        icon: const Icon(
                          Icons.close_rounded,
                          color: AppTheme.mutedText,
                        ),
                      )
                    : null,
              ),
            ),
            if (matchingItems.isNotEmpty) ...[
              const SizedBox(height: 14),
              Text(
                'Matching Waste Items',
                style: Theme.of(context).textTheme.titleSmall?.copyWith(
                      fontWeight: FontWeight.w800,
                      color: AppTheme.darkText,
                    ),
              ),
              const SizedBox(height: 8),
              ...matchingItems.map(
                (item) => Card(
                  margin: const EdgeInsets.only(bottom: 8),
                  child: ListTile(
                    leading: WasteIconBadge(
                      wasteType: item.mainCategory,
                      color: wasteCategoryColor(item.mainCategory),
                      iconOverride: wasteItemIcon(item.iconKey),
                    ),
                    title: Text(
                      item.name,
                      style: const TextStyle(fontWeight: FontWeight.w700),
                    ),
                    subtitle: Text('${item.mainCategory} • ${item.binName}'),
                    trailing: const Icon(Icons.chevron_right_rounded),
                    onTap: () => Navigator.of(context).push(
                      MaterialPageRoute<void>(
                        builder: (_) => ItemDetailScreen(item: item),
                      ),
                    ),
                  ),
                ),
              ),
            ],
            const SizedBox(height: 20),

            // Waste Categories
            Text(
              'Waste Categories',
              style: Theme.of(context).textTheme.titleMedium?.copyWith(
                    fontWeight: FontWeight.w800,
                    color: AppTheme.darkText,
                  ),
            ),
            const SizedBox(height: 10),
            if (filteredCategories.isEmpty)
              const Padding(
                padding: EdgeInsets.symmetric(vertical: 12),
                child: Text(
                  'No matching waste categories found.',
                  style: TextStyle(color: AppTheme.mutedText),
                ),
              )
            else
              Row(
                children: filteredCategories
                    .map(
                      (category) => Expanded(
                        child: Padding(
                          padding: const EdgeInsets.symmetric(horizontal: 4),
                          child: InkWell(
                            borderRadius: BorderRadius.circular(16),
                            onTap: () {
                              widget.onCategoryExplored?.call(category.name);
                              Navigator.of(context).push(
                                MaterialPageRoute<void>(
                                  builder: (_) => CategoryDetailScreen(
                                    categoryName: category.name,
                                    binLabel: category.binName,
                                    description: category.description,
                                    accentColor: category.color,
                                    itemsOverride: widget.items,
                                  ),
                                ),
                              );
                            },
                            child: Container(
                              padding: const EdgeInsets.symmetric(
                                vertical: 14,
                                horizontal: 6,
                              ),
                              decoration: BoxDecoration(
                                color: category.color.withValues(alpha: 0.08),
                                borderRadius: BorderRadius.circular(16),
                                border: Border.all(
                                  color: category.color.withValues(alpha: 0.25),
                                ),
                              ),
                              child: Column(
                                children: [
                                  Icon(
                                    category.icon,
                                    color: category.color,
                                    size: 26,
                                  ),
                                  const SizedBox(height: 6),
                                  Text(
                                    category.name,
                                    textAlign: TextAlign.center,
                                    maxLines: 1,
                                    overflow: TextOverflow.ellipsis,
                                    style: const TextStyle(
                                      fontSize: 11,
                                      fontWeight: FontWeight.w800,
                                      color: AppTheme.darkText,
                                    ),
                                  ),
                                  Text(
                                    category.binName,
                                    maxLines: 1,
                                    overflow: TextOverflow.ellipsis,
                                    style: TextStyle(
                                      fontSize: 10,
                                      fontWeight: FontWeight.w600,
                                      color: category.color,
                                    ),
                                  ),
                                ],
                              ),
                            ),
                          ),
                        ),
                      ),
                    )
                    .toList(),
              ),
            const SizedBox(height: 20),

            // Quick Quiz Card
            Card(
              color: AppTheme.softMint,
              child: Padding(
                padding: const EdgeInsets.all(16),
                child: Row(
                  children: [
                    Container(
                      width: 48,
                      height: 48,
                      decoration: BoxDecoration(
                        color: AppTheme.primaryGreen,
                        borderRadius: BorderRadius.circular(14),
                      ),
                      child: const Icon(
                        Icons.quiz_outlined,
                        color: Colors.white,
                        size: 24,
                      ),
                    ),
                    const SizedBox(width: 14),
                    const Expanded(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text(
                            'Quick Eco Quiz',
                            style: TextStyle(
                              fontSize: 15,
                              fontWeight: FontWeight.w800,
                              color: AppTheme.darkText,
                            ),
                          ),
                          SizedBox(height: 2),
                          Text(
                            'Test your waste sorting skills in 10 seconds.',
                            style: TextStyle(
                              fontSize: 12,
                              color: AppTheme.mutedText,
                            ),
                          ),
                        ],
                      ),
                    ),
                    const SizedBox(width: 8),
                    FilledButton(
                      onPressed: widget.onQuizTap ?? _openQuizDialog,
                      style: FilledButton.styleFrom(
                        padding: const EdgeInsets.symmetric(
                          horizontal: 14,
                          vertical: 10,
                        ),
                      ),
                      child: const Text('Start'),
                    ),
                  ],
                ),
              ),
            ),
            const SizedBox(height: 20),

            // Today's Overview Metrics (responsive grid)
            Text(
              "Today's Overview",
              style: Theme.of(context).textTheme.titleMedium?.copyWith(
                    fontWeight: FontWeight.w800,
                    color: AppTheme.darkText,
                  ),
            ),
            const SizedBox(height: 10),
            LayoutBuilder(
              builder: (context, constraints) {
                final columns = responsiveGridColumns(
                  constraints.maxWidth,
                  minColumns: 2,
                  maxColumns: 4,
                );
                return GridView.count(
                  crossAxisCount: columns,
                  crossAxisSpacing: 12,
                  mainAxisSpacing: 12,
                  childAspectRatio: constraints.maxWidth < 360 ? 1.05 : 1.25,
                  shrinkWrap: true,
                  physics: const NeverScrollableScrollPhysics(),
                  children: [
                    StatCard(
                      label: 'Total bins',
                      value: '${widget.bins.length}',
                      icon: Icons.delete_outline,
                    ),
                    StatCard(
                      label: 'Full bins',
                      value: '$fullCount',
                      icon: Icons.warning_amber_rounded,
                      accentColor:
                          fullCount > 0 ? colors.error : AppTheme.primaryGreen,
                    ),
                    StatCard(
                      label: 'Pending pickups',
                      value: '$pendingPickups',
                      icon: Icons.local_shipping_outlined,
                    ),
                    StatCard(
                      label: 'Recyclables',
                      value: '$recyclableKg kg',
                      icon: Icons.recycling,
                    ),
                  ],
                );
              },
            ),
            const SizedBox(height: 20),

            // Daily Tips
            Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                Text(
                  'Daily Eco Tips',
                  style: Theme.of(context).textTheme.titleMedium?.copyWith(
                        fontWeight: FontWeight.w800,
                        color: AppTheme.darkText,
                      ),
                ),
                TextButton(
                  onPressed: widget.onOpenTips ??
                      () => Navigator.of(context).push(
                            MaterialPageRoute<void>(
                              builder: (_) => const DailyTipsScreen(),
                            ),
                          ),
                  child: const Text('See all'),
                ),
              ],
            ),
            const SizedBox(height: 6),
            if (filteredTips.isEmpty)
              const Padding(
                padding: EdgeInsets.symmetric(vertical: 12),
                child: Text(
                  'No matching daily tips found.',
                  style: TextStyle(color: AppTheme.mutedText),
                ),
              )
            else
              ...filteredTips.take(3).map(
                (tip) => Card(
                  margin: const EdgeInsets.only(bottom: 10),
                  child: ListTile(
                    leading: Container(
                      width: 42,
                      height: 42,
                      decoration: BoxDecoration(
                        color: AppTheme.softMint,
                        borderRadius: BorderRadius.circular(12),
                        border: Border.all(color: AppTheme.borderGreen),
                      ),
                      child: Icon(
                        tip.icon,
                        color: AppTheme.primaryGreen,
                        size: 20,
                      ),
                    ),
                    title: Text(
                      tip.title,
                      style: const TextStyle(
                        fontWeight: FontWeight.w700,
                        color: AppTheme.darkText,
                        fontSize: 14,
                      ),
                    ),
                    subtitle: Text(
                      tip.body,
                      style: const TextStyle(
                        color: AppTheme.mutedText,
                        fontSize: 12,
                      ),
                    ),
                    onTap: widget.onOpenTips ??
                        () => Navigator.of(context).push(
                              MaterialPageRoute<void>(
                                builder: (_) => const DailyTipsScreen(),
                              ),
                            ),
                  ),
                ),
              ),
          ],
        ),
      ),
    );
  }
}
