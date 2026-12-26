import 'dart:convert';
import 'dart:typed_data';

import 'package:farmabook/core/network/api_client.dart';

import '../models/market_admin.dart';
import '../models/market_order.dart';
import '../models/market_page.dart';

/// Decisions only an admin can take. Errors are thrown as ApiException.
class MarketAdminService {
  const MarketAdminService({this.api = const ApiClient()});

  final ApiClient api;

  static const _path = '/market/admin';

  Future<List<T>> _list<T>(
      String path, T Function(Map<String, dynamic>) item) async {
    final List data = await api.get('$_path/$path');
    return [for (final e in data) item(e)];
  }

  Future<AdminOverview> getOverview() async =>
      AdminOverview.fromJson(await api.get('$_path/overview'));

  Future<List<VerificationRequest>> getVerifications() =>
      _list('verifications', VerificationRequest.fromJson);

  Future<void> approve(String userId) =>
      api.post('$_path/verifications/$userId/approve');

  Future<void> reject(String userId, String note) =>
      api.post('$_path/verifications/$userId/reject', body: {'note': note});

  Future<List<MarketPayment>> getPayments() =>
      _list('payments', MarketPayment.fromJson);

  Future<void> confirmPayment(String id) =>
      api.post('$_path/payments/$id/confirm');

  Future<void> rejectPayment(String id, String note) =>
      api.post('$_path/payments/$id/reject', body: {'note': note});

  Future<List<MarketPayout>> getPayouts() =>
      _list('payouts', MarketPayout.fromJson);

  Future<void> markPaid(String id, String reference) =>
      api.post('$_path/payouts/$id/paid', body: {'reference': reference});

  Future<List<Dispute>> getDisputes() => _list('disputes', Dispute.fromJson);

  Future<void> resolve(String orderId, double refund, String resolution) =>
      api.post('$_path/disputes/$orderId/resolve',
          body: {'refundAmount': refund, 'resolution': resolution});

  Future<List<InspectionRequest>> getInspections() =>
      _list('inspections', InspectionRequest.fromJson);

  /// Newest first. Inspectors get their own, admins all.
  Future<MarketPage<Inspection>> getFinishedInspections(
          int page, bool? passed) async =>
      MarketPage.fromJson(
          await api.get('$_path/inspections/done', query: {
            'page': page,
            if (passed != null) 'passed': passed,
          }),
          Inspection.fromJson);

  Future<void> saveInspection(String listingId,
          {required bool passed, required String note, Uint8List? photo}) =>
      api.post('$_path/inspections/$listingId', body: {
        'passed': passed,
        'note': note,
        'image': photo == null ? null : base64Encode(photo),
      });

  Future<OrderDetail> getOrder(String id) async =>
      OrderDetail.fromJson(await api.get('$_path/orders/$id'));
}
