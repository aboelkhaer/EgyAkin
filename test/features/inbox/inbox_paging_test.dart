import 'package:dartz/dartz.dart' hide State;
import 'package:egy_akin/exports.dart';
import 'package:egy_akin/features/chat/data/models/chat_api_models.dart';
import 'package:egy_akin/features/chat/data/services/chat_realtime_service.dart';
import 'package:egy_akin/features/chat_room/domain/repositories/chat_room_repo.dart';
import 'package:egy_akin/features/inbox/data/models/get_inbox_model_response.dart';
import 'package:egy_akin/features/inbox/domain/usecases/get_inbox_usecase.dart';
import 'package:egy_akin/features/inbox/presentation/cubit/inbox_cubit.dart';
import 'package:egy_akin/features/inbox/presentation/cubit/inbox_state.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:intl/date_symbol_data_local.dart';
import 'package:shared_preferences/shared_preferences.dart';

class _Realtime extends Fake implements ChatRealtimeService {
  @override
  Stream<ChatRealtimeEvent> get events => const Stream.empty();

  @override
  dynamic noSuchMethod(Invocation invocation) =>
      invocation.memberName == #appOnlineUserIds
      ? <int>{}
      : invocation.isGetter
      ? false
      : invocation.memberName == #isUserAppOnline
      ? false
      : Future<void>.value();
}

class _Rooms extends Fake implements ChatRoomRepository {
  Completer<void>? hold;

  @override
  Future<Either<Failure, ChatEnvelopeModel>> setConversationArchive({
    required int contextId,
    required String chatType,
    required bool archived,
  }) async {
    await hold?.future;
    return Left(Failure(403, 'No'));
  }

  @override
  dynamic noSuchMethod(Invocation invocation) =>
      Future<Either<Failure, Never>>.value(Left(Failure(500, 'Not here')));
}

/// The server's list: chat ids, the most active first.
class _Inbox extends Fake implements GetInboxUsecase {
  List<int> main = [];
  List<int> archived = [];
  bool broken = false;

  /// What the server says of a chat for this doctor; null says nothing.
  List<int>? pinned;
  List<int> muted = [];
  Completer<void>? hold;
  final asked = <String>[];

  @override
  Future<Either<Failure, GetInboxModelResponse>> execute(
    GetInboxParams input,
  ) async {
    asked.add('${input.archived == 1 ? 'archived' : 'main'} ${input.page}');
    final ids = input.archived == 1 ? archived : main;
    final start = (input.page - 1) * input.perPage;
    final page = ids.skip(start).take(input.perPage).toList();
    await hold?.future;
    if (broken) return Left(Failure(500, 'No'));
    return Right(
      GetInboxModelResponse.fromJson({
        'value': true,
        'data': {
          'items': [
            for (final id in page)
              {
                'source': 'chat',
                'chat_type': 'private',
                'context_id': id,
                'id': id,
                'title': 'Doctor $id',
                if (pinned case final pinned?) ...{
                  'is_pinned': pinned.contains(id),
                  'is_muted': muted.contains(id),
                },
                // Higher id, more active.
                'last_activity_at': DateTime.utc(
                  2026,
                ).add(Duration(minutes: id)).toIso8601String(),
              },
          ],
          'meta': {
            'current_page': input.page,
            'per_page': input.perPage,
            'last_page': (ids.length / input.perPage).ceil().clamp(1, 99),
            'total': ids.length,
          },
        },
      }),
    );
  }
}

List<int> _down(int from, int to) => [for (var i = from; i >= to; i--) i];

