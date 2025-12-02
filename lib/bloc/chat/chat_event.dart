import 'package:equatable/equatable.dart';

abstract class ChatEvent extends Equatable {
  const ChatEvent();

  @override
  List<Object?> get props => [];
}

class ChatStarted extends ChatEvent {}

class ChatMessageSent extends ChatEvent {
  final String message;
  final double userLatitude;
  final double userLongitude;

  const ChatMessageSent({
    required this.message,
    required this.userLatitude,
    required this.userLongitude,
  });

  @override
  List<Object?> get props => [message, userLatitude, userLongitude];
}

class ChatCleared extends ChatEvent {}
