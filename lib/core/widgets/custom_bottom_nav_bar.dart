import 'package:material_ui/material_ui.dart';
import 'package:overload_pro_app/core/constants/app_icons.dart';
import 'package:overload_pro_app/core/generated/l10n/app_localizations.dart';

/// Bottom navigation for the three main tabs.
///
/// Uses the Material 3 [NavigationBar], so each destination fills an equal
/// share of the bar's width and the whole share is tappable. Styling comes
/// from the app's [NavigationBarThemeData].
class CustomBottomNavBar extends StatelessWidget {
  const CustomBottomNavBar({
    required this.currentIndex,
    required this.onTap,
    super.key,
  });

  final int currentIndex;
  final ValueChanged<int> onTap;

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context)!;
    return NavigationBar(
      selectedIndex: currentIndex,
      onDestinationSelected: onTap,
      destinations: [
        NavigationDestination(
          icon: const Icon(AppIcons.workout),
          selectedIcon: const Icon(AppIcons.workoutSelected),
          label: l10n.navHome,
        ),
        NavigationDestination(
          icon: const Icon(AppIcons.history),
          selectedIcon: const Icon(AppIcons.historySelected),
          label: l10n.navHistory,
        ),
        NavigationDestination(
          icon: const Icon(AppIcons.profile),
          selectedIcon: const Icon(AppIcons.profileSelected),
          label: l10n.navProfile,
        ),
      ],
    );
  }
}