void main() {
  late _Inbox inbox;
  late _Rooms rooms;
  late InboxCubit cubit;

  setUpAll(initializeDateFormatting);
  setUp(() async {
    TestWidgetsFlutterBinding.ensureInitialized();
    SharedPreferences.setMockInitialValues({});
    inbox = _Inbox();
    rooms = _Rooms();
    cubit = InboxCubit(inbox, _Realtime(), rooms);
  });
  tearDown(() async {
    cubit.clearForSignOut();
    await cubit.close();
  });

  List<int?> shown() => cubit.state.maybeMap(
    loaded: (s) => [for (final t in s.threads) t.contextId],
    orElse: () => const [],
  );
  bool loadingMore() => cubit.state.maybeMap(
    loaded: (s) => s.isLoadingMore,
    orElse: () => false,
  );
  List<int?> archived() => [
    for (final t in cubit.archivedThreads) t.contextId,
  ];

  test('a background refresh keeps the pages already scrolled to', () async {
    inbox.main = _down(150, 101);
    await cubit.loadInbox(refresh: true);
    await cubit.loadMore();
    expect(shown(), _down(150, 111));

    // Chat 105 got a message, and 145 was archived on another phone.
    inbox.main = [160, ..._down(150, 146), ..._down(144, 101)];
    await cubit.silentRefresh(bypassThrottle: true);
    expect(shown(), [160, ..._down(150, 146), ..._down(144, 111)]);

    await cubit.loadMore();
    expect(inbox.asked.last, 'main 3');
    expect(shown(), inbox.main);
  });

  test('a list that fits one page is replaced by the refresh', () async {
    inbox.main = _down(150, 101);
    await cubit.loadInbox(refresh: true);
    await cubit.loadMore();
    inbox.main = _down(150, 141);
    await cubit.silentRefresh(bypassThrottle: true);
    expect(shown(), _down(150, 141));
  });

  test('a chat that slid to the next page is not shown twice', () async {
    inbox.main = _down(150, 101);
    await cubit.loadInbox(refresh: true);
    inbox.main = [160, ..._down(150, 101)];
    await cubit.loadMore();
    expect(shown(), _down(150, 112));
  });

  test('a refresh while the next page loads does not leave it loading', () async {
    inbox.main = _down(150, 101);
    await cubit.loadInbox(refresh: true);
    inbox.hold = Completer<void>();
    final more = cubit.loadMore();
    final refresh = cubit.silentRefresh(bypassThrottle: true);
    inbox.broken = true;
    inbox.hold!.complete();
    await Future.wait([more, refresh]);
    expect(loadingMore(), isFalse);

    inbox
      ..broken = false
      ..hold = null;
    await cubit.loadMore();
    expect(inbox.asked.last, 'main 2');
    expect(shown(), _down(150, 111));
  });

  test('archived chats are read page by page and stay after a refresh', () async {
    inbox.archived = _down(150, 101);
    await cubit.loadArchivedThreads();
    expect(archived(), hasLength(20));
    expect(cubit.hasMoreArchived, isTrue);

    await cubit.loadMoreArchivedThreads();
    await cubit.loadArchivedThreads();
    expect(archived(), _down(150, 111));

    await cubit.loadMoreArchivedThreads();
    expect(archived(), _down(150, 101));
    expect(cubit.hasMoreArchived, isFalse);
    final asked = inbox.asked.length;
    await cubit.loadMoreArchivedThreads();
    expect(inbox.asked, hasLength(asked));
  });

  test('after chats left the list the next ones are not skipped', () async {
    inbox.archived = _down(150, 101);
    await cubit.loadArchivedThreads();
    // Three were taken out of the archive here, so the rest moved up.
    for (final id in [150, 149, 148]) {
      cubit.removeThreadsMatching(contextId: id, chatType: 'private');
    }
    inbox.archived = _down(147, 101);
    await cubit.loadMoreArchivedThreads();
    await cubit.loadMoreArchivedThreads();
    await cubit.loadMoreArchivedThreads();
    expect(archived(), _down(147, 101));
  });

  test('a page that fails can be asked for again', () async {
    inbox.archived = _down(150, 101);
    await cubit.loadArchivedThreads();
    inbox.broken = true;
    await cubit.loadMoreArchivedThreads();
    inbox.broken = false;
    expect(archived(), hasLength(20));
    await cubit.loadMoreArchivedThreads();
    expect(inbox.asked.sublist(1), ['archived 2', 'archived 2']);
    expect(archived(), hasLength(40));
  });

  test('a refused archive puts its row back and keeps what came in '
      'meanwhile', () async {
    inbox.main = _down(3, 1);
    await cubit.loadInbox(refresh: true);
    rooms.hold = Completer<void>();
    final row = cubit.state.maybeMap(
      loaded: (s) => s.threads[1],
      orElse: () => throw StateError('not loaded'),
    );
    final archiving = cubit.archiveThread(row);
    expect(shown(), [3, 1]);
    inbox.main = [9, 3, 1];
    await cubit.silentRefresh(bypassThrottle: true);
    rooms.hold!.complete();
    expect(await archiving, isFalse);
    expect(shown().toSet(), {9, 3, 2, 1});
    expect(shown(), hasLength(4));
  });

  test('pinned and muted are what the server says, also after a change on '
      'another device', () async {
    inbox
      ..main = _down(3, 1)
      ..pinned = [1]
      ..muted = [2];
    await cubit.loadInbox(refresh: true);
    ({List<int?> pinned, List<int?> muted}) marks() => cubit.state.maybeMap(
      loaded: (s) => (
        pinned: [for (final t in s.threads) if (t.isPinned) t.contextId],
        muted: [for (final t in s.threads) if (t.isMuted) t.contextId],
      ),
      orElse: () => (pinned: const [], muted: const []),
    );
    expect(shown().first, 1);
    expect(marks().pinned, [1]);
    expect(marks().muted, [2]);

    inbox
      ..pinned = []
      ..muted = [];
    await cubit.silentRefresh(bypassThrottle: true);
    expect(marks().pinned, isEmpty);
    expect(marks().muted, isEmpty);
  });
}
