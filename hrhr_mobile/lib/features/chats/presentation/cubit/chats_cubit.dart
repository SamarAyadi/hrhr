import 'package:flutter_bloc/flutter_bloc.dart';
import '../../data/models/chat_model.dart';
import '../../data/repositories/chats_repository.dart';
import 'chats_state.dart';

class ChatsCubit extends Cubit<ChatsState> {
  ChatsCubit(this._repo) : super(ChatsInitial());

  final ChatsRepository _repo;

  Future<void> load() async {
    if (!isClosed) emit(ChatsLoading());
    try {
      final chats = await _repo.getChats();
      if (!isClosed) emit(ChatsLoaded(all: chats));
    } catch (e) {
      if (!isClosed) emit(ChatsError(e.toString()));
    }
  }

  void setFilter(ChatsFilter filter) {
    if (!isClosed && state is ChatsLoaded) {
      emit((state as ChatsLoaded).copyWith(filter: filter));
    }
  }

  void search(String query) {
    if (!isClosed && state is ChatsLoaded) {
      emit((state as ChatsLoaded).copyWith(query: query));
    }
  }

  /// Mark a conversation as read (sets unreadCount to 0).
  void markRead(String chatId) {
    if (!isClosed && state is ChatsLoaded) {
      final s = state as ChatsLoaded;
      final updated = s.all.map((c) {
        return c.id == chatId ? c.copyWith(unreadCount: 0) : c;
      }).toList();
      emit(s.copyWith(all: updated));
    }
  }
}
