import 'package:farmabook/core/l10n/texts.dart';
import 'package:farmabook/core/session/current_user.dart';
import 'package:farmabook/core/settings/app_settings.dart';
import 'package:farmabook/features/profile/providers/profile_providers.dart';
import 'package:farmabook/features/profile/providers/reminder_providers.dart';
import 'package:farmabook/features/profile/screens/profile_screen.dart';
import 'package:farmabook/core/widgets/app_header.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../utils/slide_route.dart';
import 'dashboard_screen.dart';
import 'package:farmabook/features/assistant/screens/assistant_screen.dart';
import 'package:farmabook/features/loan/screens/loan_management_screen.dart';
import 'package:farmabook/features/tractor/screens/tractor_screen.dart';
import 'package:farmabook/features/market/screens/market_notices_screen.dart';
import 'package:farmabook/features/market/screens/inspections_screen.dart';
import 'package:farmabook/features/market/screens/market_screen.dart';
import 'package:farmabook/features/mandi/screens/mandi_screen.dart';

class MainDashboardScreen extends ConsumerStatefulWidget {
  const MainDashboardScreen({super.key});

  @override
  ConsumerState<MainDashboardScreen> createState() =>
      _MainDashboardScreenState();
}

class _MainDashboardScreenState extends ConsumerState<MainDashboardScreen> {
  late StartTab _selected = ref.read(appSettingsProvider).startTab;

  static Widget _screenOf(StartTab tab) => switch (tab) {
        StartTab.dashboard => const DashboardScreen(),
        StartTab.loans => const LoanManagementScreen(),
        StartTab.tractor => const TractorScreen(),
        StartTab.market => const MarketScreen(),
        StartTab.mandi => const MandiScreen(),
        StartTab.inspections => const InspectionList(),
      };

  static IconData _iconOf(StartTab tab) => switch (tab) {
        StartTab.dashboard => Icons.dashboard_rounded,
        StartTab.loans => Icons.account_balance,
        StartTab.tractor => Icons.agriculture,
        StartTab.market => Icons.storefront,
        StartTab.mandi => Icons.currency_rupee,
        StartTab.inspections => Icons.fact_check_outlined,
      };

  void _navigateToProfile() {
    if (ref.read(currentUserProvider).valueOrNull == null) return;
    Navigator.of(context).push(SlideFromRightRoute(page: const ProfileScreen()));
  }

  @override
  Widget build(BuildContext context) {
    final user = ref.watch(currentUserProvider);
    // Keeps the reminders up to date while the app is open
    ref.listen(reminderSyncProvider, (_, __) {});
    final tabs = StartTab.forUser(
        farmer: user.valueOrNull?.isFarmer ?? true,
        onlyInspector: user.valueOrNull?.isOnlyInspector ?? false);
    final selected = tabs.contains(_selected) ? _selected : tabs.first;
    final bool isDark = Theme.of(context).brightness != Brightness.dark;
    final Color scaffoldBg = isDark ? const Color(0xFF081712) : Colors.white;
    final Color secondaryText = isDark
        ? Colors.grey.shade300
        : Colors.grey.shade700;
    final Color accent = isDark
        ? Colors.greenAccent.shade200
        : Colors.green.shade700;

    return Scaffold(
      backgroundColor: scaffoldBg,
      body: SafeArea(
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            AppHeader(
              userName: user.valueOrNull?.username,
              photo: ref.watch(profilePhotoProvider).valueOrNull,
              onOpenProfile: _navigateToProfile,
              actions: [
                if (user.valueOrNull?.isFarmer ?? false) const AssistantButton(),
                if (selected == StartTab.market && user.hasValue)
                  const MarketNoticeButton(),
              ],
            ),
            Expanded(
              child: user.hasValue
                  ? _screenOf(selected)
                  : const Center(child: CircularProgressIndicator()),
            ),
          ],
        ),
      ),
      // A bar needs at least two tabs
      bottomNavigationBar: tabs.length < 2
          ? null
          : BottomNavigationBar(
              // The default for more than three tabs hides the labels
              type: BottomNavigationBarType.fixed,
              currentIndex: tabs.indexOf(selected),
              backgroundColor: scaffoldBg,
              selectedItemColor: accent,
              unselectedItemColor: secondaryText,
              // Five labels have to fit next to each other
              selectedFontSize: 12,
              unselectedFontSize: 11,
              onTap: (index) => setState(() => _selected = tabs[index]),
              items: [
                for (final tab in tabs)
                  BottomNavigationBarItem(
                      icon: Icon(_iconOf(tab)),
                      label: tab.shortLabel(context.texts)),
              ],
            ),
    );
  }
}
