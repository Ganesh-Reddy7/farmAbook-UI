import 'dart:typed_data';

import 'package:farmabook/core/l10n/texts.dart';
import 'package:farmabook/core/app_info.dart';
import 'package:farmabook/core/session/current_user.dart';
import 'package:farmabook/core/notifications/reminder_service.dart';
import 'package:farmabook/core/security/device_auth.dart';
import 'package:farmabook/core/settings/app_settings.dart';
import 'package:farmabook/core/utils/formatters.dart';
import 'package:farmabook/core/widgets/feedback_widgets.dart';
import 'package:farmabook/core/widgets/form_widgets.dart';
import 'package:farmabook/core/widgets/language_picker.dart';
import 'package:farmabook/core/widgets/surface_card.dart';
import 'package:farmabook/features/auth/screens/login_screen.dart';
import 'package:farmabook/features/land/providers/parcel_providers.dart';
import 'package:farmabook/features/land/screens/parcels_screen.dart';
import 'package:farmabook/features/market/screens/inspections_screen.dart';
import 'package:farmabook/features/market/screens/market_admin_screen.dart';
import 'package:farmabook/features/market/screens/market_profile_screen.dart';
import 'package:farmabook/features/loan/screens/interest_calculator_screen.dart';
import 'package:farmabook/features/tractor/screens/client_list.dart';
import 'package:farmabook/models/user.dart';
import 'package:farmabook/utils/slide_route.dart';
import 'package:farmabook/widgets/common_bottom_sheet_selector.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../models/farmer_profile.dart';
import '../providers/profile_providers.dart';
import '../providers/sign_out.dart';
import '../widgets/overview_card.dart';
import '../widgets/profile_tiles.dart';
import '../widgets/theme_picker.dart';
import 'about_screen.dart';
import 'change_password_screen.dart';
import 'close_account_screen.dart';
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
      title: context.texts.logOutTitle,
      message: context.texts.logOutText,
      confirmLabel: context.texts.logOut,
    );
    if (!sure || !context.mounted) return;
    await signOut(ref);
    if (!context.mounted) return;
    Navigator.of(context).pushAndRemoveUntil(
        MaterialPageRoute(builder: (_) => const LoginScreen()), (_) => false);
  }

  /// Both turning the lock on and off need the fingerprint or PIN.
  Future<void> _setAppLock(BuildContext context, WidgetRef ref, bool on) async {
    final result = await ref
        .read(deviceAuthProvider)
        .ask(on ? context.texts.lockTurnOn : context.texts.lockTurnOff);
    if (!context.mounted) return;
    switch (result) {
      case DeviceAuthResult.confirmed:
        ref.read(appSettingsProvider.notifier).setAppLock(on);
      case DeviceAuthResult.unavailable:
        showMessage(context, context.texts.setScreenLock);
      case DeviceAuthResult.refused:
        break;
    }
  }

  Future<void> _setReminders(BuildContext context, WidgetRef ref,
      {bool? loans, bool? jobs}) async {
    final service = ref.read(reminderServiceProvider);
    final notifier = ref.read(appSettingsProvider.notifier);
    try {
      if ((loans ?? jobs)! && !await service.requestPermission()) {
        if (context.mounted) {
          showMessage(context,
              context.texts.allowNotifications);
        }
        return;
      }
      if (!context.mounted) return;
      notifier.setReminders(loans: loans, jobs: jobs);
      final settings = ref.read(appSettingsProvider);
      if (!settings.loanReminders && !settings.jobReminders) {
        await service.replaceAll(const []);
      }
    } on Exception {
      if (context.mounted) showMessage(context, context.texts.remindersFailed);
    }
  }

  Future<void> _chooseStartTab(
      BuildContext context, WidgetRef ref, List<StartTab> tabs) async {
    final colors = appColorsOf(context);
    final chosen = ref.read(appSettingsProvider).startTab;
    final picked = await CommonBottomSheetSelector.show<StartTab>(
      context: context,
      title: context.texts.openAppOn,
      items: tabs,
      displayText: (tab) => tab.label(context.texts),
      backgroundColor: colors.card,
      textColor: colors.primaryText,
      selected: tabs.contains(chosen) ? chosen : tabs.first,
    );
    if (picked != null && context.mounted) {
      ref.read(appSettingsProvider.notifier).setStartTab(picked);
    }
  }

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final user = ref.watch(currentUserProvider).valueOrNull;
    if (user == null) {
      return ProfilePage(title: context.texts.profile, child: SizedBox.shrink());
    }
    final farmer = user.isFarmer;
    final settings = ref.watch(appSettingsProvider);
    final tabs = StartTab.forUser(
        farmer: farmer, onlyInspector: user.isOnlyInspector);
    final startTab =
        tabs.contains(settings.startTab) ? settings.startTab : tabs.first;
    void open(Widget page) =>
        Navigator.of(context).push(SlideFromRightRoute(page: page));
    return ProfilePage(
      title: context.texts.profile,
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
                user: user,
                photo: ref.watch(profilePhotoProvider).valueOrNull,
                onTap: () => open(const PersonalDetailsScreen())),
            if (farmer) ...[
              _CompletionCard(
                  profile: ref.watch(farmerProfileProvider).valueOrNull,
                  onTap: (profile) =>
                      open(EditProfileScreen(user: user, profile: profile))),
              OverviewCard(onOpenReports: () => open(const ReportsScreen())),
              TileGroup(title: context.texts.reportsAndRecords, children: [
                ProfileTile(
                  icon: Icons.bar_chart_rounded,
                  title: context.texts.reports,
                  subtitle: context.texts.reportsHint,
                  onTap: () => open(const ReportsScreen()),
                ),
                ProfileTile(
                  icon: Icons.landscape_outlined,
                  title: context.texts.myLand,
                  subtitle: _landText(context, ref),
                  onTap: () => open(const ParcelsScreen()),
                ),
                ProfileTile(
                  icon: Icons.people_outline,
                  title: context.texts.tractorClients,
                  subtitle: context.texts.tractorClientsHint,
                  onTap: () => open(const ViewClientsPage()),
                ),
                ProfileTile(
                  icon: Icons.calculate_outlined,
                  title: context.texts.interestCalculator,
                  onTap: () => open(const InterestCalculatorScreen()),
                ),
              ]),
            ],
            TileGroup(title: context.texts.tabMarket, children: [
              if (!user.isOnlyInspector)
                ProfileTile(
                  icon: Icons.storefront,
                  title: context.texts.marketProfile,
                  subtitle: context.texts.marketVerification,
                  onTap: () => open(const MarketProfileScreen()),
                ),
              // Admins have them in the market administration
              if (user.isInspector && !user.isAdmin)
                ProfileTile(
                  icon: Icons.fact_check_outlined,
                  title: context.texts.inspectorTab,
                  onTap: () => open(const InspectionQueue()),
                ),
              if (user.isAdmin)
                ProfileTile(
                  icon: Icons.admin_panel_settings_outlined,
                  title: context.texts.adminMarket,
                  onTap: () => open(const MarketAdminScreen()),
                ),
            ]),
            TileGroup(title: context.texts.accountAndSecurity, children: [
              ProfileTile(
                icon: Icons.person_outline,
                title: context.texts.personalDetails,
                subtitle:
                    farmer ? context.texts.personalDetailsFarmer : context.texts.personalDetailsOther,
                onTap: () => open(const PersonalDetailsScreen()),
              ),
              ProfileTile(
                icon: Icons.lock_outline,
                title: context.texts.changePassword,
                onTap: () => open(const ChangePasswordScreen()),
              ),
              SwitchTile(
                icon: Icons.fingerprint,
                title: context.texts.appLock,
                subtitle: context.texts.appLockHint,
                value: settings.appLock,
                onChanged: (on) => _setAppLock(context, ref, on),
              ),
            ]),
            if (farmer)
              TileGroup(title: context.texts.reminders, children: [
                SwitchTile(
                  icon: Icons.account_balance_outlined,
                  title: context.texts.loans,
                  subtitle: context.texts.loanRemindersHint,
                  value: settings.loanReminders,
                  onChanged: (on) => _setReminders(context, ref, loans: on),
                ),
                SwitchTile(
                  icon: Icons.agriculture_outlined,
                  title: context.texts.tractorJobs,
                  subtitle: context.texts.jobRemindersHint,
                  value: settings.jobReminders,
                  onChanged: (on) => _setReminders(context, ref, jobs: on),
                ),
              ]),
            TileGroup(title: context.texts.settings, children: [
              ProfileTile(
                icon: Icons.language,
                title: context.texts.language,
                value: settings.language.nativeName,
                onTap: () {
                  final colors = appColorsOf(context);
                  chooseLanguage(context, ref,
                      backgroundColor: colors.card,
                      textColor: colors.primaryText);
                },
              ),
              const ThemePicker(),
              if (tabs.length > 1)
                ProfileTile(
                  icon: Icons.home_outlined,
                  title: context.texts.openAppOn,
                  value: startTab.label(context.texts),
                  onTap: () => _chooseStartTab(context, ref, tabs),
                ),
            ]),
            TileGroup(title: context.texts.help, children: [
              ProfileTile(
                icon: Icons.help_outline,
                title: context.texts.howAppWorks,
                onTap: () => open(const HelpScreen()),
              ),
              ProfileTile(
                icon: Icons.info_outline,
                title: context.texts.about,
                value: context.texts.versionLabel(appVersion),
                onTap: () => open(const AboutScreen()),
              ),
            ]),
            TileGroup(children: [
              ProfileTile(
                icon: Icons.logout,
                title: context.texts.logOut,
                color: Colors.redAccent,
                onTap: () => _logout(context, ref),
              ),
              ProfileTile(
                icon: Icons.person_off_outlined,
                title: context.texts.closeAccount,
                onTap: () => open(const CloseAccountScreen()),
              ),
            ]),
          ],
        ),
      ),
    );
  }

  /// "3 parcels, 5.25 acres"
  String _landText(BuildContext context, WidgetRef ref) {
    final parcels = ref.watch(parcelsProvider).valueOrNull;
    if (parcels == null || parcels.isEmpty) return context.texts.yourParcels;
    final acres =
        parcels.fold<double>(0, (sum, p) => sum + (p.areaInAcres ?? 0));
    return context.texts.landSummary(parcels.length, formatNumber(acres));
  }
}

class _UserHeader extends StatelessWidget {
  const _UserHeader(
      {required this.user, required this.photo, required this.onTap});

  final User user;
  final Uint8List? photo;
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
            InitialsAvatar(name: user.username, photo: photo),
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
    final missing = profile.missing(context.texts);
    return SurfaceCard(
      gap: 16,
      tint: Colors.orange,
      onTap: () => onTap(profile),
      child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
        Row(children: [
          Expanded(
            child: Text(context.texts.completeProfile,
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
          Text(context.texts.addYour(missing.join(', ')),
              style: TextStyle(fontSize: 13, color: colors.secondaryText)),
        ],
      ]),
    );
  }
}
