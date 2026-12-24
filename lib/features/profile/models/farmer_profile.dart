enum Gender {
  male('MALE', 'Male'),
  female('FEMALE', 'Female'),
  other('OTHER', 'Other');

  const Gender(this.code, this.label);
  final String code;
  final String label;

  static Gender? fromCode(String? code) {
    for (final gender in values) {
      if (gender.code == code) return gender;
    }
    return null;
  }
}

/// The user's own farmer details, as returned by `/farmers/me`.
class FarmerProfile {
  const FarmerProfile({
    this.dateOfBirth,
    this.gender,
    this.maskedAadhaar,
    this.farmSizeAcres,
    this.pincode,
    this.villageName,
    this.subDistrictName,
    this.districtName,
    this.stateName,
    required this.completion,
  });

  final DateTime? dateOfBirth;
  final Gender? gender;

  /// "XXXX XXXX 1234". The full number never leaves the backend.
  final String? maskedAadhaar;
  final double? farmSizeAcres;
  final String? pincode;
  final String? villageName;
  final String? subDistrictName;
  final String? districtName;
  final String? stateName;

  /// How much of the profile is filled in, 0 to 100.
  final int completion;

  bool get complete => completion >= 100;

  /// "Kothur, Shadnagar, Rangareddy, Telangana", or null when not set.
  String? get address {
    final parts = [villageName, subDistrictName, districtName, stateName]
        .whereType<String>()
        .where((part) => part.isNotEmpty);
    return parts.isEmpty ? null : parts.join(', ');
  }

  /// Names of the details still missing.
  List<String> get missing => [
        if (dateOfBirth == null) 'date of birth',
        if (gender == null) 'gender',
        if (maskedAadhaar == null) 'Aadhaar',
        if (farmSizeAcres == null) 'farm size',
        if (villageName == null) 'village',
        if (pincode == null || pincode!.isEmpty) 'pincode',
      ];

  factory FarmerProfile.fromJson(Map<String, dynamic> json) => FarmerProfile(
        dateOfBirth: DateTime.tryParse(json['dateOfBirth'] ?? ''),
        gender: Gender.fromCode(json['gender']),
        maskedAadhaar: json['maskedAadhaar'],
        farmSizeAcres: (json['farmSizeAcres'] as num?)?.toDouble(),
        pincode: json['pincode'],
        villageName: json['villageName'],
        subDistrictName: json['subDistrictName'],
        districtName: json['districtName'],
        stateName: json['stateName'],
        completion: (json['profileSetupPercentage'] as num?)?.toInt() ?? 0,
      );
}
