import 'package:flutter_bloc/flutter_bloc.dart';
import '../../data/models/chat_model.dart';
import '../../data/models/message_model.dart';
import '../../data/repositories/chats_repository.dart';
import 'conversation_state.dart';

class ConversationCubit extends Cubit<ConversationState> {
  ConversationCubit(this._repo) : super(ConversationInitial());

  final ChatsRepository _repo;

  Future<void> load(String chatId, {ChatModel? initialChat}) async {
    try {
      final chat = initialChat ?? await _repo.getChatById(chatId);
      if (!isClosed) emit(ConversationLoading(chat));
      final messages = await _repo.getMessages(chatId);
      if (!isClosed) {
        emit(ConversationLoaded(chat: chat, messages: messages));
      }
    } catch (_) {}
  }

  void sendMessage(String text) {
    final trimmed = text.trim();
    if (trimmed.isEmpty) return;
    if (!isClosed && state is ConversationLoaded) {
      final s = state as ConversationLoaded;
      final now = DateTime.now();
      final msg = MessageModel(
        id: 'msg_${now.millisecondsSinceEpoch}',
        isMine: true,
        type: MessageType.text,
        text: trimmed,
        timeDisplay: _formatTime(now),
      );
      emit(s.copyWith(messages: [...s.messages, msg]));
    }
  }

  void sendVoice() {
    if (!isClosed && state is ConversationLoaded) {
      final s = state as ConversationLoaded;
      final now = DateTime.now();
      final msg = MessageModel(
        id: 'voice_${now.millisecondsSinceEpoch}',
        isMine: true,
        type: MessageType.voice,
        voiceDurationDisplay: '0:03',
        timeDisplay: _formatTime(now),
      );
      emit(s.copyWith(messages: [...s.messages, msg]));
    }
  }

  static String _formatTime(DateTime dt) {
    final hour = dt.hour > 12
        ? dt.hour - 12
        : (dt.hour == 0 ? 12 : dt.hour);
    final min = dt.minute.toString().padLeft(2, '0');
    final ampm = dt.hour >= 12 ? 'PM' : 'AM';
    return '$hour:$min $ampm';
  }
}
