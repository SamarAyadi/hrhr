/// All notification categories surfaced in the Notifications screen.
enum NotificationType {
  interviewRequest,
  interviewAccepted,
  interviewDeclined,
  interviewCanceled,
  message,
  profileView,
  savedCandidate,
  system;

  /// True for any interview-lifecycle event.
  bool get isInterview =>
      this == interviewRequest ||
      this == interviewAccepted ||
      this == interviewDeclined ||
      this == interviewCanceled;
}

/// Filter tabs on the Notifications screen.
enum NotificationFilter {
  all,
  interviews,
  messages,
  activity;

  String get label => switch (this) {
        NotificationFilter.all => 'All',
        NotificationFilter.interviews => 'Interviews',
        NotificationFilter.messages => 'Messages',
        NotificationFilter.activity => 'Activity',
      };
}

/// A single push/in-app notification.
class NotificationModel {
  const NotificationModel({
    required this.id,
    required this.type,
    required this.title,
    required this.subtitle,
    this.avatarUrl,
    required this.createdAt,
    this.isRead = false,
    this.actionRoute,
    this.metadata = const {},
    this.ctaText,
  });

  final String id;
  final NotificationType type;

  /// Primary text: name of person or app feature.
  final String title;

  /// Secondary text: action description.
  final String subtitle;

  /// Network image URL for person-to-person notifications.
  final String? avatarUrl;

  final DateTime createdAt;
  final bool isRead;

  /// Go-router path to push on tap, e.g. '/chat/chat_mark'.
  final String? actionRoute;

  /// Arbitrary extra data (e.g. chatId, interviewId).
  final Map<String, dynamic> metadata;

  /// Optional call-to-action label shown inside the tile.
  final String? ctaText;

  // ── Helpers ──────────────────────────────────────────────────────────────

  bool get isToday {
    final n = DateTime.now();
    return createdAt.year == n.year &&
        createdAt.month == n.month &&
        createdAt.day == n.day;
  }

  bool get isYesterday {
    final y = DateTime.now().subtract(const Duration(days: 1));
    return createdAt.year == y.year &&
        createdAt.month == y.month &&
        createdAt.day == y.day;
  }

  /// Human-readable relative timestamp: "now", "5m", "2h", "yesterday", "3d".
  String get relativeTime {
    final diff = DateTime.now().difference(createdAt);
    if (diff.inMinutes < 1) return 'now';
    if (diff.inMinutes < 60) return '${diff.inMinutes}m';
    if (isToday) return '${diff.inHours}h';
    if (isYesterday) return 'yesterday';
    return '${diff.inDays}d';
  }

  NotificationModel copyWith({bool? isRead}) => NotificationModel(
        id: id,
        type: type,
        title: title,
        subtitle: subtitle,
        avatarUrl: avatarUrl,
        createdAt: createdAt,
        isRead: isRead ?? this.isRead,
        actionRoute: actionRoute,
        metadata: metadata,
        ctaText: ctaText,
      );
}
