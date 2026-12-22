/// Generic option used for cascading location dropdowns
/// (state / district / sub-district / village).
///
/// NOTE: adjust the field keys in fromJson if your API returns
/// differently-named keys per level (e.g. "stateId"/"stateName").
class LocationOption {
  final String id;
  final String name;

  /// Government code, e.g. "29" for Karnataka.
  final String? code;

  LocationOption({required this.id, required this.name, this.code});

  factory LocationOption.fromJson(Map<String, dynamic> json) {
    return LocationOption(
      id: (json['id'] ?? json['uuid'] ?? '').toString(),
      name: (json['nameEn'] ?? '').toString(),
      code: json['code']?.toString(),
    );
  }

  @override
  bool operator ==(Object other) =>
      identical(this, other) || (other is LocationOption && other.id == id);

  @override
  int get hashCode => id.hashCode;
}