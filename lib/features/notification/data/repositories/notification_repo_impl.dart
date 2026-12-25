import 'package:dartz/dartz.dart';

import '../../../../exports.dart';

class NotificationRepositoryImpl extends NotificationRepository {
  final NotificationsDataSource notificationsDataSource;
  final NetworkInfo networkInfo;

  NotificationRepositoryImpl(this.notificationsDataSource, this.networkInfo);

  @override
  Future<Either<Failure, UpdateNotificationModelResponse>>
      updateNotification() async {
    if (await networkInfo.isConnected) {
      try {
        await Future.delayed(const Duration(
            milliseconds: AppStrings.delayForAPIRequestInMilliseconds));
        final response = await notificationsDataSource.updateNotifications();
        return Right(response);
      } catch (error) {
        debugPrint(error.toString());
        return Left(ErrorHandler.handle(error).failure);
      }
    }
    return Left(DataSource.noInternetConnection.getFailure());
  }

  @override
  Future<Either<Failure, GetAllNotificationsModelResponse>> getAllNotifications(
      NoticesQuery query) async {
    if (await networkInfo.isConnected) {
      try {
        await Future.delayed(const Duration(
            milliseconds: AppStrings.delayForAPIRequestInMilliseconds));
        final response =
            await notificationsDataSource.getAllNotifications(query);
        return Right(response);
      } catch (error) {
        debugPrint(error.toString());
        return Left(ErrorHandler.handle(error).failure);
      }
    }
    return Left(DataSource.noInternetConnection.getFailure());
  }

  @override
  Future<Either<Failure, UpdateNotificationModelResponse>> readNotification(
    int id,
  ) => _change(() => notificationsDataSource.readNotification(id));

  @override
  Future<Either<Failure, UpdateNotificationModelResponse>> deleteNotification(
    int id,
  ) => _change(() => notificationsDataSource.deleteNotification(id));

  Future<Either<Failure, UpdateNotificationModelResponse>> _change(
    Future<UpdateNotificationModelResponse> Function() send,
  ) async {
    if (!await networkInfo.isConnected) {
      return Left(DataSource.noInternetConnection.getFailure());
    }
    try {
      return Right(await send());
    } catch (error) {
      debugPrint(error.toString());
      return Left(ErrorHandler.handle(error).failure);
    }
  }
}
