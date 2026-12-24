import 'package:farmabook/core/l10n/texts.dart';
import 'crop_name.dart';

class CropCategory {
  const CropCategory({required this.id, required this.name});

  final String id;
  final String name;

  /// The backend has only the English names. New ones are shown as they are.
  String label(AppTexts texts) => switch (name) {
        'Annual Vegetables' => texts.categoryAnnualVegetables,
        'Cereals' => texts.categoryCereals,
        'Fibre Crops' => texts.categoryFibre,
        'Floriculture Crops' => texts.categoryFlowers,
        'Fodder, Forage & Green Manures' => texts.categoryFodder,
        'Forestry and Agro-forestry' => texts.categoryForestry,
        'Fruits' => texts.categoryFruits,
        'Medicinal and Aromatic Plants' => texts.categoryMedicinal,
        'Oil Seeds' => texts.categoryOilSeeds,
        'Other Commercial Crops' => texts.categoryCommercial,
        'Others' => texts.categoryOthers,
        'Perennial Vegetables' => texts.categoryPerennialVegetables,
        'Plantation Crops other than fruits and vegetables' => texts.categoryPlantation,
        'Pulses' => texts.categoryPulses,
        'Spices & Condiments' => texts.categorySpices,
        'Sugar Crops' => texts.categorySugar,
        _ => name,
      };

  factory CropCategory.fromJson(Map<String, dynamic> json) =>
      CropCategory(id: json['id'], name: json['name'] ?? '');
}

/// A crop from the catalog.
class CropOption {
  const CropOption({required this.id, required this.name});

  final String id;
  final String name;

  factory CropOption.fromJson(Map<String, dynamic> json) =>
      CropOption(id: json['id'], name: cropNameFrom(json['cropName'], json['vernacularName']));
}
