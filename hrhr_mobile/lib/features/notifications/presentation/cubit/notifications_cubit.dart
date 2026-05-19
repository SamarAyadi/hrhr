import 'package:flutter_bloc/flutter_bloc.dart';
import '../../data/models/notification_model.dart';
import '../../data/repositories/notifications_repository.dart';
import 'notifications_state.dart';

class NotificationsCubit extends Cubit<NotificationsState> {
  NotificationsCubit(this._repo) : super(NotificationsInitial());

  final NotificationsRepository _repo;

  Future<void> load() async {
    if (!isClosed) emit(NotificationsLoading());
    try {
      final items = await _repo.getNotifications();
      if (!isClosed) emit(NotificationsLoaded(all: items));
    } catch (e) {
      if (!isClosed) emit(NotificationsError(e.toString()));
    }
  }

  void setFilter(NotificationFilter filter) {
    if (!isClosed && state is NotificationsLoaded) {
      emit((state as NotificationsLoaded).copyWith(filter: filter));
    }
  }

  /// Mark a single notification as read.
  void markRead(String id) {
    if (!isClosed && state is NotificationsLoaded) {
      final s = state as NotificationsLoaded;
      final updated = s.all.map((n) {
        return n.id == id ? n.copyWith(isRead: true) : n;
      }).toList();
      emit(s.copyWith(all: updated, isRefreshing: false));
    }
  }

  /// Mark every notification as read.
  void markAllRead() {
    if (!isClosed && state is NotificationsLoaded) {
      final s = state as NotificationsLoaded;
      emit(s.copyWith(
        all: s.all.map((n) => n.copyWith(isRead: true)).toList(),
        isRefreshing: false,
      ));
    }
  }

  /// Remove a single notification (swipe to dismiss).
  void dismiss(String id) {
    if (!isClosed && state is NotificationsLoaded) {
      final s = state as NotificationsLoaded;
      emit(s.copyWith(
        all: s.all.where((n) => n.id != id).toList(),
        isRefreshing: false,
      ));
    }
  }

  /// Pull-to-refresh — keeps current filter, reloads from repository.
  Future<void> refresh() async {
    if (isClosed) return;
    final currentFilter = state is NotificationsLoaded
        ? (state as NotificationsLoaded).filter
        : NotificationFilter.all;
    if (!isClosed && state is NotificationsLoaded) {
      emit((state as NotificationsLoaded).copyWith(isRefreshing: true));
    }
    try {
      final items = await _repo.getNotifications();
      if (!isClosed) emit(NotificationsLoaded(all: items, filter: currentFilter));
    } catch (_) {
      if (!isClosed && state is NotificationsLoaded) {
        emit((state as NotificationsLoaded).copyWith(isRefreshing: false));
      }
    }
  }
}
