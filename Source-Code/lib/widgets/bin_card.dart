import 'package:material_ui/material_ui.dart';

import '../models/waste_bin.dart';
import '../theme/app_theme.dart';
import 'waste_icon_badge.dart';

class BinCard extends StatelessWidget {
  const BinCard({
    super.key,
    required this.bin,
    required this.onMarkEmpty,
  });

  final WasteBin bin;
  final VoidCallback onMarkEmpty;

  Color _statusColor(ColorScheme colors) {
    switch (bin.status) {
      case 'Full':
        return colors.error;
      case 'Half':
        return const Color(0xFFD98218);
      default:
        return AppTheme.primaryGreen;
    }
  }

  @override
  Widget build(BuildContext context) {
    final colors = Theme.of(context).colorScheme;
    final statusColor = _statusColor(colors);

    return Card(
      margin: const EdgeInsets.only(bottom: 12),
      child: Padding(
        padding: const EdgeInsets.all(16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              children: [
                WasteIconBadge(wasteType: bin.wasteType),
                const SizedBox(width: 12),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        bin.name,
                        style: Theme.of(context)
                            .textTheme
                            .titleMedium
                            ?.copyWith(fontWeight: FontWeight.w700),
                      ),
                      const SizedBox(height: 2),
                      Text(
                        '${bin.location} • ${bin.wasteType}',
                        style: Theme.of(context)
                            .textTheme
                            .bodySmall
                            ?.copyWith(color: AppTheme.mutedText),
                      ),
                    ],
                  ),
                ),
                Container(
                  padding:
                      const EdgeInsets.symmetric(horizontal: 10, vertical: 5),
                  decoration: BoxDecoration(
                    color: statusColor.withValues(alpha: 0.1),
                    borderRadius: BorderRadius.circular(999),
                    border: Border.all(
                      color: statusColor.withValues(alpha: 0.35),
                    ),
                  ),
                  child: Text(
                    bin.status,
                    style: TextStyle(
                      color: statusColor,
                      fontSize: 12,
                      fontWeight: FontWeight.w700,
                    ),
                  ),
                ),
              ],
            ),
            const SizedBox(height: 14),
            ClipRRect(
              borderRadius: BorderRadius.circular(999),
              child: LinearProgressIndicator(
                value: bin.fillLevel / 100,
                minHeight: 8,
                color: statusColor,
                backgroundColor: AppTheme.softMint,
              ),
            ),
            const SizedBox(height: 10),
            Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                Text(
                  '${bin.fillLevel}% full (${bin.capacityKg} kg)',
                  style: Theme.of(context)
                      .textTheme
                      .bodySmall
                      ?.copyWith(color: AppTheme.mutedText),
                ),
                if (bin.fillLevel > 0)
                  TextButton.icon(
                    onPressed: onMarkEmpty,
                    icon: const Icon(Icons.restore_from_trash_outlined, size: 18),
                    label: const Text('Mark empty'),
                  ),
              ],
            ),
          ],
        ),
      ),
    );
  }
}
