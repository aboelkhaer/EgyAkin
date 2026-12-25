import 'package:dartz/dartz.dart';
import '../../../../exports.dart';

class UpdateNotificationUsecase
    implements BaseUseCase<NoParams, UpdateNotificationModelResponse> {
  final NotificationRepository repository;

  UpdateNotificationUsecase(this.repository);

  @override
  Future<Either<Failure, UpdateNotificationModelResponse>> execute(
      NoParams input) async {
    return await repository.updateNotification();
  }

  /// Marks one notice as read.
  Future<Either<Failure, UpdateNotificationModelResponse>> readOne(int id) =>
      repository.readNotification(id);

  Future<Either<Failure, UpdateNotificationModelResponse>> delete(int id) =>
      repository.deleteNotification(id);
}
