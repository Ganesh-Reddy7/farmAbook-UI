import 'package:farmabook/core/l10n/texts.dart';
import 'package:farmabook/core/security/device_auth.dart';
import 'package:farmabook/core/settings/app_settings.dart';
import 'package:farmabook/core/widgets/app_logo.dart';
import 'package:farmabook/core/widgets/form_widgets.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../providers/sign_out.dart';

/// Covers the whole app until the user confirms with fingerprint or phone PIN.
/// Asks when the app starts and after [allowedAway] in the background.
class AppLockGate extends ConsumerStatefulWidget {
  const AppLockGate({
    super.key,
    required this.child,
    required this.onSignedOut,
    this.allowedAway = const Duration(minutes: 1),
  });

  final Widget child;
  final VoidCallback onSignedOut;

  /// Long enough to pick a photo or share a report without being asked.
  final Duration allowedAway;

  @override
  ConsumerState<AppLockGate> createState() => _AppLockGateState();
}

class _AppLockGateState extends ConsumerState<AppLockGate>
    with WidgetsBindingObserver {
  late bool _locked = ref.read(appSettingsProvider).appLock;
  bool _active = true;
  bool _asking = false;
  DateTime? _leftAt;
  String? _problem;

  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addObserver(this);
    if (_locked) WidgetsBinding.instance.addPostFrameCallback((_) => _ask());
  }

  @override
  void dispose() {
    WidgetsBinding.instance.removeObserver(this);
    super.dispose();
  }

  @override
  void didChangeAppLifecycleState(AppLifecycleState state) {
    setState(() => _active = state == AppLifecycleState.resumed);
    // The phone's own PIN page also sends the app to the background
    if (_asking) return;
    if (!_active) {
      if (state != AppLifecycleState.inactive) _leftAt ??= DateTime.now();
      return;
    }
    final leftAt = _leftAt;
    _leftAt = null;
    if (leftAt == null || !ref.read(appSettingsProvider).appLock) return;
    if (DateTime.now().difference(leftAt) >= widget.allowedAway) {
      setState(() => _locked = true);
      _ask();
    }
  }

  Future<void> _ask() async {
    if (_asking || !mounted) return;
    _asking = true;
    final result =
        await ref.read(deviceAuthProvider).ask(context.texts.unlockApp);
    _asking = false;
    if (!mounted) return;
    setState(() {
      _locked = result != DeviceAuthResult.confirmed;
      _problem = result == DeviceAuthResult.unavailable
          ? context.texts.noScreenLock
          : null;
    });
  }

  Future<void> _signOut() async {
    await signOut(ref);
    if (!mounted) return;
    setState(() => _locked = false);
    widget.onSignedOut();
  }

  @override
  Widget build(BuildContext context) {
    final enabled =
        ref.watch(appSettingsProvider.select((settings) => settings.appLock));
    final locked = enabled && _locked;
    // Also hides the app in the phone's list of open apps
    final covered = locked || (enabled && !_active);
    return Stack(children: [
      // Kept in place, so the user returns to the same screen
      Offstage(
        offstage: covered,
        child: ExcludeFocus(excluding: covered, child: widget.child),
      ),
      if (covered) Positioned.fill(child: _cover(locked)),
    ]);
  }

  Widget _cover(bool locked) {
    final colors = appColorsOf(context);
    return Material(
      color: colors.card,
      child: SafeArea(
        child: Center(
          child: SingleChildScrollView(
            padding: const EdgeInsets.all(32),
            child: Column(children: [
              const AppLogo(size: 72),
              if (locked) ...[
                const SizedBox(height: 16),
                Text(context.texts.appLocked,
                    style: TextStyle(
                        fontSize: 20,
                        fontWeight: FontWeight.w600,
                        color: colors.primaryText)),
                if (_problem != null) ...[
                  const SizedBox(height: 8),
                  Text(_problem!,
                      textAlign: TextAlign.center,
                      style:
                          TextStyle(fontSize: 14, color: colors.secondaryText)),
                ],
                const SizedBox(height: 28),
                AppSaveButton(label: context.texts.unlock, saving: false, onPressed: _ask),
                const SizedBox(height: 8),
                TextButton(
                  onPressed: _signOut,
                  child: Text(context.texts.logOut,
                      style: TextStyle(color: colors.secondaryText)),
                ),
              ],
            ]),
          ),
        ),
      ),
    );
  }
}
