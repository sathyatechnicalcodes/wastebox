import 'package:material_ui/material_ui.dart';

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
    'Organic',
    'Plastic',
    'Paper',
    'E-Waste',
    'General',
    'Full',
  ];

  static const _items = [
    (
      title: 'Organic Waste',
      subtitle: 'Food scraps, peels, garden leaves — Green bin',
      type: 'Organic',
    ),
    (
      title: 'Plastic & Bottles',
      subtitle: 'Clean PET bottles, jars, cans — Blue bin',
      type: 'Plastic',
    ),
    (
      title: 'Paper & Cardboard',
      subtitle: 'Notebooks, newspapers, dry cartons — Yellow bin',
      type: 'Paper',
    ),
    (
      title: 'E-Waste & Batteries',
      subtitle: 'Chargers, bulbs, old gadgets — Red bin',
      type: 'E-Waste',
    ),
    (
      title: 'General Dry Waste',
      subtitle: 'Non-recyclable dry items — General bin',
      type: 'General',
    ),
  ];

  @override
  void dispose() {
    _searchController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final normalized = _query.trim().toLowerCase();
    final matchingBins = normalized.isEmpty
        ? widget.bins
        : widget.bins
            .where((b) =>
                b.name.toLowerCase().contains(normalized) ||
                b.location.toLowerCase().contains(normalized) ||
                b.wasteType.toLowerCase().contains(normalized) ||
                b.status.toLowerCase().contains(normalized))
            .toList();

    final matchingGuides = normalized.isEmpty
        ? _items
        : _items
            .where((item) =>
                item.title.toLowerCase().contains(normalized) ||
                item.subtitle.toLowerCase().contains(normalized) ||
                item.type.toLowerCase().contains(normalized))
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
              hintText: 'Search bins, locations, or waste items...',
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
                  _searchController.text = tag;
                  setState(() => _query = tag);
                },
              );
            }).toList(),
          ),
          const SizedBox(height: 20),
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
                'No matching bins found.',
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
          const SizedBox(height: 16),
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              Text(
                'Waste Items (${matchingGuides.length})',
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
          if (matchingGuides.isEmpty)
            const Padding(
              padding: EdgeInsets.symmetric(vertical: 12),
              child: Text(
                'No matching waste items found.',
                style: TextStyle(color: AppTheme.mutedText),
              ),
            )
          else
            ...matchingGuides.map(
              (item) => Card(
                margin: const EdgeInsets.only(bottom: 10),
                child: ListTile(
                  leading: WasteIconBadge(wasteType: item.type),
                  title: Text(
                    item.title,
                    style: const TextStyle(fontWeight: FontWeight.w700),
                  ),
                  subtitle: Text(item.subtitle),
                  onTap: widget.onOpenCategories,
                ),
              ),
            ),
        ],
      ),
    );
  }
}
