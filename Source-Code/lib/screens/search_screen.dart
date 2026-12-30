import 'package:material_ui/material_ui.dart';

import '../data/waste_items.dart';
import '../models/waste_bin.dart';
import '../theme/app_theme.dart';
import '../widgets/waste_icon_badge.dart';

class SearchScreen extends StatefulWidget {
  const SearchScreen({
    super.key,
    required this.bins,
    required this.onOpenBins,
    required this.onOpenCategories,
  });

  final List<WasteBin> bins;
  final VoidCallback onOpenBins;
  final VoidCallback onOpenCategories;

  @override
  State<SearchScreen> createState() => _SearchScreenState();
}

class _SearchScreenState extends State<SearchScreen> {
  final _searchController = TextEditingController();
  String _query = '';

  static const _quickTags = [
    'Wet Waste',
    'Dry Waste',
    'Hazardous Waste',
    'Paper',
    'Plastic',
    'Food',
    'Batteries',
  ];

  @override
  void dispose() {
    _searchController.dispose();
    super.dispose();
  }

  void _showItemDetails(WasteItemInfo item) {
    showModalBottomSheet<void>(
      context: context,
      backgroundColor: Colors.white,
      shape: const RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(top: Radius.circular(24)),
      ),
      builder: (sheetContext) => Padding(
        padding: const EdgeInsets.fromLTRB(24, 20, 24, 28),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              children: [
                WasteIconBadge(
                  wasteType: item.mainCategory,
                  size: 52,
                  color: wasteCategoryColor(item.mainCategory),
                ),
                const SizedBox(width: 14),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        item.name,
                        style: Theme.of(sheetContext)
                            .textTheme
                            .titleLarge
                            ?.copyWith(
                              fontWeight: FontWeight.w800,
                              color: AppTheme.darkText,
                            ),
                      ),
                      const SizedBox(height: 4),
                      Text(
                        '${item.mainCategory} • ${item.binName}',
                        style: TextStyle(
                          color: wasteCategoryColor(item.mainCategory),
                          fontWeight: FontWeight.w700,
                        ),
                      ),
                    ],
                  ),
                ),
              ],
            ),
            const SizedBox(height: 14),
            Text(
              item.description,
              style: const TextStyle(
                color: AppTheme.darkText,
                fontSize: 14,
                height: 1.4,
              ),
            ),
            const SizedBox(height: 12),
            Container(
              padding: const EdgeInsets.all(14),
              decoration: BoxDecoration(
                color: AppTheme.softMint,
                borderRadius: BorderRadius.circular(14),
                border: Border.all(color: AppTheme.borderGreen),
              ),
              child: Row(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  const Icon(
                    Icons.lightbulb_outline_rounded,
                    color: AppTheme.primaryGreen,
                    size: 20,
                  ),
                  const SizedBox(width: 10),
                  Expanded(
                    child: Text(
                      item.tip,
                      style: const TextStyle(
                        color: AppTheme.darkText,
                        height: 1.4,
                      ),
                    ),
                  ),
                ],
              ),
            ),
            const SizedBox(height: 18),
            SizedBox(
              width: double.infinity,
              child: FilledButton(
                onPressed: () => Navigator.of(sheetContext).pop(),
                child: const Text('Got it'),
              ),
            ),
          ],
        ),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final normalized = _query.trim().toLowerCase();

    final matchingItems = normalized.isEmpty
        ? kWasteItemsCatalog
        : kWasteItemsCatalog.where((item) => item.matches(normalized)).toList();

    final matchingBins = normalized.isEmpty
        ? widget.bins
        : widget.bins
            .where((b) =>
                b.name.toLowerCase().contains(normalized) ||
                b.location.toLowerCase().contains(normalized) ||
                b.wasteType.toLowerCase().contains(normalized) ||
                b.status.toLowerCase().contains(normalized))
            .toList();

    return Scaffold(
      appBar: AppBar(title: const Text('Search WasteBox')),
      body: ListView(
        padding: const EdgeInsets.fromLTRB(16, 8, 16, 24),
        children: [
          TextField(
            controller: _searchController,
            onChanged: (value) => setState(() => _query = value),
            decoration: InputDecoration(
              hintText: 'Search paper, plastic, food, batteries...',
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
          const SizedBox(height: 14),
          Wrap(
            spacing: 8,
            runSpacing: 8,
            children: _quickTags.map((tag) {
              final selected = _query.toLowerCase() == tag.toLowerCase();
              return ActionChip(
                label: Text(tag),
                backgroundColor:
                    selected ? AppTheme.primaryGreen : AppTheme.softMint,
                labelStyle: TextStyle(
                  color: selected ? Colors.white : AppTheme.darkText,
                  fontWeight: FontWeight.w600,
                ),
                side: BorderSide(
                  color:
                      selected ? AppTheme.primaryGreen : AppTheme.borderGreen,
                ),
                onPressed: () {
                  if (selected) {
                    _searchController.clear();
                    setState(() => _query = '');
                  } else {
                    _searchController.text = tag;
                    setState(() => _query = tag);
                  }
                },
              );
            }).toList(),
          ),
          const SizedBox(height: 20),
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              Text(
                'Waste Items (${matchingItems.length})',
                style: Theme.of(context).textTheme.titleMedium?.copyWith(
                      fontWeight: FontWeight.w800,
                      color: AppTheme.darkText,
                    ),
              ),
              TextButton(
                onPressed: widget.onOpenCategories,
                child: const Text('Categories'),
              ),
            ],
          ),
          const SizedBox(height: 6),
          if (matchingItems.isEmpty)
            const Padding(
              padding: EdgeInsets.symmetric(vertical: 16),
              child: Text(
                'No matching waste items. Try "paper", "plastic", "food", or "batteries".',
                style: TextStyle(color: AppTheme.mutedText),
              ),
            )
          else
            ...matchingItems.map((item) {
              final badgeColor = wasteCategoryColor(item.mainCategory);
              return Card(
                margin: const EdgeInsets.only(bottom: 10),
                child: ListTile(
                  leading: WasteIconBadge(
                    wasteType: item.mainCategory,
                    color: badgeColor,
                  ),
                  title: Text(
                    item.name,
                    style: const TextStyle(
                      fontWeight: FontWeight.w700,
                      color: AppTheme.darkText,
                    ),
                  ),
                  subtitle: Text(
                    '${item.binName} • ${item.description}',
                    maxLines: 2,
                    overflow: TextOverflow.ellipsis,
                    style: const TextStyle(color: AppTheme.mutedText),
                  ),
                  trailing: Container(
                    padding: const EdgeInsets.symmetric(
                      horizontal: 9,
                      vertical: 4,
                    ),
                    decoration: BoxDecoration(
                      color: badgeColor.withValues(alpha: 0.1),
                      borderRadius: BorderRadius.circular(999),
                    ),
                    child: Text(
                      item.disposalTag,
                      style: TextStyle(
                        color: badgeColor,
                        fontSize: 11,
                        fontWeight: FontWeight.w700,
                      ),
                    ),
                  ),
                  onTap: () => _showItemDetails(item),
                ),
              );
            }),
          const SizedBox(height: 16),
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              Text(
                'Smart Bins (${matchingBins.length})',
                style: Theme.of(context).textTheme.titleMedium?.copyWith(
                      fontWeight: FontWeight.w800,
                      color: AppTheme.darkText,
                    ),
              ),
              TextButton(
                onPressed: widget.onOpenBins,
                child: const Text('View all'),
              ),
            ],
          ),
          const SizedBox(height: 6),
          if (matchingBins.isEmpty)
            const Padding(
              padding: EdgeInsets.symmetric(vertical: 12),
              child: Text(
                'No matching smart bins found.',
                style: TextStyle(color: AppTheme.mutedText),
              ),
            )
          else
            ...matchingBins.map(
              (bin) => Card(
                margin: const EdgeInsets.only(bottom: 10),
                child: ListTile(
                  leading: WasteIconBadge(wasteType: bin.wasteType),
                  title: Text(
                    bin.name,
                    style: const TextStyle(fontWeight: FontWeight.w700),
                  ),
                  subtitle: Text('${bin.location} • ${bin.wasteType}'),
                  trailing: Text(
                    '${bin.fillLevel}%',
                    style: const TextStyle(
                      color: AppTheme.primaryGreen,
                      fontWeight: FontWeight.w800,
                    ),
                  ),
                  onTap: widget.onOpenBins,
                ),
              ),
            ),
        ],
      ),
    );
  }
}
