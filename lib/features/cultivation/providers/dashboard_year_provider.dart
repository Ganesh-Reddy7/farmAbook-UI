import 'package:farmabook/core/utils/financial_year.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

/// The year (April to March) shown by all dashboard tabs.
final dashboardYearProvider = StateProvider.autoDispose<int>(
    (ref) => financialYearOf(DateTime.now()));
