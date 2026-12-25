import '../../../../exports.dart';

abstract class NotificationsDataSource {
  Future<UpdateNotificationModelResponse> updateNotifications();
  Future<GetAllNotificationsModelResponse> getAllNotifications(
    NoticesQuery query,
  );
  Future<UpdateNotificationModelResponse> readNotification(int id);
  Future<UpdateNotificationModelResponse> deleteNotification(int id);
}

class NotificationsDataSourceImpl implements NotificationsDataSource {
  final ApiServices _apiServices;

  NotificationsDataSourceImpl(this._apiServices);

  @override
  Future<UpdateNotificationModelResponse> updateNotifications() async {
    return await _apiServices.updateNotifications();
  }

  @override
  Future<GetAllNotificationsModelResponse> getAllNotifications(
    NoticesQuery query,
  ) async {
    return await _apiServices.getAllNotifications(
      query.page,
      query.category?.name,
      query.unreadOnly ? 1 : null,
    );
  }

  @override
  Future<UpdateNotificationModelResponse> readNotification(int id) =>
      _apiServices.readNotification(id);

  @override
  Future<UpdateNotificationModelResponse> deleteNotification(int id) =>
      _apiServices.deleteNotification(id);
}
