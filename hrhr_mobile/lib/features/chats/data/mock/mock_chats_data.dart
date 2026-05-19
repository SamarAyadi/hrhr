import '../models/chat_model.dart';
import '../models/message_model.dart';

const _u = 'https://images.unsplash.com';

// ── Contact entry used by New Chat screen ─────────────────────────────────────

class ContactEntry {
  const ContactEntry({
    required this.id,
    required this.name,
    this.avatarUrl,
    this.lastSeen = 'Last seen recently',
    this.isOnline = false,
  });

  final String id;
  final String name;
  final String? avatarUrl;
  final String lastSeen;
  final bool isOnline;

  String get firstInitial => name.isNotEmpty ? name[0].toUpperCase() : '?';
}

// ── Static mock database ──────────────────────────────────────────────────────

abstract class MockChatsData {
  // ── Chat list (10 conversations) ─────────────────────────────────────────

  static List<ChatModel> get chats {
    final now = DateTime.now();
    return [
      ChatModel(
        id: 'chat_mark',
        participantId: 'user_mark',
        participantName: 'Mark Martinez',
        participantAvatarUrl:
            '$_u/photo-1507003211169-0a1dd7228f2d?w=120&h=120&fit=crop',
        lastMessage: 'your last workshot is amazing!',
        lastMessageDisplay: '15 min',
        lastMessageAt: now.subtract(const Duration(minutes: 15)),
        unreadCount: 6,
        isOnline: true,
      ),
      ChatModel(
        id: 'chat_alfonso',
        participantId: 'user_alfonso',
        participantName: 'Alfonso Schleifer',
        participantAvatarUrl:
            '$_u/photo-1500648767791-00dcc994a43e?w=120&h=120&fit=crop',
        lastMessage: 'how about the next week?',
        lastMessageDisplay: '1 h',
        lastMessageAt: now.subtract(const Duration(hours: 1)),
        unreadCount: 2,
        isOnline: false,
        isInterviewRequest: true,
      ),
      ChatModel(
        id: 'chat_justin',
        participantId: 'user_justin',
        participantName: 'Justin Levin',
        participantAvatarUrl:
            '$_u/photo-1506794778202-cad84cf45f1d?w=120&h=120&fit=crop',
        lastMessage: 'Thanks for helping, your tips were really u...',
        lastMessageDisplay: '1 d ago',
        lastMessageAt: now.subtract(const Duration(days: 1)),
        unreadCount: 0,
        isOnline: true,
      ),
      ChatModel(
        id: 'chat_ryan',
        participantId: 'user_ryan',
        participantName: 'Ryan Carder',
        participantAvatarUrl:
            '$_u/photo-1560250097-0b93528c311a?w=120&h=120&fit=crop',
        lastMessage: 'Congratulations! On to bigger and better s...',
        lastMessageDisplay: '3 d ago',
        lastMessageAt: now.subtract(const Duration(days: 3)),
        unreadCount: 0,
        isOnline: false,
      ),
      ChatModel(
        id: 'chat_martin',
        participantId: 'user_martin',
        participantName: 'Martin Schleifer',
        participantAvatarUrl:
            '$_u/photo-1570295999919-56ceb5ecca61?w=120&h=120&fit=crop',
        lastMessage: 'ok, see you',
        lastMessageDisplay: '1 w ago',
        lastMessageAt: now.subtract(const Duration(days: 7)),
        unreadCount: 0,
        isOnline: false,
      ),
      ChatModel(
        id: 'chat_ahmad',
        participantId: 'user_ahmad',
        participantName: 'Ahmad Carder',
        participantAvatarUrl:
            '$_u/photo-1537511446984-935f663eb1f4?w=120&h=120&fit=crop',
        lastMessage: 'Got it, thanks!',
        lastMessageDisplay: '2 w ago',
        lastMessageAt: now.subtract(const Duration(days: 14)),
        unreadCount: 0,
        isOnline: false,
      ),
      ChatModel(
        id: 'chat_abram',
        participantId: 'user_abram',
        participantName: 'Abram Lubin',
        participantAvatarUrl:
            '$_u/photo-1519085360753-af0119f7cbe7?w=120&h=120&fit=crop',
        lastMessage: 'The text is an example...',
        lastMessageDisplay: '15 min',
        lastMessageAt: now.subtract(const Duration(minutes: 14)),
        unreadCount: 2,
        isOnline: true,
      ),
      ChatModel(
        id: 'chat_sarah',
        participantId: 'user_sarah',
        participantName: 'Sarah Chen',
        participantAvatarUrl:
            '$_u/photo-1573496359142-b8d87734a5a2?w=120&h=120&fit=crop',
        lastMessage: 'Interview request: Senior Engineer role',
        lastMessageDisplay: '2 h',
        lastMessageAt: now.subtract(const Duration(hours: 2)),
        unreadCount: 1,
        isOnline: true,
        isInterviewRequest: true,
      ),
      ChatModel(
        id: 'chat_techcorp',
        participantId: 'company_techcorp',
        participantName: 'TechCorp HR',
        participantAvatarUrl: null,
        lastMessage: 'We reviewed your WorkShot profile!',
        lastMessageDisplay: '3 d ago',
        lastMessageAt: now.subtract(const Duration(days: 3)),
        unreadCount: 0,
        isCompany: true,
      ),
      ChatModel(
        id: 'chat_chance',
        participantId: 'user_chance',
        participantName: 'Chance Mango',
        participantAvatarUrl:
            '$_u/photo-1472099645785-5658abf4ff4e?w=120&h=120&fit=crop',
        lastMessage: 'Looking forward to connecting!',
        lastMessageDisplay: '15 min',
        lastMessageAt: now.subtract(const Duration(minutes: 13)),
        unreadCount: 0,
        isOnline: false,
      ),
    ];
  }

