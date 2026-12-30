import 'package:material_ui/material_ui.dart';

import '../models/waste_bin.dart';
import '../theme/app_theme.dart';
import '../widgets/stat_card.dart';
import '../widgets/waste_icon_badge.dart';

class DashboardScreen extends StatelessWidget {
  const DashboardScreen({
    super.key,
    required this.bins,
    required this.pickups,
    required this.onReportTap,
    required this.onViewBinsTap,
    this.userName,
    this.userEmail,
  });

  final List<WasteBin> bins;
  final List<PickupRequest> pickups;
  final VoidCallback onReportTap;
  final VoidCallback onViewBinsTap;
  final String? userName;
  final String? userEmail;

  static const _wasteCategories = [
    ('Organic', Icons.compost),
    ('Plastic', Icons.recycling),
    ('Paper', Icons.description_outlined),
    ('E-Waste', Icons.devices_other_outlined),
  ];

  @override
  Widget build(BuildContext context) {
    final colors = Theme.of(context).colorScheme;
    final fullCount = bins.where((b) => b.status == 'Full').length;
    final pendingPickups = pickups.where((p) => p.status != 'completed').length;
    final recyclableKg = bins
        .where((b) =>
            b.wasteType == 'Plastic' ||
            b.wasteType == 'Paper' ||
            b.wasteType == 'E-Waste')
        .fold<int>(0, (sum, b) => sum + ((b.capacityKg * b.fillLevel) ~/ 100));

    return SafeArea(
      child: ListView(
        padding: const EdgeInsets.fromLTRB(20, 16, 20, 24),
        children: [
          Row(
            children: [
              const WasteBoxLogo(size: 44),
              const SizedBox(width: 12),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      'WasteBox',
                      style: Theme.of(context).textTheme.headlineSmall?.copyWith(
                            fontWeight: FontWeight.w800,
                            color: AppTheme.darkText,
                          ),
                    ),
                    Text(
                      (userName != null && userName!.isNotEmpty)
                          ? 'Hi, $userName'
                          : (userEmail != null && userEmail!.isNotEmpty)
                              ? userEmail!
                              : 'Clean & smart waste tracker',
                      style: Theme.of(context)
                          .textTheme
                          .bodySmall
                          ?.copyWith(color: AppTheme.mutedText),
                    ),
                  ],
                ),
              ),
              Container(
                padding: const EdgeInsets.all(10),
                decoration: BoxDecoration(
                  color: AppTheme.softMint,
                  borderRadius: BorderRadius.circular(12),
                  border: Border.all(color: AppTheme.borderGreen),
                ),
                child: const Icon(
                  Icons.eco_outlined,
                  color: AppTheme.primaryGreen,
                  size: 20,
                ),
              ),
            ],
          ),
          const SizedBox(height: 20),
          Container(
            padding: const EdgeInsets.all(22),
            decoration: BoxDecoration(
              color: AppTheme.primaryGreen,
              borderRadius: BorderRadius.circular(24),
            ),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Row(
                  children: [
                    Container(
                      padding: const EdgeInsets.all(8),
                      decoration: BoxDecoration(
                        color: Colors.white.withValues(alpha: 0.18),
                        borderRadius: BorderRadius.circular(10),
                      ),
                      child: const Icon(
                        Icons.delete_outline,
                        color: Colors.white,
                        size: 20,
                      ),
                    ),
                    const SizedBox(width: 10),
                    const Text(
                      'WASTEBOX STATUS',
                      style: TextStyle(
                        color: Colors.white70,
                        fontSize: 12,
                        fontWeight: FontWeight.w700,
                        letterSpacing: 0.8,
                      ),
                    ),
                  ],
                ),
                const SizedBox(height: 14),
                Text(
                  fullCount == 0
                      ? 'Every bin is clean & ready'
                      : '$fullCount bin(s) ready for pickup',
                  style: const TextStyle(
                    color: Colors.white,
                    fontSize: 22,
                    fontWeight: FontWeight.w800,
                  ),
                ),
                const SizedBox(height: 6),
                const Text(
                  'Track fill levels, sort waste properly, and keep your campus green.',
                  style: TextStyle(color: Colors.white70, fontSize: 13),
                ),
                const SizedBox(height: 18),
                Wrap(
                  spacing: 10,
                  runSpacing: 10,
                  children: [
                    FilledButton.icon(
                      onPressed: onReportTap,
                      style: FilledButton.styleFrom(
                        backgroundColor: Colors.white,
                        foregroundColor: AppTheme.primaryGreen,
                      ),
                      icon: const Icon(Icons.add_circle_outline),
                      label: const Text('Report waste'),
                    ),
                    OutlinedButton.icon(
                      onPressed: onViewBinsTap,
                      style: OutlinedButton.styleFrom(
                        foregroundColor: Colors.white,
                        side: const BorderSide(color: Colors.white70),
                        padding: const EdgeInsets.symmetric(
                          horizontal: 18,
                          vertical: 14,
                        ),
                        shape: RoundedRectangleBorder(
                          borderRadius: BorderRadius.circular(14),
                        ),
                      ),
                      icon: const Icon(Icons.delete_outline),
                      label: const Text('View bins'),
                    ),
                  ],
                ),
              ],
            ),
          ),
          const SizedBox(height: 20),
          Text(
            'Waste Categories',
            style: Theme.of(context).textTheme.titleMedium?.copyWith(
                  fontWeight: FontWeight.w800,
                  color: AppTheme.darkText,
                ),
          ),
          const SizedBox(height: 12),
          Row(
            children: _wasteCategories
                .map(
                  (category) => Expanded(
                    child: Padding(
                      padding: const EdgeInsets.symmetric(horizontal: 4),
                      child: Container(
                        padding: const EdgeInsets.symmetric(vertical: 14),
                        decoration: BoxDecoration(
                          color: AppTheme.softMint,
                          borderRadius: BorderRadius.circular(16),
                          border: Border.all(color: AppTheme.borderGreen),
                        ),
                        child: Column(
                          children: [
                            Icon(
                              category.$2,
                              color: AppTheme.primaryGreen,
                              size: 24,
                            ),
                            const SizedBox(height: 6),
                            Text(
                              category.$1,
                              style: const TextStyle(
                                fontSize: 11,
                                fontWeight: FontWeight.w700,
                                color: AppTheme.darkText,
                              ),
                            ),
                          ],
                        ),
                      ),
                    ),
                  ),
                )
                .toList(),
          ),
          const SizedBox(height: 20),
          Text(
            'Today\'s Overview',
            style: Theme.of(context).textTheme.titleMedium?.copyWith(
                  fontWeight: FontWeight.w800,
                  color: AppTheme.darkText,
                ),
          ),
          const SizedBox(height: 12),
          GridView.count(
            crossAxisCount: 2,
            crossAxisSpacing: 12,
            mainAxisSpacing: 12,
            childAspectRatio: 1.25,
            shrinkWrap: true,
            physics: const NeverScrollableScrollPhysics(),
            children: [
              StatCard(
                label: 'Total bins',
                value: '${bins.length}',
                icon: Icons.delete_outline,
              ),
              StatCard(
                label: 'Full bins',
                value: '$fullCount',
                icon: Icons.warning_amber_rounded,
                accentColor:
                    fullCount > 0 ? colors.error : AppTheme.primaryGreen,
              ),
              StatCard(
                label: 'Pending pickups',
                value: '$pendingPickups',
                icon: Icons.local_shipping_outlined,
              ),
              StatCard(
                label: 'Recyclables',
                value: '$recyclableKg kg',
                icon: Icons.recycling,
              ),
            ],
          ),
        ],
      ),
    );
  }
}
