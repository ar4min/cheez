import 'package:equatable/equatable.dart';
import 'poi_category.dart';

class Poi extends Equatable {
  final String id;
  final String name;
  final String nameFarsi;
  final PoiCategory category;
  final double latitude;
  final double longitude;
  final String address;
  final String addressFarsi;
  final String description;
  final String descriptionFarsi;
  final String hours;
  final String phone;
  final double rating;
  final List<String> photos;
  final double aiScore;
  final double distance;
  final bool isOpen;

  const Poi({
    required this.id,
    required this.name,
    required this.nameFarsi,
    required this.category,
    required this.latitude,
    required this.longitude,
    required this.address,
    required this.addressFarsi,
    required this.description,
    required this.descriptionFarsi,
    required this.hours,
    required this.phone,
    required this.rating,
    required this.photos,
    this.aiScore = 0.5,
    this.distance = 0,
    this.isOpen = true,
  });

  double distanceFromLocation(double lat, double lon) {
    // Haversine formula for calculating distance
    const double earthRadius = 6371; // km

    double dLat = _toRadians(latitude - lat);
    double dLon = _toRadians(longitude - lon);

    double a =
        (dLat / 2) * (dLat / 2) +
        (dLon / 2) * (dLon / 2) * _cos(lat) * _cos(latitude);
    double c = 2 * _asin(_sqrt(a));

    return earthRadius * c;
  }

  double _toRadians(double degree) {
    return degree * 3.141592653589793 / 180;
  }

  double _cos(double degree) {
    return _cosRadians(_toRadians(degree));
  }

  double _cosRadians(double radians) {
    // Taylor series approximation for cosine
    double result = 1.0;
    double term = 1.0;
    for (int i = 1; i <= 10; i++) {
      term *= -radians * radians / ((2 * i - 1) * (2 * i));
      result += term;
    }
    return result;
  }

  double _asin(double x) {
    // Taylor series approximation for arcsin
    double result = x;
    double term = x;
    for (int i = 1; i <= 10; i++) {
      term *= x * x * (2 * i - 1) * (2 * i - 1) / ((2 * i) * (2 * i + 1));
      result += term;
    }
    return result;
  }

  double _sqrt(double x) {
    // Newton's method for square root
    if (x == 0) return 0;
    double guess = x / 2;
    for (int i = 0; i < 10; i++) {
      guess = (guess + x / guess) / 2;
    }
    return guess;
  }

  Poi copyWith({
    String? id,
    String? name,
    String? nameFarsi,
    PoiCategory? category,
    double? latitude,
    double? longitude,
    String? address,
    String? addressFarsi,
    String? description,
    String? descriptionFarsi,
    String? hours,
    String? phone,
    double? rating,
    List<String>? photos,
    double? aiScore,
  }) {
    return Poi(
      id: id ?? this.id,
      name: name ?? this.name,
      nameFarsi: nameFarsi ?? this.nameFarsi,
      category: category ?? this.category,
      latitude: latitude ?? this.latitude,
      longitude: longitude ?? this.longitude,
      address: address ?? this.address,
      addressFarsi: addressFarsi ?? this.addressFarsi,
      description: description ?? this.description,
      descriptionFarsi: descriptionFarsi ?? this.descriptionFarsi,
      hours: hours ?? this.hours,
      phone: phone ?? this.phone,
      rating: rating ?? this.rating,
      photos: photos ?? this.photos,
      aiScore: aiScore ?? this.aiScore,
    );
  }

  @override
  List<Object?> get props => [
    id,
    name,
    nameFarsi,
    category,
    latitude,
    longitude,
    address,
    addressFarsi,
    description,
    descriptionFarsi,
    hours,
    phone,
    rating,
    photos,
    aiScore,
  ];
}
