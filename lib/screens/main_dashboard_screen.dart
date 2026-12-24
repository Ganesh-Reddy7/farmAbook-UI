import 'package:farmabook/screens/userProfile/profile_screen.dart';
import 'package:farmabook/core/widgets/app_header.dart';
import 'package:farmabook/features/cultivation/widgets/year_button.dart';
import 'package:flutter/material.dart';
import '../models/user.dart';
import 'package:farmabook/core/session/session_manager.dart';
import '../utils/slide_route.dart';
import 'dashboard_screen.dart';
import 'package:farmabook/features/loan/screens/loan_management_screen.dart';
import 'package:farmabook/features/tractor/screens/tractor_screen.dart';

class MainDashboardScreen extends StatefulWidget {
  final VoidCallback onToggleTheme;
  const MainDashboardScreen({required this.onToggleTheme, Key? key})
    : super(key: key);

  @override
  State<MainDashboardScreen> createState() => _MainDashboardScreenState();
}

class _MainDashboardScreenState extends State<MainDashboardScreen> {
  int _selectedIndex = 0;
  User? _user;
  List<Widget> _screens = [];

  @override
  void initState() {
    super.initState();
    _loadUser();
  }

  void _loadUser() async {
    User? user = await SessionManager.getUser();
    if (!mounted) return;
    setState(() {
      _user = user;
      _screens = [
        const DashboardScreen(),
        const LoanManagementScreen(),
        const TractorScreen(),
      ];
    });
  }

  void _onTabSelected(int index) {
    setState(() => _selectedIndex = index);
  }

  void _navigateToProfile() {
    if (_user == null) return;

    Navigator.of(context).push(
      SlideFromRightRoute(
        page: ProfileScreen(user: _user, onToggleTheme: widget.onToggleTheme),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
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
              userName: _user?.username,
              onToggleTheme: widget.onToggleTheme,
              onOpenProfile: _navigateToProfile,
              actions: [if (_selectedIndex == 0) const DashboardYearButton()],
            ),
            Expanded(
              child: _screens.isNotEmpty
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
        items: const [
          BottomNavigationBarItem(
            icon: Icon(Icons.dashboard_rounded),
            label: "Dashboard",
          ),
          BottomNavigationBarItem(
            icon: Icon(Icons.account_balance),
            label: "Loan Management",
          ),
          BottomNavigationBarItem(
            icon: Icon(Icons.agriculture),
            label: "Tractor",
          ),
        ],
      ),
    );
  }
}
