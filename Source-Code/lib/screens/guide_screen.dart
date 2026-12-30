import 'package:material_ui/material_ui.dart';

import '../theme/app_theme.dart';
import '../widgets/waste_icon_badge.dart';

class GuideScreen extends StatelessWidget {
  const GuideScreen({super.key});

  static const _categories = [
    (
      title: 'Wet Waste',
      subtitle: 'Green Bin • Compostable',
      examples: 'Food scraps, fruit peels, coffee grounds, tea leaves, garden waste.',
      color: AppTheme.primaryGreen,
    ),
    (
      title: 'Dry Waste',
      subtitle: 'Blue Bin • Recyclable',
      examples: 'Paper, cardboard, clean plastic bottles, glass jars, aluminum cans.',
      color: Color(0xFF1D6FA5),
    ),
    (
      title: 'Hazardous Waste',
      subtitle: 'Red Bin • Handle Safely',
      examples: 'Batteries, expired medicines, paint & chemicals, CFL/LED bulbs, e-waste, spray cans.',
      color: Color(0xFFC43737),
    ),
  ];

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text('WasteBox Guide')),
      body: ListView.builder(
        padding: const EdgeInsets.all(16),
        itemCount: _categories.length,
        itemBuilder: (context, index) {
          final item = _categories[index];
          return Card(
            margin: const EdgeInsets.only(bottom: 12),
            child: ListTile(
              contentPadding: const EdgeInsets.all(16),
              leading: WasteIconBadge(
                wasteType: item.title,
                size: 48,
                color: item.color,
              ),
              title: Text(
                item.title,
                style: const TextStyle(
                  fontWeight: FontWeight.w700,
                  color: AppTheme.darkText,
                ),
              ),
              subtitle: Padding(
                padding: const EdgeInsets.only(top: 4),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      item.subtitle,
                      style: TextStyle(
                        color: item.color,
                        fontSize: 12,
                        fontWeight: FontWeight.w700,
                      ),
                    ),
                    const SizedBox(height: 4),
                    Text(item.examples),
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
