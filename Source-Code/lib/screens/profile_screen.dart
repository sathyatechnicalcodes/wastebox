import 'package:material_ui/material_ui.dart';

import '../theme/app_theme.dart';
import '../widgets/waste_icon_badge.dart';

class ProfileScreen extends StatelessWidget {
  const ProfileScreen({
    super.key,
    required this.totalBins,
    required this.totalPickups,
    required this.onOpenGuide,
    required this.onOpenTips,
    required this.onOpenReport,
    required this.onLogout,
    this.userName,
    this.userEmail,
  });

  final int totalBins;
  final int totalPickups;
  final VoidCallback onOpenGuide;
  final VoidCallback onOpenTips;
  final VoidCallback onOpenReport;
  final VoidCallback onLogout;
  final String? userName;
  final String? userEmail;

  @override
  Widget build(BuildContext context) {
    final displayName = (userName != null && userName!.trim().isNotEmpty)
        ? userName!.trim()
        : 'WasteBox User';
    final displayEmail = (userEmail != null && userEmail!.trim().isNotEmpty)
        ? userEmail!.trim()
        : 'eco@wastebox.app';

    return Scaffold(
      appBar: AppBar(title: const Text('Profile')),
      body: ListView(
        padding: const EdgeInsets.all(20),
        children: [
          Card(
            color: AppTheme.softMint,
            child: Padding(
              padding: const EdgeInsets.all(20),
              child: Row(
                children: [
                  const WasteBoxLogo(size: 56),
                  const SizedBox(width: 14),
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          displayName,
                          style:
                              Theme.of(context).textTheme.titleLarge?.copyWith(
                                    fontWeight: FontWeight.w800,
                                    color: AppTheme.darkText,
                                  ),
                        ),
                        const SizedBox(height: 2),
                        Text(
                          displayEmail,
                          style: const TextStyle(color: AppTheme.mutedText),
                        ),
                      ],
                    ),
                  ),
                ],
              ),
            ),
          ),
          const SizedBox(height: 16),
          Row(
            children: [
              Expanded(
                child: Card(
                  child: Padding(
                    padding: const EdgeInsets.all(16),
                    child: Column(
                      children: [
                        const Icon(
                          Icons.delete_outline,
                          color: AppTheme.primaryGreen,
                        ),
                        const SizedBox(height: 6),
                        Text(
                          '$totalBins',
                          style: Theme.of(context)
                              .textTheme
                              .headlineSmall
                              ?.copyWith(fontWeight: FontWeight.w800),
                        ),
                        const Text(
                          'Bins Tracked',
                          style: TextStyle(
                            color: AppTheme.mutedText,
                            fontSize: 12,
                          ),
                        ),
                      ],
                    ),
                  ),
                ),
              ),
              const SizedBox(width: 12),
              Expanded(
                child: Card(
                  child: Padding(
                    padding: const EdgeInsets.all(16),
                    child: Column(
                      children: [
                        const Icon(
                          Icons.local_shipping_outlined,
                          color: AppTheme.primaryGreen,
                        ),
                        const SizedBox(height: 6),
                        Text(
                          '$totalPickups',
                          style: Theme.of(context)
                              .textTheme
                              .headlineSmall
                              ?.copyWith(fontWeight: FontWeight.w800),
                        ),
                        const Text(
                          'Pickups',
                          style: TextStyle(
                            color: AppTheme.mutedText,
                            fontSize: 12,
                          ),
                        ),
                      ],
                    ),
                  ),
                ),
              ),
            ],
          ),
          const SizedBox(height: 20),
          Card(
            child: Column(
              children: [
                ListTile(
                  leading: const Icon(
                    Icons.add_circle_outline,
                    color: AppTheme.primaryGreen,
                  ),
                  title: const Text('Report Waste / Add Bin'),
                  trailing: const Icon(Icons.chevron_right_rounded),
                  onTap: onOpenReport,
                ),
                const Divider(height: 1, color: AppTheme.borderGreen),
                ListTile(
                  leading: const Icon(
                    Icons.lightbulb_outline_rounded,
                    color: AppTheme.primaryGreen,
                  ),
                  title: const Text('Daily Eco Tips'),
                  trailing: const Icon(Icons.chevron_right_rounded),
                  onTap: onOpenTips,
                ),
                const Divider(height: 1, color: AppTheme.borderGreen),
                ListTile(
                  leading: const Icon(
                    Icons.menu_book_outlined,
                    color: AppTheme.primaryGreen,
                  ),
                  title: const Text('Waste Segregation Guide'),
                  trailing: const Icon(Icons.chevron_right_rounded),
                  onTap: onOpenGuide,
                ),
                const Divider(height: 1, color: AppTheme.borderGreen),
                ListTile(
                  leading: Icon(
                    Icons.logout_rounded,
                    color: Theme.of(context).colorScheme.error,
                  ),
                  title: Text(
                    'Log Out',
                    style: TextStyle(
                      color: Theme.of(context).colorScheme.error,
                      fontWeight: FontWeight.w700,
                    ),
                  ),
                  onTap: onLogout,
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}
