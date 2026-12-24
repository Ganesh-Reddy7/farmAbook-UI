import 'package:farmabook/core/app_info.dart';
import 'package:farmabook/core/session/current_user.dart';
import 'package:farmabook/core/session/session_manager.dart';
import 'package:farmabook/core/settings/app_settings.dart';
import 'package:farmabook/core/utils/formatters.dart';
import 'package:farmabook/core/widgets/feedback_widgets.dart';
import 'package:farmabook/core/widgets/form_widgets.dart';
import 'package:farmabook/core/widgets/surface_card.dart';
import 'package:farmabook/features/auth/screens/login_screen.dart';
import 'package:farmabook/features/land/providers/parcel_providers.dart';
import 'package:farmabook/features/land/screens/parcels_screen.dart';
import 'package:farmabook/features/loan/providers/interest_calculator_provider.dart';
import 'package:farmabook/features/loan/screens/interest_calculator_screen.dart';
import 'package:farmabook/features/tractor/screens/client_list.dart';
import 'package:farmabook/models/user.dart';
import 'package:farmabook/utils/slide_route.dart';
import 'package:farmabook/widgets/common_bottom_sheet_selector.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../models/farmer_profile.dart';
import '../providers/profile_providers.dart';
import '../widgets/overview_card.dart';
import '../widgets/profile_tiles.dart';
import '../widgets/theme_picker.dart';
import 'about_screen.dart';
import 'change_password_screen.dart';
import 'edit_profile_screen.dart';
import 'help_screen.dart';
import 'personal_details_screen.dart';
import 'reports_screen.dart';

/// Account, reports, settings and help of the signed-in user.
class ProfileScreen extends ConsumerWidget {
  const ProfileScreen({super.key});

  Future<void> _logout(BuildContext context, WidgetRef ref) async {
    final sure = await confirm(
      context,
      title: 'Log out?',
      message: 'Your records stay saved. You can log in again at any time.',
      confirmLabel: 'Log out',
    );
    if (!sure || !context.mounted) return;
    // Everything else is dropped with its screens
    ref.invalidate(interestCalculatorProvider);
    await SessionManager.clear();
    if (!context.mounted) return;
    Navigator.of(context).pushAndRemoveUntil(
        MaterialPageRoute(builder: (_) => const LoginScreen()), (_) => false);
  }

  Future<void> _chooseStartTab(BuildContext context, WidgetRef ref) async {
    final colors = appColorsOf(context);
    final picked = await CommonBottomSheetSelector.show<StartTab>(
      context: context,
      title: 'Open the app on',
      items: StartTab.values,
      displayText: (tab) => tab.label,
      backgroundColor: colors.card,
      textColor: colors.primaryText,
      selected: ref.read(appSettingsProvider).startTab,
    );
    if (picked != null && context.mounted) {
      ref.read(appSettingsProvider.notifier).setStartTab(picked);
    }
  }

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final user = ref.watch(currentUserProvider).valueOrNull;
    if (user == null) {
      return const ProfilePage(title: 'Profile', child: SizedBox.shrink());
    }
    final farmer = user.isFarmer;
    void open(Widget page) =>
        Navigator.of(context).push(SlideFromRightRoute(page: page));
    return ProfilePage(
      title: 'Profile',
      child: RefreshIndicator(
        onRefresh: () async {
          if (!farmer) return;
          refreshStatements(ref);
          ref.invalidate(parcelsProvider);
          ref.invalidate(farmerProfileProvider);
          // The cards show their own errors
          await ref
              .read(farmerProfileProvider.future)
              .then<void>((_) {}, onError: (_) {});
        },
        child: ListView(
          physics: const AlwaysScrollableScrollPhysics(),
          padding: const EdgeInsets.fromLTRB(16, 4, 16, 24),
          children: [
            _UserHeader(
                user: user, onTap: () => open(const PersonalDetailsScreen())),
            if (farmer) ...[
              _CompletionCard(
                  profile: ref.watch(farmerProfileProvider).valueOrNull,
                  onTap: (profile) =>
                      open(EditProfileScreen(user: user, profile: profile))),
              OverviewCard(onOpenReports: () => open(const ReportsScreen())),
              TileGroup(title: 'Reports and records', children: [
                ProfileTile(
                  icon: Icons.bar_chart_rounded,
                  title: 'Reports',
                  subtitle: 'Yearly statement to view and share',
                  onTap: () => open(const ReportsScreen()),
                ),
                ProfileTile(
                  icon: Icons.landscape_outlined,
                  title: 'My land',
                  subtitle: _landText(ref),
                  onTap: () => open(const ParcelsScreen()),
                ),
                ProfileTile(
                  icon: Icons.people_outline,
                  title: 'Tractor clients',
                  subtitle: 'Work done and money due',
                  onTap: () => open(const ViewClientsPage()),
                ),
                ProfileTile(
                  icon: Icons.calculate_outlined,
                  title: 'Interest calculator',
                  onTap: () => open(const InterestCalculatorScreen()),
                ),
              ]),
            ],
            TileGroup(title: 'Account and security', children: [
              ProfileTile(
                icon: Icons.person_outline,
                title: 'Personal details',
                subtitle:
                    farmer ? 'Name, email, address and farm' : 'Name and email',
                onTap: () => open(const PersonalDetailsScreen()),
              ),
              ProfileTile(
                icon: Icons.lock_outline,
                title: 'Change password',
                onTap: () => open(const ChangePasswordScreen()),
              ),
            ]),
            TileGroup(title: 'Settings', children: [
              const ThemePicker(),
              ProfileTile(
                icon: Icons.home_outlined,
                title: 'Open the app on',
                value: ref.watch(appSettingsProvider).startTab.label,
                onTap: () => _chooseStartTab(context, ref),
              ),
            ]),
            TileGroup(title: 'Help', children: [
              ProfileTile(
                icon: Icons.help_outline,
                title: 'How FarmAbook works',
                onTap: () => open(const HelpScreen()),
              ),
              ProfileTile(
                icon: Icons.info_outline,
                title: 'About',
                value: 'Version $appVersion',
                onTap: () => open(const AboutScreen()),
              ),
            ]),
            TileGroup(children: [
              ProfileTile(
                icon: Icons.logout,
                title: 'Log out',
                color: Colors.redAccent,
                onTap: () => _logout(context, ref),
              ),
            ]),
          ],
        ),
      ),
    );
  }

  /// "3 parcels, 5.25 acres"
  String _landText(WidgetRef ref) {
    final parcels = ref.watch(parcelsProvider).valueOrNull;
    if (parcels == null || parcels.isEmpty) return 'Your parcels of land';
    final acres =
        parcels.fold<double>(0, (sum, p) => sum + (p.areaInAcres ?? 0));
    final count = parcels.length;
    return '$count ${count == 1 ? 'parcel' : 'parcels'}, '
        '${formatNumber(acres)} acres';
  }
}

