import 'package:material_ui/material_ui.dart';

import '../theme/app_theme.dart';
import '../widgets/waste_icon_badge.dart';

class SplashScreen extends StatelessWidget {
  const SplashScreen({
    super.key,
    required this.onGetStarted,
  });

  final VoidCallback onGetStarted;

  static const _wasteIcons = [
    Icons.compost,
    Icons.recycling,
    Icons.description_outlined,
    Icons.devices_other_outlined,
  ];

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: Colors.white,
      body: SafeArea(
        child: Padding(
          padding: const EdgeInsets.fromLTRB(28, 24, 28, 32),
          child: Column(
            children: [
              const Spacer(),
              Container(
                padding: const EdgeInsets.all(24),
                decoration: BoxDecoration(
                  color: AppTheme.softMint,
                  shape: BoxShape.circle,
                  border: Border.all(color: AppTheme.borderGreen, width: 1.5),
                ),
                child: const WasteBoxLogo(size: 96),
              ),
              const SizedBox(height: 28),
              Text(
                'WasteBox',
                style: Theme.of(context).textTheme.displaySmall?.copyWith(
                      fontWeight: FontWeight.w900,
                      color: AppTheme.darkText,
                      letterSpacing: -0.5,
                    ),
              ),
              const SizedBox(height: 10),
              Text(
                'Clean & smart waste tracking\nfor a greener tomorrow.',
                textAlign: TextAlign.center,
                style: Theme.of(context).textTheme.bodyLarge?.copyWith(
                      color: AppTheme.mutedText,
                      height: 1.45,
                    ),
              ),
              const SizedBox(height: 28),
              Row(
                mainAxisAlignment: MainAxisAlignment.center,
                children: _wasteIcons
                    .map(
                      (icon) => Container(
                        margin: const EdgeInsets.symmetric(horizontal: 6),
                        width: 44,
                        height: 44,
                        decoration: BoxDecoration(
                          color: AppTheme.softMint,
                          borderRadius: BorderRadius.circular(14),
                          border: Border.all(color: AppTheme.borderGreen),
                        ),
                        child: Icon(
                          icon,
                          color: AppTheme.primaryGreen,
                          size: 22,
                        ),
                      ),
                    )
                    .toList(),
              ),
              const Spacer(),
              SizedBox(
                width: double.infinity,
                child: FilledButton.icon(
                  onPressed: onGetStarted,
                  style: FilledButton.styleFrom(
                    backgroundColor: AppTheme.primaryGreen,
                    foregroundColor: Colors.white,
                    padding: const EdgeInsets.symmetric(vertical: 16),
                    shape: RoundedRectangleBorder(
                      borderRadius: BorderRadius.circular(16),
                    ),
                    textStyle: const TextStyle(
                      fontSize: 16,
                      fontWeight: FontWeight.w800,
                    ),
                  ),
                  icon: const Icon(Icons.arrow_forward_rounded),
                  label: const Text('Get Started'),
                ),
              ),
              const SizedBox(height: 12),
              Text(
                'Sort smart • Recycle more • Stay clean',
                style: Theme.of(context).textTheme.bodySmall?.copyWith(
                      color: AppTheme.mutedText,
                      fontWeight: FontWeight.w600,
                    ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
