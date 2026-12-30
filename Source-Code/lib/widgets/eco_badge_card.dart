import 'package:material_ui/material_ui.dart';

import '../data/badges.dart';
import '../theme/app_theme.dart';

class EcoBadgeCard extends StatelessWidget {
  const EcoBadgeCard({
    super.key,
    required this.badge,
  });

  final EcoBadge badge;

  @override
  Widget build(BuildContext context) {
    final unlocked = badge.unlocked;

    return Card(
      color: unlocked ? AppTheme.softMint : Colors.white,
      child: Padding(
        padding: const EdgeInsets.all(14),
        child: Row(
          children: [
            Container(
              width: 46,
              height: 46,
              decoration: BoxDecoration(
                color: unlocked
                    ? AppTheme.primaryGreen
                    : AppTheme.softMint,
                borderRadius: BorderRadius.circular(14),
                border: Border.all(
                  color: unlocked
                      ? AppTheme.primaryGreen
                      : AppTheme.borderGreen,
                ),
              ),
              child: Icon(
                unlocked ? badge.icon : Icons.lock_outline_rounded,
                color: unlocked ? Colors.white : AppTheme.mutedText,
                size: 22,
              ),
            ),
            const SizedBox(width: 12),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    badge.title,
                    style: TextStyle(
                      fontSize: 14,
                      fontWeight: FontWeight.w800,
                      color: unlocked ? AppTheme.darkText : AppTheme.mutedText,
                    ),
                  ),
                  const SizedBox(height: 2),
                  Text(
                    badge.subtitle,
                    style: const TextStyle(
                      fontSize: 12,
                      color: AppTheme.mutedText,
                    ),
                  ),
                ],
              ),
            ),
            Container(
              padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 4),
              decoration: BoxDecoration(
                color: unlocked
                    ? AppTheme.primaryGreen.withValues(alpha: 0.12)
                    : const Color(0xFFF3F6F4),
                borderRadius: BorderRadius.circular(999),
              ),
              child: Text(
                unlocked ? 'Earned' : 'Locked',
                style: TextStyle(
                  fontSize: 11,
                  fontWeight: FontWeight.w700,
                  color: unlocked ? AppTheme.primaryGreen : AppTheme.mutedText,
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}
