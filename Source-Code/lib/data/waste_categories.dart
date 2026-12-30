import 'package:material_ui/material_ui.dart';

import '../theme/app_theme.dart';

class WasteCategoryMeta {
  const WasteCategoryMeta({
    required this.id,
    required this.name,
    required this.binName,
    required this.binLabel,
    required this.description,
    required this.examples,
    required this.icon,
    required this.color,
  });

  final String id;
  final String name;
  final String binName;
  final String binLabel;
  final String description;
  final List<String> examples;
  final IconData icon;
  final Color color;
}

const List<WasteCategoryMeta> kMainWasteCategories = [
  WasteCategoryMeta(
    id: 'wet',
    name: 'Wet Waste',
    binName: 'Green Bin',
    binLabel: 'Green Bin • Compostable',
    description: 'Biodegradable organic waste from kitchens and gardens.',
    examples: ['Vegetable peels', 'Fruit waste', 'Leftover food', 'Tea leaves'],
    icon: Icons.compost,
    color: AppTheme.primaryGreen,
  ),
  WasteCategoryMeta(
    id: 'dry',
    name: 'Dry Waste',
    binName: 'Blue Bin',
    binLabel: 'Blue Bin • Recyclable',
    description: 'Clean, moisture-free waste suitable for recycling or recovery.',
    examples: ['Paper', 'Cardboard', 'Plastic bottles', 'Glass'],
    icon: Icons.recycling,
    color: Color(0xFF1D6FA5),
  ),
  WasteCategoryMeta(
    id: 'hazardous',
    name: 'Hazardous Waste',
    binName: 'Red Bin',
    binLabel: 'Red Bin • Handle Safely',
    description: 'Toxic, chemical, or electrical waste needing special disposal.',
    examples: ['Batteries', 'Medicines', 'Paint & chemicals', 'E-Waste'],
    icon: Icons.warning_amber_rounded,
    color: Color(0xFFC43737),
  ),
];

WasteCategoryMeta findWasteCategoryMeta(String name) {
  return kMainWasteCategories.firstWhere(
    (c) => c.name.toLowerCase() == name.toLowerCase(),
    orElse: () => kMainWasteCategories.first,
  );
}
