import '../models/notification_model.dart';

const _u = 'https://images.unsplash.com';

abstract class MockNotificationsData {
  static List<NotificationModel> get notifications {
    final now = DateTime.now();

    // Helper: DateTime relative to now
    DateTime t(int minutes) => now.subtract(Duration(minutes: minutes));
    DateTime d(int days, {int hours = 12}) =>
        now.subtract(Duration(days: days, hours: hours));

    return [
      // ── Today ────────────────────────────────────────────────────────────

      NotificationModel(
        id: 'n01',
        type: NotificationType.interviewRequest,
        title: 'Alfonso Schleifer',
        subtitle: 'Sent you an interview request for Senior Dev role.',
        avatarUrl:
            '$_u/photo-1500648767791-00dcc994a43e?w=120&h=120&fit=crop',
        createdAt: t(5),
        isRead: false,
        actionRoute: '/interview/int_1',
        ctaText: 'View Request',
      ),
      NotificationModel(
        id: 'n02',
        type: NotificationType.interviewAccepted,
        title: 'TechCorp HR',
        subtitle:
            'Accepted your interview request! Check the schedule details.',
        avatarUrl: null,
        createdAt: t(18),
        isRead: false,
        actionRoute: '/interview/int_2',
        ctaText: 'View Schedule',
      ),
      NotificationModel(
        id: 'n03',
        type: NotificationType.message,
        title: 'Mark Martinez',
        subtitle: 'your last workshot is amazing! 🔥',
        avatarUrl:
            '$_u/photo-1507003211169-0a1dd7228f2d?w=120&h=120&fit=crop',
        createdAt: t(34),
        isRead: false,
        actionRoute: '/chat/chat_mark',
        metadata: {'chatId': 'chat_mark'},
      ),
      NotificationModel(
        id: 'n04',
        type: NotificationType.profileView,
        title: 'Sarah Chen',
        subtitle: 'Viewed your WorkShot profile.',
        avatarUrl:
            '$_u/photo-1573496359142-b8d87734a5a2?w=120&h=120&fit=crop',
        createdAt: t(72),
        isRead: false,
        actionRoute: '/profile/user_sarah',
      ),
      NotificationModel(
        id: 'n05',
        type: NotificationType.message,
        title: 'Justin Levin',
        subtitle: 'Thanks for helping, your tips were really useful!',
        avatarUrl:
            '$_u/photo-1506794778202-cad84cf45f1d?w=120&h=120&fit=crop',
        createdAt: t(130),
        isRead: true,
        actionRoute: '/chat/chat_justin',
        metadata: {'chatId': 'chat_justin'},
      ),
      NotificationModel(
        id: 'n06',
        type: NotificationType.savedCandidate,
        title: 'TechCorp HR',
        subtitle: 'Saved your WorkShot to their candidate shortlist.',
        avatarUrl: null,
        createdAt: t(200),
        isRead: true,
      ),
      NotificationModel(
        id: 'n07',
        type: NotificationType.interviewDeclined,
        title: 'Startup Inc.',
        subtitle:
            'Unfortunately declined your interview request at this time.',
        avatarUrl: null,
        createdAt: t(260),
        isRead: true,
        actionRoute: '/interview/int_3',
      ),

      // ── Yesterday ─────────────────────────────────────────────────────────

      NotificationModel(
        id: 'n08',
        type: NotificationType.interviewRequest,
        title: 'Ryan Carder',
        subtitle: 'Sent you an interview request for Product Lead role.',
        avatarUrl:
            '$_u/photo-1560250097-0b93528c311a?w=120&h=120&fit=crop',
        createdAt: d(1, hours: 10),
        isRead: false,
        actionRoute: '/interview/int_4',
        ctaText: 'View Request',
      ),
      NotificationModel(
        id: 'n09',
        type: NotificationType.message,
        title: 'Ahmad Carder',
        subtitle: 'Got it, thanks! See you on Monday.',
        avatarUrl:
            '$_u/photo-1537511446984-935f663eb1f4?w=120&h=120&fit=crop',
        createdAt: d(1, hours: 8),
        isRead: true,
        actionRoute: '/chat/chat_ahmad',
        metadata: {'chatId': 'chat_ahmad'},
      ),
      NotificationModel(
        id: 'n10',
        type: NotificationType.interviewAccepted,
        title: 'Global Tech',
        subtitle:
            'Confirmed your interview slot for next Tuesday at 10 AM.',
        avatarUrl: null,
        createdAt: d(1, hours: 6),
        isRead: true,
        actionRoute: '/interview/int_5',
      ),
      NotificationModel(
        id: 'n11',
        type: NotificationType.profileView,
        title: 'WorkShots',
        subtitle: '3 companies viewed your profile in the last 24 hours.',
        avatarUrl: null,
        createdAt: d(1, hours: 4),
        isRead: true,
      ),
      NotificationModel(
        id: 'n12',
        type: NotificationType.system,
        title: 'WorkShots',
        subtitle: 'Your account identity was successfully verified. ✅',
        avatarUrl: null,
        createdAt: d(1, hours: 2),
        isRead: true,
      ),

      // ── Earlier ───────────────────────────────────────────────────────────

      NotificationModel(
        id: 'n13',
        type: NotificationType.interviewCanceled,
        title: 'Nexus Corp',
        subtitle:
            'Canceled the scheduled interview. You may reschedule anytime.',
        avatarUrl: null,
        createdAt: d(3),
        isRead: true,
        actionRoute: '/interview/int_6',
      ),
      NotificationModel(
        id: 'n14',
        type: NotificationType.message,
        title: 'Martin Schleifer',
        subtitle: 'ok, see you 👋',
        avatarUrl:
            '$_u/photo-1570295999919-56ceb5ecca61?w=120&h=120&fit=crop',
        createdAt: d(4),
        isRead: true,
        actionRoute: '/chat/chat_martin',
        metadata: {'chatId': 'chat_martin'},
      ),
      NotificationModel(
        id: 'n15',
        type: NotificationType.savedCandidate,
        title: 'Innovate HR',
        subtitle:
            'Added your WorkShot to their active hiring pool. Stand by!',
        avatarUrl: null,
        createdAt: d(5),
        isRead: true,
      ),
      NotificationModel(
        id: 'n16',
        type: NotificationType.interviewRequest,
        title: 'Abram Lubin',
        subtitle: 'Sent you an interview request for UX Designer role.',
        avatarUrl:
            '$_u/photo-1519085360753-af0119f7cbe7?w=120&h=120&fit=crop',
        createdAt: d(6),
        isRead: true,
        actionRoute: '/interview/int_7',
        ctaText: 'View Request',
      ),
      NotificationModel(
        id: 'n17',
        type: NotificationType.system,
        title: 'WorkShots',
        subtitle:
            'New: Filter WorkShots by industry, role, and experience level.',
        avatarUrl: null,
        createdAt: d(7),
        isRead: true,
      ),
      NotificationModel(
        id: 'n18',
        type: NotificationType.profileView,
        title: 'WorkShots',
        subtitle: '5 recruiters viewed your profile this week.',
        avatarUrl: null,
        createdAt: d(8),
        isRead: true,
      ),
    ];
  }
}
