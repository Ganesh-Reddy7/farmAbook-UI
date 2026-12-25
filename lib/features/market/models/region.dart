import 'package:farmabook/features/location/models/location_option.dart';

/// A state, or one district of it. Without a state: all of India.
class Region {
  const Region({this.state, this.district});

  final LocationOption? state;
  final LocationOption? district;

  factory Region.fromJson(Map<String, dynamic> json) {
    LocationOption? place(String level) => json['${level}Id'] == null
        ? null
        : LocationOption(
            id: json['${level}Id'], name: json['${level}Name'] ?? '');
    return Region(state: place('state'), district: place('district'));
  }

  Map<String, dynamic> toQuery() => {
        if (state != null) 'stateId': state!.id,
        if (district != null) 'districtId': district!.id,
      };

  @override
  bool operator ==(Object other) =>
      other is Region && other.state == state && other.district == district;

  @override
  int get hashCode => Object.hash(state, district);
}
