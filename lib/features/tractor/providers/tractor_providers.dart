import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:farmabook/features/tractor/data/tractor_repository.dart';
import '../models/tractor_yearly_stats.dart';

final tractorRepositoryProvider = Provider((ref) => TractorRepository());

final tractorStatsProvider = FutureProvider.family<TractorYearlyStats, int>((ref, year) {
  final repo = ref.watch(tractorRepositoryProvider);
  return repo.fetchYearlyStats(year: year);
});
