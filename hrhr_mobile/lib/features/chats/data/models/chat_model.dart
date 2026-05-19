import 'message_model.dart';

/// Filter tabs on the Chats list screen.
enum ChatsFilter {
  all,
  interviewRequests,
  companies,
  groups,
  unread;

  String get label => switch (this) {
        ChatsFilter.all => 'All',
        ChatsFilter.interviewRequests => 'Interview Requests',
        ChatsFilter.companies => 'Companies',
        ChatsFilter.groups => 'Groups',
        ChatsFilter.unread => 'Unread',
      };
}

/// A single conversation thread shown in the Chats list.
class ChatModel {
  const ChatModel({
    required this.id,
    required this.participantId,
    required this.participantName,
    this.participantAvatarUrl,
    required this.lastMessage,
    required this.lastMessageDisplay,
    required this.lastMessageAt,
    this.unreadCount = 0,
    this.lastMessageType = MessageType.text,
    this.isOnline = false,
    this.isInterviewRequest = false,
    this.isCompany = false,
    this.isGroup = false,
  });

  final String id;
  final String participantId;
  final String participantName;
  final String? participantAvatarUrl;

  /// Preview text for the chat list tile.
  final String lastMessage;

  /// Pre-formatted relative time: "15 min", "1 h", "1 d ago", "1 w ago".
  final String lastMessageDisplay;
  final DateTime lastMessageAt;
  final int unreadCount;
  final MessageType lastMessageType;
  final bool isOnline;
  final bool isInterviewRequest;
  final bool isCompany;
  final bool isGroup;

  bool get hasUnread => unreadCount > 0;
  String get firstInitial =>
      participantName.isNotEmpty ? participantName[0].toUpperCase() : '?';

  ChatModel copyWith({
    int? unreadCount,
    String? lastMessage,
    String? lastMessageDisplay,
    DateTime? lastMessageAt,
    MessageType? lastMessageType,
  }) =>
      ChatModel(
        id: id,
        participantId: participantId,
        participantName: participantName,
        participantAvatarUrl: participantAvatarUrl,
        lastMessage: lastMessage ?? this.lastMessage,
        lastMessageDisplay: lastMessageDisplay ?? this.lastMessageDisplay,
        lastMessageAt: lastMessageAt ?? this.lastMessageAt,
        unreadCount: unreadCount ?? this.unreadCount,
        lastMessageType: lastMessageType ?? this.lastMessageType,
        isOnline: isOnline,
        isInterviewRequest: isInterviewRequest,
        isCompany: isCompany,
        isGroup: isGroup,
      );
}