  // ── Message histories (per chat ID) ────────────────────────────────────────

  static final Map<String, List<MessageModel>> conversations = {
    'chat_mark': const [
      MessageModel(
        id: 'mm1',
        isMine: true,
        type: MessageType.text,
        text: 'Hello! Jhon abraham',
        timeDisplay: '09:25 AM',
        dateSeparator: 'Today',
      ),
      MessageModel(
        id: 'mm2',
        isMine: false,
        type: MessageType.text,
        text: 'Hello! Nazrul  How are you?',
        timeDisplay: '09:25 AM',
      ),
      MessageModel(
        id: 'mm3',
        isMine: true,
        type: MessageType.voice,
        voiceDurationDisplay: '0:07',
        timeDisplay: '09:25 AM',
      ),
      MessageModel(
        id: 'mm4',
        isMine: true,
        type: MessageType.text,
        text: 'Hello! Jhon abraham',
        timeDisplay: '09:25 AM',
      ),
      MessageModel(
        id: 'mm5',
        isMine: false,
        type: MessageType.text,
        text: "No problem at all!\nI'll be there in about 15 minutes.",
        timeDisplay: '09:25 AM',
      ),
      MessageModel(
        id: 'mm6',
        isMine: false,
        type: MessageType.text,
        text: "I'll text you when I arrive.",
        timeDisplay: '09:25 AM',
      ),
      MessageModel(
        id: 'mm7',
        isMine: true,
        type: MessageType.text,
        text: "Awesome, thanks for letting me know!\nCan't wait for my delivery.",
        timeDisplay: '09:25 AM',
      ),
    ],
    'chat_alfonso': const [
      MessageModel(
        id: 'ma1',
        isMine: false,
        type: MessageType.text,
        text: 'Hi! I wanted to follow up on your WorkShot. Really impressive!',
        timeDisplay: '10:00 AM',
        dateSeparator: 'Today',
      ),
      MessageModel(
        id: 'ma2',
        isMine: true,
        type: MessageType.text,
        text: 'Thank you so much, Alfonso! I appreciate you reaching out.',
        timeDisplay: '10:05 AM',
      ),
      MessageModel(
        id: 'ma3',
        isMine: false,
        type: MessageType.text,
        text: 'We would love to schedule an interview. How does next week look?',
        timeDisplay: '10:08 AM',
      ),
      MessageModel(
        id: 'ma4',
        isMine: false,
        type: MessageType.text,
        text: 'how about the next week?',
        timeDisplay: '10:10 AM',
      ),
    ],
    'chat_justin': const [
      MessageModel(
        id: 'mj1',
        isMine: false,
        type: MessageType.text,
        text: 'Thanks for helping, your tips were really useful!',
        timeDisplay: '02:30 PM',
        dateSeparator: 'Yesterday',
      ),
      MessageModel(
        id: 'mj2',
        isMine: true,
        type: MessageType.text,
        text: 'Of course! Happy to help anytime.',
        timeDisplay: '02:45 PM',
      ),
    ],
    'chat_sarah': const [
      MessageModel(
        id: 'ms1',
        isMine: false,
        type: MessageType.text,
        text: 'Hi! We saw your WorkShot profile and are very impressed.',
        timeDisplay: '09:00 AM',
        dateSeparator: 'Today',
      ),
      MessageModel(
        id: 'ms2',
        isMine: false,
        type: MessageType.text,
        text:
            'Interview request: Senior Engineer role\nLocation: Remote\nDate: TBD',
        timeDisplay: '09:01 AM',
      ),
      MessageModel(
        id: 'ms3',
        isMine: true,
        type: MessageType.text,
        text: "Thank you Sarah! That sounds great. I'm interested!",
        timeDisplay: '09:15 AM',
      ),
    ],
    'chat_ryan': const [
      MessageModel(
        id: 'mr1',
        isMine: false,
        type: MessageType.text,
        text:
            'Congratulations on the new role! On to bigger and better success.',
        timeDisplay: '11:20 AM',
        dateSeparator: '3 days ago',
      ),
      MessageModel(
        id: 'mr2',
        isMine: true,
        type: MessageType.text,
        text: 'Thank you so much Ryan! Really appreciate the kind words.',
        timeDisplay: '11:35 AM',
      ),
    ],
  };

