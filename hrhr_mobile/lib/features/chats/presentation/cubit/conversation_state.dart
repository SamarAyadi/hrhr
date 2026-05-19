import '../../data/models/chat_model.dart';
import '../../data/models/message_model.dart';

abstract class ConversationState {}

class ConversationInitial extends ConversationState {}

class ConversationLoading extends ConversationState {
  ConversationLoading(this.chat);
  final ChatModel chat;
}

class ConversationLoaded extends ConversationState {
  ConversationLoaded({
    required this.chat,
    required this.messages,
  });

  final ChatModel chat;
  final List<MessageModel> messages;

  ConversationLoaded copyWith({
    ChatModel? chat,
    List<MessageModel>? messages,
  }) =>
      ConversationLoaded(
        chat: chat ?? this.chat,
        messages: messages ?? this.messages,
      );
}
