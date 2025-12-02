import 'package:equatable/equatable.dart';
import '../../models/user.dart';

abstract class PoiEvent extends Equatable {
  const PoiEvent();

  @override
  List<Object?> get props => [];
}

class PoiLoadRequested extends PoiEvent {
  final double latitude;
  final double longitude;
  final User? user;

  const PoiLoadRequested({
    required this.latitude,
    required this.longitude,
    this.user,
  });

  @override
  List<Object?> get props => [latitude, longitude, user];
}

class PoiFilterByCategory extends PoiEvent {
  final String? category;

  const PoiFilterByCategory({this.category});

  @override
  List<Object?> get props => [category];
}

class PoiInteractionRecorded extends PoiEvent {
  final String poiId;

  const PoiInteractionRecorded(this.poiId);

  @override
  List<Object?> get props => [poiId];
}

class PoiRefreshRequested extends PoiEvent {}
