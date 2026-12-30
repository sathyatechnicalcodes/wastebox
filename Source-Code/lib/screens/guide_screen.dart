import 'package:material_ui/material_ui.dart';

import '../data/waste_categories.dart';
import '../theme/app_theme.dart';
import '../widgets/responsive_container.dart';
import '../widgets/waste_icon_badge.dart';

class GuideScreen extends StatelessWidget {
  const GuideScreen({super.key});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text('WasteBox Guide')),
      body: ResponsiveContainer(
        maxWidth: 820,
        child: ListView.builder(
          padding: const EdgeInsets.all(16),
          itemCount: kMainWasteCategories.length,
          itemBuilder: (context, index) {
            final item = kMainWasteCategories[index];
            return Card(
              margin: const EdgeInsets.only(bottom: 12),
              child: ListTile(
                contentPadding: const EdgeInsets.all(16),
                leading: WasteIconBadge(
                  wasteType: item.name,
                  size: 48,
                  color: item.color,
                ),
                title: Text(
                  item.name,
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
                        item.binLabel,
                        style: TextStyle(
                          color: item.color,
                          fontSize: 12,
                          fontWeight: FontWeight.w700,
                        ),
                      ),
                      const SizedBox(height: 4),
                      Text(
                        '${item.description}\nExamples: ${item.examples.join(', ')}.',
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