class _UserHeader extends StatelessWidget {
  const _UserHeader({required this.user, required this.onTap});

  final User user;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final colors = appColorsOf(context);
    final small = TextStyle(fontSize: 14, color: colors.secondaryText);
    return Semantics(
      button: true,
      child: InkWell(
        onTap: onTap,
        borderRadius: BorderRadius.circular(16),
        child: Padding(
          padding: const EdgeInsets.fromLTRB(4, 8, 4, 20),
          child: Row(children: [
            InitialsAvatar(name: user.username),
            const SizedBox(width: 14),
            Expanded(
              child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(user.username,
                        maxLines: 2,
                        overflow: TextOverflow.ellipsis,
                        style: TextStyle(
                            fontSize: 20,
                            fontWeight: FontWeight.w700,
                            color: colors.primaryText)),
                    const SizedBox(height: 3),
                    Text(user.phone, style: small),
                    if (user.email.isNotEmpty)
                      Text(user.email,
                          overflow: TextOverflow.ellipsis, style: small),
                  ]),
            ),
            Icon(Icons.chevron_right, color: colors.secondaryText),
          ]),
        ),
      ),
    );
  }
}

/// Shown until every farmer detail is filled in.
class _CompletionCard extends StatelessWidget {
  const _CompletionCard({required this.profile, required this.onTap});

  final FarmerProfile? profile;
  final ValueChanged<FarmerProfile> onTap;

  @override
  Widget build(BuildContext context) {
    final profile = this.profile;
    if (profile == null || profile.complete) return const SizedBox.shrink();
    final colors = appColorsOf(context);
    final missing = profile.missing;
    return SurfaceCard(
      gap: 16,
      tint: Colors.orange,
      onTap: () => onTap(profile),
      child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
        Row(children: [
          Expanded(
            child: Text('Complete your profile',
                style: TextStyle(
                    fontSize: 15,
                    fontWeight: FontWeight.w600,
                    color: colors.primaryText)),
          ),
          Text('${profile.completion}%',
              style: TextStyle(
                  fontSize: 14,
                  fontWeight: FontWeight.w600,
                  color: colors.primaryText)),
        ]),
        const SizedBox(height: 10),
        ClipRRect(
          borderRadius: BorderRadius.circular(4),
          child: LinearProgressIndicator(
            value: profile.completion / 100,
            minHeight: 6,
            color: Colors.orange,
            backgroundColor: colors.border,
          ),
        ),
        if (missing.isNotEmpty) ...[
          const SizedBox(height: 8),
          Text('Add your ${missing.join(', ')}',
              style: TextStyle(fontSize: 13, color: colors.secondaryText)),
        ],
      ]),
    );
  }
}
