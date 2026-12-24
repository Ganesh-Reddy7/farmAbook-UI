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
import 'package:farmabook/features/loan/screens/loan_management_screen.dart';
import 'package:farmabook/features/tractor/screens/tractor_screen.dart';

class MainDashboardScreen extends ConsumerStatefulWidget {
  const MainDashboardScreen({super.key});

  @override
  ConsumerState<MainDashboardScreen> createState() =>
      _MainDashboardScreenState();
}

class _MainDashboardScreenState extends ConsumerState<MainDashboardScreen> {
  static const _screens = [
    DashboardScreen(),
    LoanManagementScreen(),
    TractorScreen(),
  ];

  late int _selectedIndex = ref.read(appSettingsProvider).startTab.index;

  void _onTabSelected(int index) {
    setState(() => _selectedIndex = index);
  }

  void _navigateToProfile() {
    if (ref.read(currentUserProvider).valueOrNull == null) return;
    Navigator.of(context).push(SlideFromRightRoute(page: const ProfileScreen()));
  }

  @override
  Widget build(BuildContext context) {
    final user = ref.watch(currentUserProvider);
    // Keeps the reminders up to date while the app is open
    ref.listen(reminderSyncProvider, (_, __) {});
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
            ),
            Expanded(
              child: user.hasValue
                  ? _screens[_selectedIndex]
                  : const Center(child: CircularProgressIndicator()),
            ),
          ],
        ),
      ),
      bottomNavigationBar: BottomNavigationBar(
        currentIndex: _selectedIndex,
        backgroundColor: scaffoldBg,
        selectedItemColor: accent,
        unselectedItemColor: secondaryText,
        onTap: _onTabSelected,
        items: [
          BottomNavigationBarItem(
            icon: const Icon(Icons.dashboard_rounded),
            label: context.texts.tabDashboard,
          ),
          BottomNavigationBarItem(
            icon: const Icon(Icons.account_balance),
            label: context.texts.tabLoans,
          ),
          BottomNavigationBarItem(
            icon: const Icon(Icons.agriculture),
            label: context.texts.tabTractor,
          ),
        ],
      ),
    );
  }
}
