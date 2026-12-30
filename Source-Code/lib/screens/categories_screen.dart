import 'package:material_ui/material_ui.dart';

import '../data/waste_items.dart';
import '../theme/app_theme.dart';
import '../widgets/waste_icon_badge.dart';
import 'category_detail_screen.dart';

class CategoriesScreen extends StatelessWidget {
  const CategoriesScreen({
    super.key,
    required this.onOpenGuide,
    required this.onOpenBins,
    this.onCategoryExplored,
    this.items,
  });

  final VoidCallback onOpenGuide;
  final VoidCallback onOpenBins;
  final ValueChanged<String>? onCategoryExplored;
  final List<WasteItemInfo>? items;

  static const _mainCategories = [
    (
      name: 'Wet Waste',
      binLabel: 'Green Bin • Compostable',
      description: 'Biodegradable organic waste from kitchens and gardens.',
      examples: ['Vegetable peels', 'Fruit waste', 'Leftover food', 'Tea leaves'],
      color: AppTheme.primaryGreen,
    ),
    (
      name: 'Dry Waste',
      binLabel: 'Blue Bin • Recyclable',
      description: 'Clean, moisture-free waste suitable for recycling or recovery.',
      examples: ['Paper', 'Cardboard', 'Plastic bottles', 'Glass'],
      color: Color(0xFF1D6FA5),
    ),
    (
      name: 'Hazardous Waste',
      binLabel: 'Red Bin • Handle Safely',
      description: 'Toxic, chemical, or electrical waste needing special disposal.',
      examples: ['Batteries', 'Medicines', 'Paint & chemicals', 'E-Waste'],
      color: Color(0xFFC43737),
    ),
  ];

  void _openCategory(
    BuildContext context,
    ({
      String name,
      String binLabel,
      String description,
      List<String> examples,
      Color color,
    }) category,
  ) {
    onCategoryExplored?.call(category.name);
    Navigator.of(context).push(
      MaterialPageRoute<void>(
        builder: (_) => CategoryDetailScreen(
          categoryName: category.name,
          binLabel: category.binLabel,
          description: category.description,
          accentColor: category.color,
          itemsOverride: items,
        ),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('Waste Categories'),
        actions: [
          TextButton.icon(
            onPressed: onOpenBins,
            icon: const Icon(Icons.delete_outline, size: 18),
            label: const Text('Bins'),
          ),
          TextButton.icon(
            onPressed: onOpenGuide,
            icon: const Icon(Icons.menu_book_outlined, size: 18),
            label: const Text('Guide'),
          ),
        ],
      ),
      body: ListView.separated(
        padding: const EdgeInsets.all(16),
        itemCount: _mainCategories.length,
        separatorBuilder: (_, _) => const SizedBox(height: 14),
        itemBuilder: (context, index) {
          final category = _mainCategories[index];
          return Card(
            child: InkWell(
              borderRadius: BorderRadius.circular(18),
              onTap: () => _openCategory(context, category),
              child: Padding(
                padding: const EdgeInsets.all(18),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Row(
                      children: [
                        WasteIconBadge(
                          wasteType: category.name,
                          size: 52,
                          color: category.color,
                        ),
                        const SizedBox(width: 14),
                        Expanded(
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              Text(
                                category.name,
                                style: Theme.of(context)
                                    .textTheme
                                    .titleLarge
                                    ?.copyWith(
                                      fontWeight: FontWeight.w800,
                                      color: AppTheme.darkText,
                                    ),
                              ),
                              const SizedBox(height: 3),
                              Text(
                                category.binLabel,
                                style: TextStyle(
                                  color: category.color,
                                  fontSize: 12,
                                  fontWeight: FontWeight.w700,
                                ),
                              ),
                            ],
                          ),
                        ),
                        Icon(
                          Icons.chevron_right_rounded,
                          color: category.color,
                        ),
                      ],
                    ),
                    const SizedBox(height: 12),
                    Text(
                      category.description,
                      style: const TextStyle(
                        fontSize: 13,
                        color: AppTheme.mutedText,
                        height: 1.4,
                      ),
                    ),
                    const SizedBox(height: 12),
                    Wrap(
                      spacing: 8,
                      runSpacing: 8,
                      children: category.examples
                          .map(
                            (example) => Container(
                              padding: const EdgeInsets.symmetric(
                                horizontal: 10,
                                vertical: 5,
                              ),
                              decoration: BoxDecoration(
                                color: category.color.withValues(alpha: 0.08),
                                borderRadius: BorderRadius.circular(999),
                                border: Border.all(
                                  color: category.color.withValues(alpha: 0.25),
                                ),
                              ),
                              child: Text(
                                example,
                                style: TextStyle(
                                  fontSize: 12,
                                  fontWeight: FontWeight.w600,
                                  color: category.color,
                                ),
                              ),
                            ),
                          )
                          .toList(),
                    ),
                    const SizedBox(height: 10),
                    Text(
                      'Tap to view items & simple descriptions',
                      style: TextStyle(
                        fontSize: 11,
                        fontWeight: FontWeight.w600,
                        color: category.color,
                      ),
                    ),
                  ],
                ),
              ),
            ),
          );
        },
      ),
    );
  }
}
