import '../../data/models/notification_model.dart';

abstract class NotificationsState {}

class NotificationsInitial extends NotificationsState {}

class NotificationsLoading extends NotificationsState {}

class NotificationsLoaded extends NotificationsState {
  NotificationsLoaded({
    required this.all,
    this.filter = NotificationFilter.all,
    this.isRefreshing = false,
  });

  final List<NotificationModel> all;
  final NotificationFilter filter;
  final bool isRefreshing;

  int get unreadCount => all.where((n) => !n.isRead).length;

  // ── Derived lists ──────────────────────────────────────────────────────

  List<NotificationModel> get filtered {
    return switch (filter) {
      NotificationFilter.all => all,
      NotificationFilter.interviews =>
        all.where((n) => n.type.isInterview).toList(),
      NotificationFilter.messages =>
        all.where((n) => n.type == NotificationType.message).toList(),
      NotificationFilter.activity =>
        all
            .where((n) =>
                n.type == NotificationType.profileView ||
                n.type == NotificationType.savedCandidate ||
                n.type == NotificationType.system)
            .toList(),
    };
  }

  /// Notifications grouped by date section in display order:
  /// Today → Yesterday → Earlier. Empty sections are omitted.
  Map<String, List<NotificationModel>> get grouped {
    final result = <String, List<NotificationModel>>{
      'Today': [],
      'Yesterday': [],
      'Earlier': [],
    };
    for (final n in filtered) {
      if (n.isToday) {
        result['Today']!.add(n);
      } else if (n.isYesterday) {
        result['Yesterday']!.add(n);
      } else {
        result['Earlier']!.add(n);
      }
    }
    result.removeWhere((_, v) => v.isEmpty);
    return result;
  }

  NotificationsLoaded copyWith({
    List<NotificationModel>? all,
    NotificationFilter? filter,
    bool? isRefreshing,
  }) =>
      NotificationsLoaded(
        all: all ?? this.all,
        filter: filter ?? this.filter,
        isRefreshing: isRefreshing ?? this.isRefreshing,
      );
}

class NotificationsError extends NotificationsState {
  NotificationsError(this.message);
  final String message;
}
