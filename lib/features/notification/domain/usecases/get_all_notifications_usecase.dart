import 'package:dartz/dartz.dart';
import 'package:egy_akin/features/notification/presentation/widgets/notification_category.dart';
import '../../../../exports.dart';

/// One page of the notices. The server filters, so a match on a later page
/// is found too.
class NoticesQuery {
  const NoticesQuery({this.page = 1, this.category, this.unreadOnly = false});

  final int page;
  final NotificationCategory? category;
  final bool unreadOnly;
}

class GetAllNotificationUsecase
    implements BaseUseCase<NoticesQuery, GetAllNotificationsModelResponse> {
  final NotificationRepository repository;

  GetAllNotificationUsecase(this.repository);

  @override
  Future<Either<Failure, GetAllNotificationsModelResponse>> execute(
      NoticesQuery query) async {
    return await repository.getAllNotifications(query);
  }
}
