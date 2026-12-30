import 'package:material_ui/material_ui.dart';

import '../theme/app_theme.dart';

class ActivityProgressTile extends StatelessWidget {
  const ActivityProgressTile({
    super.key,
    required this.title,
    required this.subtitle,
    required this.value,
    required this.icon,
    this.accentColor,
  });

  final String title;
  final String subtitle;
  final double value;
  final IconData icon;
  final Color? accentColor;

  @override
  Widget build(BuildContext context) {
    final tint = accentColor ?? AppTheme.primaryGreen;
    final clamped = value.clamp(0.0, 1.0);
    final percent = (clamped * 100).round();

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Row(
          children: [
            Icon(icon, color: tint, size: 18),
            const SizedBox(width: 8),
            Expanded(
              child: Text(
                title,
                style: const TextStyle(
                  fontSize: 13.5,
                  fontWeight: FontWeight.w700,
                  color: AppTheme.darkText,
                ),
              ),
            ),
            Text(
              '$subtitle ($percent%)',
              style: TextStyle(
                fontSize: 12,
                fontWeight: FontWeight.w700,
                color: tint,
              ),
            ),
          ],
        ),
        const SizedBox(height: 6),
        ClipRRect(
          borderRadius: BorderRadius.circular(999),
          child: LinearProgressIndicator(
            value: clamped,
            minHeight: 8,
            color: tint,
            backgroundColor: AppTheme.softMint,
          ),
        ),
      ],
    );
  }
}
