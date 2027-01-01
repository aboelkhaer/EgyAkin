import 'package:dartz/dartz.dart' hide State;
import 'package:egy_akin/exports.dart';
import 'package:egy_akin/features/chat/data/api/chat_v4_api.dart';
import 'package:egy_akin/features/chat/data/mappers/chat_mappers.dart';
import 'package:egy_akin/features/chat/data/models/chat_api_models.dart';
import 'package:egy_akin/features/chat/data/services/chat_block_service.dart';
import 'package:egy_akin/features/chat/presentation/pages/who_can_message_page.dart';
import 'package:egy_akin/features/chat_room/domain/repositories/chat_room_repo.dart';
import 'package:egy_akin/features/chat_room/presentation/models/chat_message_item.dart';
import 'package:egy_akin/features/chat_room/presentation/pages/chat_forward_picker_screen.dart';
import 'package:egy_akin/features/chat_room/presentation/pages/chat_info_screen.dart';
import 'package:egy_akin/features/chat_room/presentation/widgets/chat_delete_messages_sheet.dart';
import 'package:egy_akin/features/community/data/community_api.dart';
import 'package:egy_akin/features/inbox/data/models/inbox_thread.dart';
import 'package:egy_akin/features/inbox/presentation/cubit/inbox_cubit.dart';
import 'package:egy_akin/features/inbox/presentation/cubit/inbox_state.dart';
import 'package:egy_akin/features/v4_doctor_profile/data/doctor_profile_models.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:shared_preferences/shared_preferences.dart';

import '../desktop_harness.dart';

class _Rooms extends Fake implements ChatRoomRepository {
  final calls = <String>[];
  final clientIds = <String?>[];
  String? refusedType;

  @override
  Future<Either<Failure, ChatMessageEnvelopeModelResponse>> forwardMessage({
    required int conversationId,
    required int messageId,
    required String chatType,
    required int contextId,
    String? clientId,
  }) async {
    clientIds.add(clientId);
    calls.add('$messageId > $chatType $contextId');
    return chatType == refusedType
        ? Left(Failure(403, 'Refused'))
        : const Right(ChatMessageEnvelopeModelResponse(value: true));
  }

  @override
  Future<Either<Failure, ChatConversationEnvelopeModelResponse>>
  getConversation({
    required int contextId,
    required String chatType,
  }) async => const Right(
    ChatConversationEnvelopeModelResponse(
      value: true,
      data: ChatConversationModel(
        id: 5,
        name: 'Night shift',
        myRole: 'admin',
        participants: [
          ChatUserModel(id: 7, name: 'Mona', lname: 'Fathy', role: 'admin'),
          ChatUserModel(id: 8, name: 'Tarek', lname: 'Zaki', role: 'member'),
        ],
      ),
    ),
  );

  @override
  Future<Either<Failure, ChatEnvelopeModel>> leaveConversation({
    required int contextId,
    required String chatType,
  }) async {
    calls.add('leave $contextId');
    return const Right(ChatEnvelopeModel(value: true));
  }
}

class _V4 extends Fake implements ChatV4Api {
  _V4(this.calls);

  final List<String> calls;
  WhoCanMessage? saved = WhoCanMessage.doctors;

  @override
  Future<void> makeAdmin(int conversationId, int userId) async =>
      calls.add('admin $userId in $conversationId');

  @override
  Future<WhoCanMessage?> whoCanMessage() async => saved;

  @override
  Future<void> setWhoCanMessage(WhoCanMessage choice) async =>
      calls.add('who ${choice.value}');
}

class _People extends Fake implements CommunityApi {
  @override
  Future<List<DoctorCard>> people(String query) async => const [
    DoctorCard(id: 21, fullName: 'Nour Hassan', verified: true),
    DoctorCard(id: 22, fullName: 'Nour Member'),
  ];
}

InboxThread _thread(
  int id,
  String title,
  String type, {
  bool verified = false,
}) => InboxThread(
  id: '$id',
  title: title,
  subtitle: '',
  preview: 'Hello',
  timeLabel: '9:00',
  initials: 'AB',
  kind: type == 'private'
      ? InboxThreadKind.doctor
      : InboxThreadKind.group,
  filter: InboxFilter.all,
  source: 'chat',
  chatType: type,
  contextId: id,
  conversationId: id + 100,
  counterpartUserId: type == 'private' ? id : null,
  isVerified: verified,
);

class _Inbox extends Cubit<InboxState> implements InboxCubit {
  _Inbox()
    : super(
        InboxState.loaded(
          threads: [
            _thread(1, 'Sara Elhosary', 'private', verified: true),
            _thread(2, 'Omar Member', 'private'),
            _thread(3, 'Night shift', 'group'),
          ],
          counts: null,
          filter: InboxFilter.all,
          isLastPage: true,
          currentPage: 1,
        ),
      );

