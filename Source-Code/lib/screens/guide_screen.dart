import 'package:material_ui/material_ui.dart';

import '../theme/app_theme.dart';

class GuideScreen extends StatelessWidget {
  const GuideScreen({super.key});

  static const _categories = [
    (
      title: 'Organic Waste',
      subtitle: 'Green Bin',
      examples: 'Food scraps, fruit peels, dry leaves, garden waste.',
      icon: Icons.compost,
    ),
    (
      title: 'Plastic & Recyclables',
      subtitle: 'Blue / Recycle Bin',
      examples: 'Clean bottles, jars, cans, rigid plastic containers.',
      icon: Icons.recycling,
    ),
    (
      title: 'Paper & Cardboard',
      subtitle: 'Yellow Bin',
      examples: 'Newspapers, notebooks, dry cartons, office paper.',
      icon: Icons.description_outlined,
    ),
    (
      title: 'E-Waste & Hazardous',
      subtitle: 'Red Bin',
      examples: 'Batteries, chargers, bulbs, small broken electronics.',
      icon: Icons.devices_other_outlined,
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
              leading: Container(
                width: 48,
                height: 48,
                decoration: BoxDecoration(
                  color: AppTheme.softMint,
                  borderRadius: BorderRadius.circular(14),
                  border: Border.all(color: AppTheme.borderGreen),
                ),
                child: Icon(item.icon, color: AppTheme.primaryGreen, size: 24),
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
                      style: const TextStyle(
                        color: AppTheme.primaryGreen,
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
