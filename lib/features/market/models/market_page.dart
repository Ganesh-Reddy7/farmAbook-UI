/// One page of a longer list.
class MarketPage<T> {
  const MarketPage(this.items, {this.hasMore = false});

  final List<T> items;
  final bool hasMore;

  factory MarketPage.fromJson(
          Map<String, dynamic> json, T Function(Map<String, dynamic>) item) =>
      MarketPage([for (final e in json['items'] as List) item(e)],
          hasMore: json['hasMore'] ?? false);
}