  @override
  dynamic noSuchMethod(Invocation invocation) =>
      invocation.memberName == #refresh ? Future<void>.value() : null;
}

class _Blocks extends Fake implements ChatBlockService {
  @override
  bool isBlocked(int? userId) => userId == 2 || userId == 21;
}

Finder _key(Object key) =>
    find.byKey(key is String ? Key(key) : key as Key, skipOffstage: false);
Finder _value(String key) => find.byKey(ValueKey(key));

void main() {
  late _Rooms rooms;
  late _V4 v4;

  setUp(() {
    SharedPreferences.setMockInitialValues({});
    rooms = _Rooms();
    v4 = _V4(rooms.calls);
    sl
      ..registerSingleton<ChatRoomRepository>(rooms)
      ..registerSingleton<ChatV4Api>(v4)
      ..registerSingleton<CommunityApi>(_People())
      ..registerSingleton<InboxCubit>(_Inbox());
  });
  tearDown(() => sl.reset());

  ChatMessageItem message({
    String id = '50',
    bool mine = true,
    int minutesAgo = 1,
    String text = 'Creatinine 4.2',
    List<ChatAttachmentItem> files = const [],
  }) => ChatMessageItem(
    id: id,
    text: text,
    timeLabel: '9:00',
    isOutgoing: mine,
    createdAt: DateTime.now().subtract(Duration(minutes: minutesAgo)),
    attachments: files,
  );

  test('a message goes from everyone in its first hour only', () {
    expect(message(minutesAgo: 59).canDeleteForEveryone, isTrue);
    expect(message(minutesAgo: 61).canDeleteForEveryone, isFalse);
    expect(message(mine: false).canDeleteForEveryone, isFalse);
    expect(message(minutesAgo: 14).canEdit, isTrue);
    expect(message(minutesAgo: 16).canEdit, isFalse);
    expect(message(minutesAgo: 16).editTimeOver, isTrue);
  });

  test('a file sent without words has nothing to copy', () {
    const file = ChatAttachmentItem(type: 'file', originalName: 'labs.pdf');
    expect(message(text: '[File]', files: [file]).typedWords, isNull);
    expect(message(text: 'See this', files: [file]).typedWords, 'See this');
  });

  test('a found file reads as its name', () {
    const hit = ChatMessageSearchHit(
      content: '[File: labs.pdf]',
      fileNames: ['labs.pdf'],
    );
    expect(ChatMappers.searchHitWords(hit), '');
    expect(ChatMappers.searchHitFiles(hit), 'labs.pdf');
  });

  Future<void> forward(WidgetTester tester, String from) => pumpDesktop(
    tester,
    Builder(
      builder: (context) => TextButton(
        onPressed: () => Navigator.of(context).push(
          MaterialPageRoute<void>(
            builder: (_) => BlocProvider<InboxCubit>.value(
              value: sl<InboxCubit>(),
              child: ChatForwardPickerScreen(
                currentDoctorModel: const DoctorModel(id: 7),
                homeDataModel: const HomeModelResponse(verified: true),
                messages: [message()],
                sourceConversationId: 9,
                excludeChatType: from,
                excludeContextId: 77,
              ),
            ),
          ),
        ),
        child: const Text('Open'),
      ),
    ),
  );

  testWidgets('forward: choose two, see the names, then send', (tester) async {
    await forward(tester, 'private');
    await tester.tap(find.text('Open'));
    await tester.pumpAndSettle();
    expect(_key('forward-case-warning'), findsNothing);
    expect(_key('forward-send'), findsNothing);

    await tester.tap(_value('forward-private:2'));
    await tester.tap(_value('forward-group:3'));
    await tester.pumpAndSettle();
    expect(rooms.calls, isEmpty);
    expect(find.text('Send to Omar Member, Night shift'), findsOneWidget);

    await tester.tap(_key('forward-send'));
    await tester.pumpAndSettle();
    expect(rooms.calls, ['50 > private 2', '50 > group 3']);
    expect(find.byType(ChatForwardPickerScreen), findsNothing);
    await tester.pump(const Duration(seconds: 5));
  }, variant: desktopWidths);

  testWidgets('forward: a refused one stays chosen, with the reason', (
    tester,
  ) async {
    rooms.refusedType = 'group';
    await forward(tester, 'private');
    await tester.tap(find.text('Open'));
    await tester.pumpAndSettle();
    await tester.tap(_value('forward-private:2'));
    await tester.tap(_value('forward-group:3'));
    await tester.pumpAndSettle();
    await tester.tap(_key('forward-send'));
    await tester.pumpAndSettle();
    expect(find.text('Send to Night shift'), findsOneWidget);
    await tester.pump(const Duration(seconds: 5));

    // Pressed again: the server knows it is the same message.
    await tester.tap(_key('forward-send'));
    await tester.pumpAndSettle();
    expect(rooms.clientIds, hasLength(3));
    expect(rooms.clientIds.first, isNotNull);
    expect(rooms.clientIds.toSet(), hasLength(1));
    await tester.pump(const Duration(seconds: 5));
  }, variant: desktopWidths);

  testWidgets('forward: nobody I blocked is offered', (tester) async {
    sl.registerSingleton<ChatBlockService>(_Blocks());
    await forward(tester, 'private');
    await tester.tap(find.text('Open'));
    await tester.pumpAndSettle();
    expect(_value('forward-private:1'), findsOneWidget);
    expect(_value('forward-private:2'), findsNothing);

    await tester.enterText(_key('forward-search'), 'nour');
    await tester.pump(const Duration(milliseconds: 400));
    await tester.pumpAndSettle();
    expect(_value('forward-private:21'), findsNothing);
    expect(_value('forward-private:22'), findsOneWidget);
  });

  testWidgets('forward from a case: doctors only, any doctor by name', (
    tester,
  ) async {
    await forward(tester, ChatApiType.caseGroup);
    await tester.tap(find.text('Open'));
    await tester.pumpAndSettle();
    expect(_key('forward-case-warning'), findsOneWidget);
    expect(_value('forward-private:1'), findsOneWidget);
    expect(_value('forward-private:2'), findsNothing);
    expect(_value('forward-group:3'), findsNothing);

    await tester.enterText(_key('forward-search'), 'nour');
    await tester.pump(const Duration(milliseconds: 400));
    await tester.pumpAndSettle();
    expect(_value('forward-private:21'), findsOneWidget);
    expect(_value('forward-private:22'), findsNothing);
    expect(tester.takeException(), isNull);
  }, variant: desktopWidths);

  testWidgets('delete asks from whom, and says why not from everyone', (
    tester,
  ) async {
    final chosen = <ChatDeleteChoice?>[];
    late BuildContext page;
    await pumpDesktop(
      tester,
      Builder(
        builder: (context) {
          page = context;
          return const SizedBox();
        },
      ),
    );
    unawaited(
      showChatDeleteMessagesSheet(
        context: page,
        messages: [
          message(),
          message(id: '51', mine: false),
        ],
      ).then(chosen.add),
    );
    await tester.pumpAndSettle();
    expect(
      find.textContaining('1 will be deleted for everyone, 1 only for you.'),
      findsOneWidget,
    );
    await tester.tap(_value('chat-delete-everyone'));
    await tester.pumpAndSettle();
    expect(chosen, [ChatDeleteChoice.forEveryone]);

    unawaited(
      showChatDeleteMessagesSheet(
        context: page,
        messages: [message(minutesAgo: 90)],
      ).then(chosen.add),
    );
    await tester.pumpAndSettle();
    expect(
      find.textContaining(AppStrings.deleteForEveryoneTime),
      findsOneWidget,
    );
    expect(_value('chat-delete-everyone'), findsNothing);
  }, variant: desktopWidths);

  testWidgets('who can message me is saved at the press', (tester) async {
    await pumpDesktop(tester, WhoCanMessagePage(api: v4));
    await tester.pumpAndSettle();
    expect(_value('who-can-message-users_only'), findsNothing);
    await tester.tap(_value('who-can-message-nobody'));
    await tester.pumpAndSettle();
    expect(rooms.calls, ['who nobody']);
    await tester.pump(const Duration(seconds: 5));
  }, variant: desktopWidths);

  testWidgets('the only admin names the next one, then leaves', (tester) async {
    await pumpDesktop(
      tester,
      const ChatInfoScreen(
        currentDoctorModel: DoctorModel(id: 7),
        homeDataModel: HomeModelResponse(verified: true),
        displayName: 'Night shift',
        chatType: 'group',
        contextId: 5,
        conversationId: 5,
        isGroup: true,
      ),
    );
    await tester.pumpAndSettle();
    // My own row has no menu: nobody removes themselves.
    expect(find.text(AppStrings.you), findsOneWidget);
    expect(_value('member-menu-7'), findsNothing);
    expect(_value('member-menu-8'), findsOneWidget);

    await tester.ensureVisible(find.text(AppStrings.leaveGroup));
    await tester.tap(find.text(AppStrings.leaveGroup));
    await tester.pumpAndSettle();
    expect(find.text('Still needed: The next admin'), findsOneWidget);
    await tester.tap(_value('next-admin-8'));
    await tester.pumpAndSettle();
    await tester.tap(_key('leave-with-next-admin'));
    await tester.pumpAndSettle();
    expect(rooms.calls, ['admin 8 in 5', 'leave 5']);
  }, variant: desktopWidths);
}
