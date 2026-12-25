import 'dart:convert';
import 'dart:typed_data';

import 'package:farmabook/core/network/api_client.dart';
import 'package:farmabook/core/network/json_enum.dart';

import '../models/listing.dart';
import '../models/market_enums.dart';
import '../models/market_notice.dart';
import '../models/market_order.dart';
import '../models/market_page.dart';
import '../models/market_profile.dart';
import '../models/offer.dart';
import '../models/region.dart';

typedef Json = Map<String, dynamic>;

/// Buying and selling crops. Errors are thrown as ApiException.
class MarketService {
  const MarketService({this.api = const ApiClient()});

  final ApiClient api;

  Future<MarketPage<T>> _page<T>(
          String path, Json query, T Function(Json) item) async =>
      MarketPage.fromJson(await api.get('/market/$path', query: query), item);

  // Profile and notifications

  Future<MarketSummary> getSummary() async =>
      MarketSummary.fromJson(await api.get('/market/summary'));

  Future<MarketProfile> getProfile() async =>
      MarketProfile.fromJson(await api.get('/market/profile'));

  Future<void> saveProfile({
    required String name,
    BuyerType? buyerType,
    required String address,
    required String districtId,
    required String upiId,
  }) =>
      api.put('/market/profile', body: {
        'displayName': name,
        'buyerType': buyerType?.json,
        'address': address,
        'districtId': districtId,
        'upiId': upiId,
      });

  Future<void> sendDocument(VerificationDocument type, Uint8List image) =>
      api.post('/market/profile/verification',
          body: {'documentType': type.json, 'image': base64Encode(image)});

  Future<MarketPage<MarketNotice>> getNotices(int page) =>
      _page('notifications', {'page': page}, MarketNotice.fromJson);

  Future<void> markNoticesRead() => api.post('/market/notifications/read');

  // Listings

  Future<List<CropAvailability>> getAvailability(Region region) async {
    final List data =
        await api.get('/market/availability', query: region.toQuery());
    return data.map((e) => CropAvailability.fromJson(e)).toList();
  }

  Future<PriceSuggestion> suggestPrice(String cropId, {String? stateId}) async =>
      PriceSuggestion.fromJson(await api.get('/market/price-suggestion', query: {
        'cropId': cropId,
        if (stateId != null) 'stateId': stateId,
      }));

  Future<MarketPage<Listing>> search(Json query, int page) =>
      _page('listings', {...query, 'page': page}, Listing.fromJson);

  Future<MarketPage<Listing>> getMyListings(int page) =>
      _page('listings/mine', {'page': page}, Listing.fromJson);

  Future<ListingDetail> getListing(String id) async =>
      ListingDetail.fromJson(await api.get('/market/listings/$id'));

  /// Adds a listing, or changes the one with [id].
  Future<Listing> saveListing(Json body, {String? id}) async =>
      Listing.fromJson(id == null
          ? await api.post('/market/listings', body: body)
          : await api.put('/market/listings/$id', body: body));

  Future<void> setListingStatus(String id, ListingStatus status) =>
      api.patch('/market/listings/$id/status', body: {'status': status.json});

  Future<void> requestInspection(String id) =>
      api.post('/market/listings/$id/inspection');

  Future<void> addFile(String id, ListingFileKind kind, Uint8List image) =>
      api.post('/market/listings/$id/files',
          body: {'kind': kind.json, 'image': base64Encode(image)});

  Future<void> deleteFile(String id, String fileId) =>
      api.delete('/market/listings/$id/files/$fileId');

  Future<Uint8List> getFile(String fileId) async =>
      base64Decode((await api.get('/market/files/$fileId'))['image']);

  // Offers and samples

  Future<void> sendOffer(String listingId,
          {required double quantity, required double price, String? message}) =>
      api.post('/market/listings/$listingId/offers', body: {
        'quantity': quantity,
        'price': price,
        'message': message,
      });

  Future<MarketPage<Offer>> getOffers(TradeSide side, int page) =>
      _page('offers', {'side': side.json, 'page': page}, Offer.fromJson);

  /// Returns the id of the new order.
  Future<String> acceptOffer(String id) async =>
      await api.post('/market/offers/$id/accept');

  Future<void> rejectOffer(String id) => api.post('/market/offers/$id/reject');

  Future<void> counterOffer(String id, double price) =>
      api.post('/market/offers/$id/counter', body: {'price': price});

  Future<void> withdrawOffer(String id) =>
      api.post('/market/offers/$id/withdraw');

  Future<void> requestSample(String listingId) =>
      api.post('/market/listings/$listingId/samples');

  Future<MarketPage<SampleRequest>> getSamples(TradeSide side, int page) =>
      _page('samples', {'side': side.json, 'page': page},
          SampleRequest.fromJson);

  Future<void> answerSample(String id, {required bool sent}) =>
      api.post('/market/samples/$id/${sent ? 'sent' : 'decline'}');

  // Orders

  Future<Quote> getQuote({
    required String cropId,
    required Region region,
    QualityGrade? minGrade,
    required double quantity,
  }) async =>
      Quote.fromJson(await api.post('/market/orders/quote', body: {
        'cropId': cropId,
        ...region.toQuery(),
        'minGrade': minGrade?.json,
        'quantity': quantity,
      }));

  /// Returns the id of the new order.
  Future<String> placeOrder(
          List<({Listing listing, double quantity})> lines, String address) async =>
      await api.post('/market/orders', body: {
        'lines': [
          for (final line in lines)
            {
              'listingId': line.listing.id,
              'quantity': line.quantity,
              // Refused when the farmer has changed it in the meantime
              'price': line.listing.price,
            }
        ],
        'deliveryAddress': address,
      });

  Future<MarketPage<OrderSummary>> getOrders(TradeSide side, int page) =>
      _page('orders', {'side': side.json, 'page': page}, OrderSummary.fromJson);

  Future<OrderDetail> getOrder(String id) async =>
      OrderDetail.fromJson(await api.get('/market/orders/$id'));

  Future<void> answerItem(String orderId, String itemId,
          {required bool accept}) =>
      api.post('/market/orders/$orderId/items/$itemId/'
          '${accept ? 'accept' : 'decline'}');

  Future<void> cancelOrder(String id) => api.post('/market/orders/$id/cancel');

  Future<void> submitPayment(String id, String reference) =>
      api.post('/market/orders/$id/payment', body: {'reference': reference});

  Future<void> schedulePickup(String id, Shipment shipment) =>
      api.post('/market/orders/$id/schedule-pickup', body: shipment.toJson());

  Future<void> handOver(String orderId, String itemId) =>
      api.post('/market/orders/$orderId/items/$itemId/hand-over');

  Future<void> confirmDelivery(String id) =>
      api.post('/market/orders/$id/delivered');

  Future<void> reportProblem(String id, DisputeReason reason,
          String description, Uint8List? photo) =>
      api.post('/market/orders/$id/dispute', body: {
        'reason': reason.json,
        'description': description,
        'image': photo == null ? null : base64Encode(photo),
      });

  Future<void> rate(String orderId, String itemId, int stars, String comment) =>
      api.post('/market/orders/$orderId/items/$itemId/rating',
          body: {'stars': stars, 'comment': comment});
}
