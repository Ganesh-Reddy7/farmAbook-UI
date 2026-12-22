/// Generic option used for cascading location dropdowns
/// (state / district / sub-district / village).
///
/// NOTE: adjust the field keys in fromJson if your API returns
/// differently-named keys per level (e.g. "stateId"/"stateName").
class LocationOption {
  final String id;
  final String name;

  LocationOption({required this.id, required this.name});

  factory LocationOption.fromJson(Map<String, dynamic> json) {
    return LocationOption(
      id: (json['id'] ?? json['uuid'] ?? '').toString(),
      name: (json['nameEn'] ?? '').toString(),
    );
  }

  @override
  bool operator ==(Object other) =>
      identical(this, other) || (other is LocationOption && other.id == id);

  @override
  int get hashCode => id.hashCode;
}