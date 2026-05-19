import '../mock/mock_chats_data.dart';
import '../models/chat_model.dart';
import '../models/message_model.dart';
import 'chats_repository.dart';

class ChatsRepositoryImpl implements ChatsRepository {
  @override
  Future<List<ChatModel>> getChats() async => MockChatsData.chats;

  @override
  Future<ChatModel> getChatById(String id) async {
    final all = MockChatsData.chats;
    return all.firstWhere(
      (c) => c.id == id,
      orElse: () => all.first,
    );
  }

  @override
  Future<List<MessageModel>> getMessages(String chatId) async =>
      MockChatsData.conversations[chatId] ?? [];
}
