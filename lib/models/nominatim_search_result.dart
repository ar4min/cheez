import 'package:equatable/equatable.dart';

class NominatimSearchResult extends Equatable {
  final String displayName;
  final double lat;
  final double lon;
  final String type;
  final String? addressType;

  const NominatimSearchResult({
    required this.displayName,
    required this.lat,
    required this.lon,
    required this.type,
    this.addressType,
  });

  factory NominatimSearchResult.fromJson(Map<String, dynamic> json) {
    return NominatimSearchResult(
      displayName: json['display_name'] ?? '',
      lat: double.parse(json['lat']?.toString() ?? '0'),
      lon: double.parse(json['lon']?.toString() ?? '0'),
      type: json['type'] ?? '',
      addressType: json['addresstype'],
    );
  }

  @override
  List<Object?> get props => [displayName, lat, lon, type, addressType];
}
