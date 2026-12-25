import 'package:dio/dio.dart';

import '../../../../exports.dart';
import '../../../v4_patient_api/patient_api_exception.dart';

/// Who may start a chat with this account.
enum WhoCanMessage {
  everyone('everyone'),
  doctors('doctors_only'),
  users('users_only'),
  nobody('nobody');

  const WhoCanMessage(this.value);

  final String value;

  static WhoCanMessage? fromValue(Object? value) {
    for (final choice in values) {
      if (choice.value == value) return choice;
    }
    return null;
  }
}

/// The chat calls only API v4 has. Throws [PatientApiException].
abstract class ChatV4Api {
  /// Any messages of a chat, the account's own too, gone for this account only.
  Future<void> hideMessages(int conversationId, List<int> messageIds);

  Future<void> makeAdmin(int conversationId, int userId);

  Future<WhoCanMessage?> whoCanMessage();

  Future<void> setWhoCanMessage(WhoCanMessage choice);
}

class DioChatV4Api implements ChatV4Api {
  DioChatV4Api(this._dioFactory);

  final DioFactory _dioFactory;

  Future<dynamic> _send(String method, String path, {Object? body}) async {
    final dio = await _dioFactory.getDio();
    try {
      final response = await dio.request<dynamic>(
        '${ApiEndPoint.baseUrl}/api/v4/chat$path',
        data: body,
        options: Options(method: method),
      );
      return response.data;
    } on DioException catch (e) {
      throw PatientApiException.fromDio(e);
    }
  }

  @override
  Future<void> hideMessages(int conversationId, List<int> messageIds) => _send(
    'POST',
    '/conversations/$conversationId/messages/hide',
    body: {'message_ids': messageIds},
  );

  @override
  Future<void> makeAdmin(int conversationId, int userId) =>
      _send('PUT', '/conversations/$conversationId/participants/$userId/admin');

  @override
  Future<WhoCanMessage?> whoCanMessage() async {
    final body = await _send('GET', '/message-privacy');
    final data = body is Map ? body['data'] : null;
    return WhoCanMessage.fromValue(data is Map ? data['chat_visibility'] : null);
  }

  @override
  Future<void> setWhoCanMessage(WhoCanMessage choice) => _send(
    'PUT',
    '/message-privacy',
    body: {'chat_visibility': choice.value},
  );
}
