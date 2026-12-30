import 'package:material_ui/material_ui.dart';

import '../theme/app_theme.dart';
import '../widgets/waste_icon_badge.dart';

class CategoriesScreen extends StatelessWidget {
  const CategoriesScreen({
    super.key,
    required this.onOpenGuide,
    required this.onOpenBins,
  });

  final VoidCallback onOpenGuide;
  final VoidCallback onOpenBins;

  static const _categories = [
    (
      name: 'Organic',
      binLabel: 'Green Bin',
      examples: 'Food scraps, fruit peels, dry leaves, garden trimmings.',
    ),
    (
      name: 'Plastic',
      binLabel: 'Blue Recycle Bin',
      examples: 'Clean bottles, tubs, jars, rinsed food containers.',
    ),
    (
      name: 'Paper',
      binLabel: 'Yellow Bin',
      examples: 'Newspapers, notebooks, envelopes, dry cardboard.',
    ),
    (
      name: 'E-Waste',
      binLabel: 'Red Safe Bin',
      examples: 'Batteries, chargers, bulbs, small broken electronics.',
    ),
    (
      name: 'General',
      binLabel: 'Dry Waste Bin',
      examples: 'Tissues, wrappers, non-recyclable everyday items.',
    ),
  ];

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('Waste Categories'),
        actions: [
          TextButton.icon(
            onPressed: onOpenGuide,
            icon: const Icon(Icons.menu_book_outlined, size: 18),
            label: const Text('Guide'),
          ),
        ],
      ),
      body: GridView.builder(
        padding: const EdgeInsets.all(16),
        gridDelegate: const SliverGridDelegateWithFixedCrossAxisCount(
          crossAxisCount: 2,
          crossAxisSpacing: 12,
          mainAxisSpacing: 12,
          childAspectRatio: 0.88,
        ),
        itemCount: _categories.length,
        itemBuilder: (context, index) {
          final category = _categories[index];
          return Card(
            child: InkWell(
              borderRadius: BorderRadius.circular(18),
              onTap: onOpenBins,
              child: Padding(
                padding: const EdgeInsets.all(16),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    WasteIconBadge(wasteType: category.name, size: 48),
                    const SizedBox(height: 14),
                    Text(
                      category.name,
                      style: Theme.of(context).textTheme.titleMedium?.copyWith(
                            fontWeight: FontWeight.w800,
                            color: AppTheme.darkText,
                          ),
                    ),
                    const SizedBox(height: 3),
                    Text(
                      category.binLabel,
                      style: const TextStyle(
                        color: AppTheme.primaryGreen,
                        fontSize: 12,
                        fontWeight: FontWeight.w700,
                      ),
                    ),
                    const SizedBox(height: 8),
                    Expanded(
                      child: Text(
                        category.examples,
                        style: const TextStyle(
                          fontSize: 12,
                          color: AppTheme.mutedText,
                          height: 1.35,
                        ),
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
