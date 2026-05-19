import '../mock/mock_notifications_data.dart';
import '../models/notification_model.dart';
import 'notifications_repository.dart';

class NotificationsRepositoryImpl implements NotificationsRepository {
  @override
  Future<List<NotificationModel>> getNotifications() async =>
      MockNotificationsData.notifications;
}
