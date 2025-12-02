import 'package:equatable/equatable.dart';
import '../../models/poi.dart';
import '../../models/poi_category.dart';
import '../../models/user.dart';

abstract class PoiState extends Equatable {
  const PoiState();

  @override
  List<Object?> get props => [];
}

class PoiInitial extends PoiState {}

class PoiLoading extends PoiState {}

class PoiLoaded extends PoiState {
  final List<Poi> pois;
  final List<Poi> filteredPois;
  final PoiCategory? selectedCategory;
  final double latitude;
  final double longitude;
  final User? user;

  const PoiLoaded({
    required this.pois,
    required this.filteredPois,
    this.selectedCategory,
    required this.latitude,
    required this.longitude,
    this.user,
  });

  PoiLoaded copyWith({
    List<Poi>? pois,
    List<Poi>? filteredPois,
    PoiCategory? selectedCategory,
    bool clearCategory = false,
    double? latitude,
    double? longitude,
    User? user,
  }) {
    return PoiLoaded(
      pois: pois ?? this.pois,
      filteredPois: filteredPois ?? this.filteredPois,
      selectedCategory: clearCategory ? null : (selectedCategory ?? this.selectedCategory),
      latitude: latitude ?? this.latitude,
      longitude: longitude ?? this.longitude,
      user: user ?? this.user,
    );
  }

  @override
  List<Object?> get props => [
        pois,
        filteredPois,
        selectedCategory,
        latitude,
        longitude,
        user,
      ];
}

class PoiError extends PoiState {
  final String message;

  const PoiError(this.message);

  @override
  List<Object?> get props => [message];
}
