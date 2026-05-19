/// Notification categories used to control card rendering.
enum NotificationType { interview, post, announcement }

/// A single notification item.
class NotificationModel {
  const NotificationModel({
    required this.id,
    required this.title,
    required this.subtitle,
    this.avatarUrl,
    required this.type,
    required this.groupLabel,
    this.isRead = false,
  });

  final String id;
  final String title;
  final String subtitle;
  final String? avatarUrl;
  final NotificationType type;

  /// Date group label, e.g. "Today" or "16 Dec 2025".
  final String groupLabel;
  final bool isRead;

  /// Interview and post notifications render with a gradient border.
  bool get hasGradientBorder =>
      type == NotificationType.interview || type == NotificationType.post;
}
