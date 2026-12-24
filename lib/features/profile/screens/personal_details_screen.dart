import 'package:farmabook/core/network/api_error_text.dart';
import 'package:farmabook/core/session/current_user.dart';
import 'package:farmabook/core/utils/formatters.dart';
import 'package:farmabook/core/widgets/feedback_widgets.dart';
import 'package:farmabook/core/widgets/form_widgets.dart';
import 'package:farmabook/utils/slide_route.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../providers/profile_providers.dart';
import '../widgets/photo_editor.dart';
import '../widgets/profile_tiles.dart';
import 'edit_profile_screen.dart';

class PersonalDetailsScreen extends ConsumerWidget {
  const PersonalDetailsScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final colors = appColorsOf(context);
    final user = ref.watch(currentUserProvider).valueOrNull;
    if (user == null) {
      return const ProfilePage(
          title: 'Personal details', child: SizedBox.shrink());
    }
    final details = user.isFarmer ? ref.watch(farmerProfileProvider) : null;
    final profile = details?.valueOrNull;
    // Editing needs the saved details, so it waits for them
    final canEdit = details == null || profile != null;
    final farmSize = profile?.farmSizeAcres;
    return ProfilePage(
      title: 'Personal details',
      actions: [
        if (canEdit)
          TextButton(
            onPressed: () => Navigator.of(context).push(SlideFromRightRoute(
                page: EditProfileScreen(user: user, profile: profile))),
            child: Text('Edit',
                style: TextStyle(
                    fontSize: 15,
                    fontWeight: FontWeight.w600,
                    color: colors.accent)),
          ),
        const SizedBox(width: 8),
      ],
      child: ListView(
        padding: const EdgeInsets.fromLTRB(16, 8, 16, 24),
        children: [
          PhotoEditor(name: user.username),
          const SizedBox(height: 8),
          TileGroup(title: 'Account', children: [
            _Detail('Name', user.username),
            _Detail('Mobile number', user.phone),
            _Detail('Email', user.email),
          ]),
          if (details != null)
            if (profile != null)
              TileGroup(title: 'Farmer details', children: [
                _Detail(
                    'Date of birth',
                    profile.dateOfBirth == null
                        ? null
                        : formatDate(profile.dateOfBirth!)),
                _Detail('Gender', profile.gender?.label),
                _Detail('Aadhaar number', profile.maskedAadhaar),
                _Detail('Farm size',
                    farmSize == null ? null : '${formatNumber(farmSize)} acres'),
                _Detail('Address', profile.address),
                _Detail('Pincode', profile.pincode),
              ])
            else if (details.hasError && !details.isLoading)
              StateMessage(
                icon: Icons.cloud_off_outlined,
                message: apiErrorText(details.error!),
                actionLabel: 'Try again',
                onAction: () => ref.invalidate(farmerProfileProvider),
              )
            else
              const Padding(
                padding: EdgeInsets.all(40),
                child: Center(child: CircularProgressIndicator()),
              ),
        ],
      ),
    );
  }
}

class _Detail extends StatelessWidget {
  const _Detail(this.label, this.value);

  final String label;
  final String? value;

  @override
  Widget build(BuildContext context) {
    final colors = appColorsOf(context);
    final value = this.value ?? '';
    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 14),
      child: Row(crossAxisAlignment: CrossAxisAlignment.start, children: [
        Expanded(
          flex: 2,
          child: Text(label,
              style: TextStyle(fontSize: 14, color: colors.secondaryText)),
        ),
        const SizedBox(width: 12),
        Expanded(
          flex: 3,
          child: Text(value.isEmpty ? 'Not added' : value,
              textAlign: TextAlign.end,
              style: TextStyle(
                  fontSize: 14,
                  fontWeight: FontWeight.w500,
                  color: value.isEmpty
                      ? colors.secondaryText
                      : colors.primaryText)),
        ),
      ]),
    );
  }
}
