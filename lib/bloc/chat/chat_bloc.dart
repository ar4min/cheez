import 'package:flutter_bloc/flutter_bloc.dart';
import '../../models/chat_message.dart';
import '../../services/ai_chat_service.dart';
import 'chat_event.dart';
import 'chat_state.dart';

class ChatBloc extends Bloc<ChatEvent, ChatState> {
  final AiChatService chatService;

  ChatBloc({required this.chatService}) : super(ChatInitial()) {
    on<ChatStarted>(_onChatStarted);
    on<ChatMessageSent>(_onMessageSent);
    on<ChatCleared>(_onChatCleared);
  }

  void _onChatStarted(ChatStarted event, Emitter<ChatState> emit) {
    final greetingMessage = chatService.getGreetingMessage();
    emit(ChatLoaded(messages: [greetingMessage]));
  }

  Future<void> _onMessageSent(
    ChatMessageSent event,
    Emitter<ChatState> emit,
  ) async {
    if (state is! ChatLoaded) return;

    final currentState = state as ChatLoaded;

    // اضافه کردن پیام کاربر
    final userMessage = ChatMessage(
      id: DateTime.now().millisecondsSinceEpoch.toString(),
      text: event.message,
      type: MessageType.user,
      timestamp: DateTime.now(),
    );

    final updatedMessages = [...currentState.messages, userMessage];
    emit(currentState.copyWith(messages: updatedMessages, isTyping: true));

    try {
      // دریافت پاسخ از AI
      final aiResponse = await chatService.processUserMessage(
        event.message,
        event.userLatitude,
        event.userLongitude,
      );

      final finalMessages = [...updatedMessages, aiResponse];
      emit(currentState.copyWith(messages: finalMessages, isTyping: false));
    } catch (e) {
      emit(ChatError('خطا در دریافت پاسخ: ${e.toString()}'));
    }
  }

  void _onChatCleared(ChatCleared event, Emitter<ChatState> emit) {
    emit(ChatInitial());
  }
}