  // ── Contacts for New Chat screen (alphabetically sorted) ──────────────────

  static const List<ContactEntry> contacts = [
    ContactEntry(
      id: 'user_abram',
      name: 'Abram Lubin',
      avatarUrl: '$_u/photo-1519085360753-af0119f7cbe7?w=120&h=120&fit=crop',
      isOnline: true,
    ),
    ContactEntry(
      id: 'user_adam',
      name: 'Adam Thompson',
      avatarUrl: '$_u/photo-1506794778202-cad84cf45f1d?w=120&h=120&fit=crop',
    ),
    ContactEntry(
      id: 'user_ahmad',
      name: 'Ahmad Carder',
      avatarUrl: '$_u/photo-1537511446984-935f663eb1f4?w=120&h=120&fit=crop',
    ),
    ContactEntry(
      id: 'user_alexander',
      name: 'Alexander Carter',
      avatarUrl: '$_u/photo-1507003211169-0a1dd7228f2d?w=120&h=120&fit=crop',
      isOnline: true,
    ),
    ContactEntry(
      id: 'user_alfonso',
      name: 'Alfonso Schleifer',
      avatarUrl: '$_u/photo-1500648767791-00dcc994a43e?w=120&h=120&fit=crop',
    ),
    ContactEntry(
      id: 'user_benjamin',
      name: 'Benjamin Hayes',
      avatarUrl: '$_u/photo-1560250097-0b93528c311a?w=120&h=120&fit=crop',
    ),
    ContactEntry(
      id: 'user_brandon',
      name: 'Brandon Miller',
      avatarUrl: '$_u/photo-1570295999919-56ceb5ecca61?w=120&h=120&fit=crop',
      isOnline: true,
    ),
    ContactEntry(
      id: 'user_carlos',
      name: 'Carlos Rivera',
      avatarUrl: '$_u/photo-1472099645785-5658abf4ff4e?w=120&h=120&fit=crop',
    ),
    ContactEntry(
      id: 'user_christopher',
      name: 'Christopher Morgan',
      avatarUrl: '$_u/photo-1500648767791-00dcc994a43e?w=120&h=120&fit=crop',
      lastSeen: 'The text is an example...',
    ),
    ContactEntry(
      id: 'user_david',
      name: 'David Collins',
      avatarUrl: '$_u/photo-1560250097-0b93528c311a?w=120&h=120&fit=crop',
    ),
    ContactEntry(
      id: 'user_donald',
      name: 'Donald Hayes',
      avatarUrl: '$_u/photo-1506794778202-cad84cf45f1d?w=120&h=120&fit=crop',
      lastSeen: 'The text is an example...',
    ),
    ContactEntry(
      id: 'user_justin',
      name: 'Justin Levin',
      avatarUrl: '$_u/photo-1506794778202-cad84cf45f1d?w=120&h=120&fit=crop',
      isOnline: true,
    ),
    ContactEntry(
      id: 'user_mark',
      name: 'Mark Martinez',
      avatarUrl: '$_u/photo-1507003211169-0a1dd7228f2d?w=120&h=120&fit=crop',
      isOnline: true,
    ),
    ContactEntry(
      id: 'user_martin',
      name: 'Martin Schleifer',
      avatarUrl: '$_u/photo-1570295999919-56ceb5ecca61?w=120&h=120&fit=crop',
    ),
    ContactEntry(
      id: 'user_ryan',
      name: 'Ryan Carder',
      avatarUrl: '$_u/photo-1560250097-0b93528c311a?w=120&h=120&fit=crop',
    ),
    ContactEntry(
      id: 'user_sarah',
      name: 'Sarah Chen',
      avatarUrl: '$_u/photo-1573496359142-b8d87734a5a2?w=120&h=120&fit=crop',
      isOnline: true,
    ),
  ];
}
