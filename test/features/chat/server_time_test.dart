import 'package:egy_akin/features/chat/data/mappers/chat_mappers.dart';
import 'package:egy_akin/features/chat/data/mappers/server_time.dart';
import 'package:egy_akin/features/chat/data/models/chat_conversations_list_models.dart';
import 'package:egy_akin/features/inbox/data/models/get_inbox_model_response.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:intl/date_symbol_data_local.dart';

void main() {
  // An older chat shows its date, in the words of the app's language.
  setUpAll(initializeDateFormatting);

  test('a time without an offset is read as Egypt time', () {
    // The value the inbox sent beside a message of 21:49:31Z.
    expect(
      serverTimeWithOffset('2026-12-21 23:49:31'),
      '2026-12-21T21:49:31.000Z',
    );
    expect(
      serverTimeWithOffset('2026-07-01 12:00:00'),
      '2026-07-01T09:00:00.000Z',
    );
  });

  test('summer time runs from the last Friday of April to the end of the last '
      'Thursday of October', () {
    String? at(String value) => serverTimeWithOffset(value)?.substring(0, 16);
    expect(at('2026-04-23 12:00:00'), '2026-04-23T10:00');
    expect(at('2026-04-24 12:00:00'), '2026-04-24T09:00');
    expect(at('2026-10-29 12:00:00'), '2026-10-29T09:00');
    expect(at('2026-10-30 12:00:00'), '2026-10-30T10:00');
  });

  test('a time with an offset, and what is not a time, stay as they are', () {
    for (final value in [
      '2026-12-21T21:49:31.000000Z',
      '2026-12-21T23:49:31+02:00',
      'yesterday',
      '',
      null,
    ]) {
      expect(serverTimeWithOffset(value), value);
    }
  });

  test('both chat lists keep the moment, whatever the device time zone', () {
    final inbox = ChatMappers.toInboxThread(
      InboxItemModel.fromJson(const {
        'source': 'chat',
        'id': 1,
        'chat_type': 'private',
        'title': 'Dr A',
        'last_activity_at': '2026-12-21 23:49:31',
      }),
    );
    final list = ChatMappers.conversationToInboxThread(
      ChatConversationListItemModel.fromJson(const {
        'id': 1,
        'type': 'private',
        'title': 'Dr A',
        'updated_at': '2026-12-21 23:49:31',
      }),
    );
    for (final thread in [inbox, list]) {
      expect(
        DateTime.parse(thread.lastActivityAt!),
        DateTime.utc(2026, 12, 21, 21, 49, 31),
      );
    }
  });
}
