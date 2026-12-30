import 'package:material_ui/material_ui.dart';

import '../theme/app_theme.dart';

IconData wasteTypeIcon(String wasteType) {
  switch (wasteType.toLowerCase()) {
    case 'plastic':
      return Icons.recycling;
    case 'organic':
      return Icons.compost;
    case 'paper':
      return Icons.description_outlined;
    case 'e-waste':
      return Icons.devices_other_outlined;
    default:
      return Icons.delete_outline;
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
  });

  final String wasteType;
  final double size;

  @override
  Widget build(BuildContext context) {
    return Container(
      width: size,
      height: size,
      decoration: BoxDecoration(
        color: AppTheme.softMint,
        borderRadius: BorderRadius.circular(12),
        border: Border.all(color: AppTheme.borderGreen),
      ),
      child: Icon(
        wasteTypeIcon(wasteType),
        color: AppTheme.primaryGreen,
        size: size * 0.52,
      ),
    );
  }
}
