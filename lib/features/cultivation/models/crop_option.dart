class CropCategory {
  const CropCategory({required this.id, required this.name});

  final String id;
  final String name;

  factory CropCategory.fromJson(Map<String, dynamic> json) =>
      CropCategory(id: json['id'], name: json['name'] ?? '');
}

/// A crop from the catalog.
class CropOption {
  const CropOption({required this.id, required this.name});

  final String id;
  final String name;

  factory CropOption.fromJson(Map<String, dynamic> json) =>
      CropOption(id: json['id'], name: json['cropName'] ?? '');
}
