import 'package:material_ui/material_ui.dart';

class EcoTip {
  const EcoTip({
    required this.id,
    required this.title,
    required this.body,
    required this.category,
    required this.icon,
  });

  final String id;
  final String title;
  final String body;
  final String category;
  final IconData icon;
}

const List<EcoTip> kDailyTips = [
  EcoTip(
    id: 'tip-1',
    title: 'Rinse before recycling',
    body:
        'Empty and rinse plastic bottles, glass jars, and cans so they stay clean enough to recycle.',
    category: 'Recycling',
    icon: Icons.water_drop_outlined,
  ),
  EcoTip(
    id: 'tip-2',
    title: 'Separate wet & dry waste',
    body:
        'Keep kitchen food scraps in the Green Bin so dry paper and plastic stay moisture-free.',
    category: 'Wet Waste',
    icon: Icons.eco_outlined,
  ),
  EcoTip(
    id: 'tip-3',
    title: 'Drop batteries safely',
    body:
        'Never throw AA, AAA, or phone batteries into regular trash. Use the Red Bin drop-off.',
    category: 'Hazardous Waste',
    icon: Icons.battery_alert_outlined,
  ),
  EcoTip(
    id: 'tip-4',
    title: 'Compost vegetable peels',
    body:
        'Vegetable peels, fruit skins, and tea leaves break down into rich soil for plants.',
    category: 'Wet Waste',
    icon: Icons.compost,
  ),
  EcoTip(
    id: 'tip-5',
    title: 'Flatten cardboard boxes',
    body:
        'Break down shipping cartons before placing them in the Blue Bin to save storage space.',
    category: 'Dry Waste',
    icon: Icons.inventory_2_outlined,
  ),
  EcoTip(
    id: 'tip-6',
    title: 'Carry a reusable bag',
    body:
        'Bring cloth or tote bags when shopping to cut down on single-use plastic waste.',
    category: 'Recycling',
    icon: Icons.shopping_bag_outlined,
  ),
  EcoTip(
    id: 'tip-7',
    title: 'Keep paper clean & dry',
    body:
        'Avoid recycling greasy pizza boxes or wet tissues — only clean dry paper can be recycled.',
    category: 'Dry Waste',
    icon: Icons.description_outlined,
  ),
  EcoTip(
    id: 'tip-8',
    title: 'Seal old medicines & paint',
    body:
        'Keep expired medicines, sprays, and chemicals tightly closed and away from regular bins.',
    category: 'Hazardous Waste',
    icon: Icons.medication_outlined,
  ),
  EcoTip(
    id: 'tip-9',
    title: 'Switch to reusable bottles',
    body:
        'Refill one durable water bottle each day instead of buying disposable plastic bottles.',
    category: 'Recycling',
    icon: Icons.local_drink_outlined,
  ),
  EcoTip(
    id: 'tip-10',
    title: 'Reduce leftover food waste',
    body:
        'Store cooked leftovers in airtight containers and label dates so food gets eaten in time.',
    category: 'Wet Waste',
    icon: Icons.restaurant_outlined,
  ),
];
