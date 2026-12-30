import 'package:material_ui/material_ui.dart';

import '../theme/app_theme.dart';

IconData wasteTypeIcon(String wasteType) {
  switch (wasteType.toLowerCase()) {
    case 'wet waste':
    case 'wet':
    case 'organic':
      return Icons.compost;
    case 'dry waste':
    case 'dry':
    case 'plastic':
      return Icons.recycling;
    case 'paper':
      return Icons.description_outlined;
    case 'hazardous waste':
    case 'hazardous':
    case 'e-waste':
      return Icons.warning_amber_rounded;
    default:
      return Icons.delete_outline;
  }
}

IconData wasteItemIcon(String iconKey) {
  switch (iconKey) {
    case 'vegetable':
      return Icons.eco_outlined;
    case 'fruit':
      return Icons.local_florist_outlined;
    case 'food':
      return Icons.restaurant_outlined;
    case 'coffee':
      return Icons.local_cafe_outlined;
    case 'garden':
      return Icons.park_outlined;
    case 'paper':
      return Icons.description_outlined;
    case 'cardboard':
      return Icons.inventory_2_outlined;
    case 'bottle':
      return Icons.water_drop_outlined;
    case 'glass':
      return Icons.wine_bar_outlined;
    case 'newspaper':
      return Icons.newspaper_outlined;
    case 'container':
      return Icons.takeout_dining_outlined;
    case 'can':
      return Icons.recycling;
    case 'battery':
      return Icons.battery_alert_outlined;
    case 'medicine':
      return Icons.medication_outlined;
    case 'chemical':
      return Icons.science_outlined;
    case 'bulb':
      return Icons.lightbulb_outline_rounded;
    case 'ewaste':
      return Icons.cable_outlined;
    case 'spray':
      return Icons.cleaning_services_outlined;
    default:
      return Icons.delete_outline;
  }
}

Color wasteCategoryColor(String category) {
  switch (category.toLowerCase()) {
    case 'wet waste':
    case 'wet':
    case 'organic':
      return AppTheme.primaryGreen;
    case 'dry waste':
    case 'dry':
    case 'plastic':
    case 'paper':
      return const Color(0xFF1D6FA5);
    case 'hazardous waste':
    case 'hazardous':
    case 'e-waste':
      return const Color(0xFFC43737);
    default:
      return AppTheme.primaryGreen;
  }
}

class WasteBoxLogo extends StatelessWidget {
  const WasteBoxLogo({super.key, this.size = 40});

  final double size;

  @override
  Widget build(BuildContext context) {
    return Container(
      width: size,
      height: size,
      decoration: BoxDecoration(
        color: AppTheme.primaryGreen,
        borderRadius: BorderRadius.circular(size * 0.3),
      ),
      child: Icon(
        Icons.recycling,
        color: Colors.white,
        size: size * 0.58,
      ),
    );
  }
}

class WasteIconBadge extends StatelessWidget {
  const WasteIconBadge({
    super.key,
    required this.wasteType,
    this.size = 44,
    this.color,
    this.iconOverride,
  });

  final String wasteType;
  final double size;
  final Color? color;
  final IconData? iconOverride;

  @override
  Widget build(BuildContext context) {
    final tint = color ?? AppTheme.primaryGreen;
    return Container(
      width: size,
      height: size,
      decoration: BoxDecoration(
        color: tint.withValues(alpha: 0.1),
        borderRadius: BorderRadius.circular(12),
        border: Border.all(color: tint.withValues(alpha: 0.28)),
      ),
      child: Icon(
        iconOverride ?? wasteTypeIcon(wasteType),
        color: tint,
        size: size * 0.52,
      ),
    );
  }
}
