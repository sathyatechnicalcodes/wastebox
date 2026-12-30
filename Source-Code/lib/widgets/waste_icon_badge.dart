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
  });

  final String wasteType;
  final double size;
  final Color? color;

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
        wasteTypeIcon(wasteType),
        color: tint,
        size: size * 0.52,
      ),
    );
  }
}
