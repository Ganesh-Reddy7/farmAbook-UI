import 'package:farmabook/core/network/api_client.dart';

import '../models/profit_report.dart';

/// Profit reports. The backend finds the farmer from the login token. Errors
/// are thrown as ApiException.
class ReportService {
  ReportService({this.api = const ApiClient()});

  final ApiClient api;

  /// One report per year, oldest first, including years without entries.
  Future<List<YearReport>> getOverview(int startYear, int endYear) async {
    final List data = await api.get('/cultivation-reports/overview',
            query: {'startYear': startYear, 'endYear': endYear}) ??
        [];
    return data.map((e) => YearReport.fromJson(e)).toList();
  }

  /// All years together when [year] is null.
  Future<CropProfitReport> getCropProfits(int? year) async =>
      CropProfitReport.fromJson(await api.get('/cultivation-reports/crops',
          query: year == null ? null : {'year': year}));
}
