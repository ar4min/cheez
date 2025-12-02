import 'package:equatable/equatable.dart';

class PoiCollection extends Equatable {
  final String id;
  final String name;
  final String? description;
  final List<String> poiIds; // List of POI IDs in this collection
  final DateTime createdAt;
  final String? iconName; // Optional icon for collection

  const PoiCollection({
    required this.id,
    required this.name,
    this.description,
    required this.poiIds,
    required this.createdAt,
    this.iconName,
  });

  PoiCollection copyWith({
    String? id,
    String? name,
    String? description,
    List<String>? poiIds,
    DateTime? createdAt,
    String? iconName,
  }) {
    return PoiCollection(
      id: id ?? this.id,
      name: name ?? this.name,
      description: description ?? this.description,
      poiIds: poiIds ?? this.poiIds,
      createdAt: createdAt ?? this.createdAt,
      iconName: iconName ?? this.iconName,
    );
  }

  @override
  List<Object?> get props => [id, name, description, poiIds, createdAt, iconName];
}
