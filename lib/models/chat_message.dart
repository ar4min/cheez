import 'package:equatable/equatable.dart';
import 'poi.dart';

enum MessageType {
  user,
  ai,
}

class ChatMessage extends Equatable {
  final String id;
  final String text;
  final MessageType type;
  final DateTime timestamp;
  final List<Poi>? suggestions;

  const ChatMessage({
    required this.id,
    required this.text,
    required this.type,
    required this.timestamp,
    this.suggestions,
  });

  @override
  List<Object?> get props => [id, text, type, timestamp, suggestions];
}
