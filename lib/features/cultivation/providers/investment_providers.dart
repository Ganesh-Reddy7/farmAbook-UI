import 'package:farmabook/core/settings/app_settings.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../data/investment_service.dart';
import '../models/investment.dart';

final investmentServiceProvider = Provider((ref) {
  ref.watch(languageProvider); // crop names
  return InvestmentService();
});

/// Investments dated in one year (April to March).
final investmentsProvider = FutureProvider.autoDispose
    .family<List<Investment>, int>(
        (ref, year) => ref.watch(investmentServiceProvider).getForYear(year));
