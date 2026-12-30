import 'package:material_ui/material_ui.dart';

import '../data/waste_categories.dart';
import '../data/waste_items.dart';
import '../theme/app_theme.dart';
import '../widgets/responsive_container.dart';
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

  void _openCategory(BuildContext context, WasteCategoryMeta category) {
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
      body: ResponsiveContainer(
        maxWidth: 820,
        child: ListView.separated(
          padding: const EdgeInsets.all(16),
          itemCount: kMainWasteCategories.length,
          separatorBuilder: (_, _) => const SizedBox(height: 14),
          itemBuilder: (context, index) {
            final category = kMainWasteCategories[index];
            final source = items ?? kWasteItemsCatalog;
            final count =
                source.where((i) => i.mainCategory == category.name).length;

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
                                  '${category.binLabel} • $count items',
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
                                    color:
                                        category.color.withValues(alpha: 0.25),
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
      ),
    );
  }
}
