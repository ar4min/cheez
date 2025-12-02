import 'package:equatable/equatable.dart';

class VisitHistory extends Equatable {
  final String id;
  final String poiId;
  final DateTime visitedAt;
  final int durationMinutes; // How long user stayed (optional)

  const VisitHistory({
    required this.id,
    required this.poiId,
    required this.visitedAt,
    this.durationMinutes = 0,
  });

  @override
  List<Object?> get props => [id, poiId, visitedAt, durationMinutes];
}
