import 'package:dartz/dartz.dart' hide State;
import 'package:egy_akin/exports.dart';
import 'package:egy_akin/features/chat/data/models/chat_api_models.dart';
import 'package:egy_akin/features/chat_room/domain/repositories/chat_room_repo.dart';
import 'package:egy_akin/features/v4_invites/data/doctor_invite.dart';
import 'package:egy_akin/features/v4_invites/data/my_invite_store.dart';
import 'package:egy_akin/features/v4_mentions/data/mention.dart';
import 'package:egy_akin/features/v4_mentions/data/mention_source.dart';
import 'package:egy_akin/features/v4_mentions/presentation/mention_fields.dart';
import 'package:egy_akin/features/v4_mentions/presentation/mention_list.dart';
import 'package:egy_akin/features/v4_mentions/presentation/mention_picker.dart';
import 'package:egy_akin/features/v4_patient_api/patient_api_exception.dart';
import 'package:egy_akin/features/v4_patient_api/patient_api_switch.dart';
import 'package:flutter_test/flutter_test.dart';

import 'mention_fakes.dart';

void main() {
  late FakeChatSearch chat;
  late FakeInviteApi invites;
  late HashtagTextEditingController text;
  late List<String> inserted;

  setUp(() {
    PatientApiSwitch.apply(4);
    chat = FakeChatSearch();
    invites = FakeInviteApi();
    text = HashtagTextEditingController(hashtagStyle: const TextStyle());
    inserted = [];
  });
  tearDown(() => PatientApiSwitch.apply(3));

  Future<MentionPicker> pump(
    WidgetTester tester, {
    MentionSource? source,
  }) async {
    final picker = MentionPicker(
      text: text,
      source: source ?? AllDoctorsMentions(chat, MyInviteStore(invites)),
      onInserted: inserted.add,
    );
    addTearDown(picker.dispose);
    await tester.pumpWidget(
      MultiBlocProvider(
        providers: [
          BlocProvider(create: (_) => ThemeBloc()),
          BlocProvider(create: (_) => LocalizationBloc()),
        ],
        child: MaterialApp(
          home: Scaffold(
            body: Column(
              children: [
                MentionKeys(
                  picker: picker,
                  child: TextField(controller: text, maxLines: 4),
                ),
                MentionList(picker: picker),
              ],
            ),
          ),
        ),
      ),
    );
    return picker;
  }

  Future<void> type(WidgetTester tester, String value) async {
    await tester.enterText(find.byType(TextField), value);
    await tester.pump(const Duration(milliseconds: 350));
    await tester.pump();
  }

  Finder person(int id) => find.byKey(ValueKey('mention-$id'));

  testWidgets('typing @ and two letters offers doctors; a tap names one', (
    tester,
  ) async {
    await pump(tester);
    await type(tester, 'Hi @m');
    expect(chat.asked, isEmpty);
    await type(tester, 'Hi @mo');
    expect(chat.asked, ['mo']);
    expect(person(71), findsOneWidget);
    expect(find.text('Nephrology · Mansoura'), findsOneWidget);

    await tester.tap(person(71));
    await tester.pump();
    expect(text.text, 'Hi @Mona Fathy ');
    expect(text.written.sent, 'Hi @[71]');
    expect(inserted, ['Hi @Mona Fathy ']);
    expect(find.byType(ListView), findsNothing);
    await tester.pump(const Duration(seconds: 1));
    expect(find.byType(ListView), findsNothing);
  });

  testWidgets('a whole name is looked up by one word and checked here', (
    tester,
  ) async {
    await pump(tester);
    await type(tester, '@Mona Fat');
    expect(chat.asked, ['Mona']);
    expect(person(71), findsOneWidget);
    expect(person(72), findsNothing);
    await type(tester, '@Mona is here now');
    expect(find.byType(ListView), findsNothing);
  });

  testWidgets('arrows and Enter pick, Esc closes until the next @', (
    tester,
  ) async {
    await pump(tester);
    await type(tester, '@mona');
    await tester.sendKeyEvent(LogicalKeyboardKey.arrowDown);
    await tester.sendKeyEvent(LogicalKeyboardKey.enter);
    await tester.pump();
    expect(text.mentions.single.userId, 72);

    await type(tester, '${text.text}and @mon');
    expect(person(71), findsOneWidget);
    await tester.sendKeyEvent(LogicalKeyboardKey.escape);
    await tester.pump();
    expect(find.byType(ListView), findsNothing);
    await type(tester, '${text.text}a');
    expect(find.byType(ListView), findsNothing);
    await type(tester, '${text.text} @mona');
    expect(person(71), findsOneWidget);
  });

  testWidgets('an e-mail address is not a mention', (tester) async {
    await pump(tester);
    await type(tester, 'write to me.x@mona');
    expect(chat.asked, isEmpty);
  });

  testWidgets('nobody is offered on a server before v4.1', (tester) async {
    invites.failure = PatientApiFailure.notFound;
    await pump(tester);
    await type(tester, '@mona');
    await type(tester, '@mona f');
    expect(find.byType(ListView), findsNothing);
    expect(chat.asked, isEmpty);
    expect(invites.mineCalls, 1);
  });

  testWidgets('a failed check is tried again at the next letters', (
    tester,
  ) async {
    invites.failure = PatientApiFailure.offline;
    await pump(tester);
    await type(tester, '@mon');
    expect(find.byType(ListView), findsNothing);
    invites.failure = null;
    await type(tester, '@mona');
    expect(person(71), findsOneWidget);
  });

  testWidgets('no more than 20 doctors in one text', (tester) async {
    await pump(tester);
    final names = [
      for (var i = 0; i < 20; i++)
        Mention(userId: i + 1, text: '@D${100 + i}', start: i * 6),
    ];
    text.writeAgain('${names.map((m) => m.text).join(' ')} ', names);
    expect(text.mentions, hasLength(20));
    await type(tester, '${text.text}@mona');
    expect(chat.asked, isEmpty);
  });

  testWidgets('a group chat offers its members at once, without me', (
    tester,
  ) async {
    await pump(
      tester,
      source: ChatMembersMentions(
        members: () => const [
          ChatUserModel(id: 1, name: 'Me'),
          ChatUserModel(id: 71, name: 'Mona', lname: 'Fathy'),
          ChatUserModel(id: 5, name: 'Ali'),
        ],
        myId: 1,
        support: MyInviteStore(invites),
      ),
    );
    await type(tester, '@');
    expect(person(1), findsNothing);
    expect(person(71), findsOneWidget);
    expect(person(5), findsOneWidget);
    await type(tester, '@al');
    expect(person(71), findsNothing);
    expect(chat.asked, isEmpty);
  });

  test('signing out forgets the invite and what the server can do', () async {
    final store = MyInviteStore(invites);
    expect(await store.hasV41(), isTrue);
    store.clear();
    expect(store.value, isNull);
    expect(await store.hasV41(), isTrue);
    expect(invites.mineCalls, 2);
    // An answer to the doctor who left is not kept.
    store.clear();
    final late = store.load();
    store.clear();
    await late;
    expect(store.value, isNull);
    expect(store, isA<ValueNotifier<DoctorInvite?>>());
  });

  test('a failed search offers nobody and is asked again', () async {
    final source = AllDoctorsMentions(chat, MyInviteStore(invites));
    chat.answer = Left(Failure(500, 'down'));
    expect(await source.find('mona'), isEmpty);
    chat.answer = null;
    expect(await source.find('mona'), hasLength(2));
    expect(chat, isA<ChatRoomRepository>());
  });
}
