/// The backend writes enums as PICKUP_SCHEDULED, Dart as `pickupScheduled`.
extension JsonEnum on Enum {
  String get json => name
      .replaceAllMapped(RegExp('[A-Z]'), (match) => '_${match[0]}')
      .toUpperCase();
}

/// Null for a missing value and for one from a newer backend.
T? enumFromJson<T extends Enum>(List<T> values, Object? json) {
  for (final value in values) {
    if (value.json == json) return value;
  }
  return null;
}

/// Numbers arrive as int or double.
double? numberFromJson(Object? json) => (json as num?)?.toDouble();

DateTime? dateFromJson(Object? json) =>
    json == null ? null : DateTime.parse(json as String);
