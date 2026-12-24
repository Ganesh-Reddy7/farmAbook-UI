import 'dart:typed_data';

import 'package:farmabook/core/utils/financial_year.dart';
import 'package:farmabook/features/cultivation/providers/report_providers.dart';
import 'package:farmabook/features/loan/providers/loan_providers.dart';
import 'package:farmabook/features/tractor/providers/tractor_providers.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../data/profile_service.dart';
import '../models/farmer_profile.dart';
import '../models/year_statement.dart';

final profileServiceProvider = Provider((_) => ProfileService());

final farmerProfileProvider = FutureProvider.autoDispose<FarmerProfile>(
    (ref) => ref.watch(profileServiceProvider).getFarmerProfile());

/// Null without a photo. Also shown in the header of the main tabs.
final profilePhotoProvider = FutureProvider.autoDispose<Uint8List?>(
    (ref) => ref.watch(profileServiceProvider).getPhoto());

/// Built from the same providers as the three main tabs, so the totals agree.
final yearStatementProvider =
    FutureProvider.autoDispose.family<YearStatement, int>((ref, year) async {
  final farm = ref.watch(yearReportsProvider.future);
  final tractor = ref.watch(tractorStatsProvider(year).future);
  final loans = ref.watch(loansProvider.future);
  // Passes on the first error as it is, so the screen can show its message
  await Future.wait<Object>([farm, tractor, loans]);
  return YearStatement(
    year: year,
    farm: (await farm)[year],
    tractor: await tractor,
    loans: await loans,
  );
});

int currentFinancialYear() => financialYearOf(DateTime.now());

/// Loads the totals again, for "Try again" and pull to refresh.
void refreshStatements(WidgetRef ref) {
  ref.invalidate(yearReportsProvider);
  ref.invalidate(cropProfitsProvider);
  ref.invalidate(loansProvider);
  refreshTractor(ref);
  ref.invalidate(yearStatementProvider);
}
