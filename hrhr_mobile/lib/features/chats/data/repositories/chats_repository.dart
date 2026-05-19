import '../models/chat_model.dart';
import '../models/message_model.dart';

abstract class ChatsRepository {
  Future<List<ChatModel>> getChats();
  Future<ChatModel> getChatById(String id);
  Future<List<MessageModel>> getMessages(String chatId);
}
