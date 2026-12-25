import 'dart:io';

import 'package:dartz/dartz.dart' show Either, Right;
import 'package:egy_akin/exports.dart';
import 'package:egy_akin/features/chat_room/domain/repositories/chat_room_repo.dart';
import 'package:egy_akin/features/create_group_in_community/domain/usecases/update_group_with_header_and_group_image_usecase.dart';
import 'package:egy_akin/features/create_post_in_community/presentation/pages/create_poll_screen.dart';
import 'package:egy_akin/features/inbox/presentation/cubit/inbox_member_search_cubit.dart';
import 'package:egy_akin/features/inbox/presentation/pages/inbox_group_create_screen.dart';
import 'package:egy_akin/features/send_consultation/presentation/widgets/send_consultation_bottom_cta.dart';
import 'package:egy_akin/injection_container.dart' as di;
import 'package:flutter_test/flutter_test.dart';

// The phone layouts of the forms outside the new look: the main button is off
// until the required things are there, and a line names what is missing.

class _Contact extends Fake implements AddContactUsUsecase {
  final sent = <String>[];

  @override
  Future<Either<Failure, ContactUsModelResponseModelResponse>> execute(
    String message,
  ) async {
    sent.add(message);
    return const Right(ContactUsModelResponseModelResponse(message: 'Thanks'));
  }
}

class _G1 extends Fake implements CreateGroupInCommunityUsecase {}

class _G2 extends Fake implements UpdateGroupTextsInCommunityUsecase {}

class _G3 extends Fake implements UpdateGroupHeaderImageInCommunityUsecase {}

class _G4 extends Fake implements UpdateGroupImageInCommunityUsecase {}

class _G5 extends Fake implements UpdateGroupWithHeaderAndGroupImageUsecase {}

class _P1 extends Fake implements CreatePostWithImageInCommunityUsecase {}

class _P2 extends Fake implements CreatePostWithTextInCommunityUsecase {}

class _P3 extends Fake implements EditPostWithImageInCommunityUsecase {}

class _P4 extends Fake implements EditPostWithTextInCommunityUsecase {}

class _Members extends Fake implements ChatRoomRepository {}

final _directions = ValueVariant<TextDirection>(TextDirection.values.toSet());

Future<void> _pump(
  WidgetTester tester,
  Widget page, {
  List<BlocProvider> providers = const [],
}) async {
  tester.view.physicalSize = const Size(360, 800);
  tester.view.devicePixelRatio = 1;
  addTearDown(tester.view.reset);
  await tester.pumpWidget(
    MultiBlocProvider(
      providers: [
        BlocProvider<ThemeBloc>(create: (_) => ThemeBloc()),
        BlocProvider<LocalizationBloc>(create: (_) => LocalizationBloc()),
        ...providers,
      ],
      child: ScreenUtilInit(
        designSize: const Size(375, 812),
        builder: (_, __) => MaterialApp(
          theme: ThemeData(fontFamily: 'Plex'),
          builder: (context, child) => Directionality(
            textDirection: _directions.currentValue!,
            child: child!,
          ),
          home: page,
        ),
      ),
    ),
  );
  await tester.pump(const Duration(seconds: 1));
  await tester.pump(const Duration(seconds: 1));
}

InkWell _ink(WidgetTester tester, String key) =>
    tester.widget<InkWell>(find.byKey(ValueKey(key)));

void main() {
  // The test font is far wider than a real one: the phone rows overflow in it.
  setUpAll(() async {
    final loader = FontLoader('Plex');
    for (final file in Directory('assets/fonts/ibm_plex').listSync()) {
      if (file is File && file.path.endsWith('.ttf')) {
        loader.addFont(
          file.readAsBytes().then((bytes) => ByteData.sublistView(bytes)),
        );
      }
    }
    await loader.load();
  });

  testWidgets('contact us: Send waits for the message', (tester) async {
    final usecase = _Contact();
    final cubit = ContactUsCubit(usecase);
    addTearDown(cubit.close);
    await _pump(
      tester,
      const ContactUsScreen(),
      providers: [BlocProvider<ContactUsCubit>.value(value: cubit)],
    );
    expect(find.text('Still needed: Content'), findsOneWidget);
    await tester.ensureVisible(find.text(AppStrings.send));
    await tester.tap(find.text(AppStrings.send));
    await tester.pump();
    expect(usecase.sent, isEmpty);

    await tester.enterText(find.byType(EditableText).first, 'A question');
    await tester.pump();
    expect(find.textContaining('Still needed'), findsNothing);
    await tester.ensureVisible(find.text(AppStrings.send));
    await tester.tap(find.text(AppStrings.send));
    await tester.pump();
    expect(usecase.sent, ['A question']);
    await tester.pump(const Duration(seconds: 10));
  }, variant: _directions);

  group('community group', () {
    Future<CreateGroupInCommunityCubit> pump(
      WidgetTester tester, {
      GroupModel? group,
    }) async {
      final cubit = CreateGroupInCommunityCubit(
        _G1(),
        _G2(),
        _G3(),
        _G4(),
        _G5(),
      );
      addTearDown(cubit.close);
      await _pump(
        tester,
        CreateGroupInCommunityScreen(
          currentDoctorModel: const DoctorModel(id: 7),
          homeDataModel: const HomeModelResponse(verified: true),
          isCreateNewGroup: group == null,
          groupModel: group,
        ),
        providers: [
          BlocProvider<CreateGroupInCommunityCubit>.value(value: cubit),
        ],
      );
      return cubit;
    }

    ElevatedButton submit(WidgetTester tester) => tester.widget<ElevatedButton>(
      find.byKey(const ValueKey('group-submit'), skipOffstage: false),
    );

    testWidgets('a new one needs a title, the pictures can wait', (
      tester,
    ) async {
      await pump(tester);
      expect(submit(tester).onPressed, isNull);
      expect(
        find.text('Still needed: Title'),
        findsOneWidget,
      );
      await tester.enterText(find.byType(EditableText).first, 'AKI team');
      await tester.pump();
      expect(find.textContaining('Still needed'), findsNothing);
      expect(submit(tester).onPressed, isNotNull);
      expect(tester.takeException(), isNull);
      await tester.pump(const Duration(seconds: 1));
    }, variant: _directions);

    testWidgets('an edited one is ready from its saved title', (tester) async {
      final cubit = await pump(
        tester,
        group: const GroupModel(
          id: 3,
          name: 'AKI team',
          description: 'Journal club',
          privacy: 'private',
        ),
      );
      expect(submit(tester).onPressed, isNotNull);
      expect(cubit.groupHeaderText, 'AKI team');
      expect(cubit.groupDescriptionText, 'Journal club');
      await tester.enterText(find.byType(EditableText).first, ' ');
      await tester.pump();
      expect(submit(tester).onPressed, isNull);
      expect(find.text('Still needed: Title'), findsOneWidget);
      await tester.pump(const Duration(seconds: 1));
    }, variant: _directions);
  });

  testWidgets('poll: every option needs text, the question does not', (
    tester,
  ) async {
    PollModel? made;
    await _pump(tester, CreatePollScreen(onPollCreated: (poll) => made = poll));
    expect(_ink(tester, 'poll-submit').onTap, isNull);
    expect(find.text('Still needed: Option 1, Option 2'), findsOneWidget);

    final boxes = find.byType(EditableText);
    await tester.enterText(boxes.at(1), 'Yes');
    await tester.pump();
    expect(find.text('Still needed: Option 2'), findsOneWidget);
    await tester.enterText(boxes.at(2), 'No');
    await tester.pump();
    expect(find.textContaining('Still needed'), findsNothing);
    _ink(tester, 'poll-submit').onTap!();
    await tester.pump(const Duration(seconds: 1));
    expect(made?.options, ['Yes', 'No']);
  }, variant: _directions);

  testWidgets('post: Publish waits for words or a photo', (tester) async {
    final cubit = CreatePostInCommunityCubit(_P1(), _P2(), _P3(), _P4());
    addTearDown(cubit.close);
    await _pump(
      tester,
      const CreatePostInCommunityScreen(
        currentDoctorModel: DoctorModel(id: 7, firstName: 'Sara'),
        homeDataModel: HomeModelResponse(verified: true),
      ),
      providers: [BlocProvider<CreatePostInCommunityCubit>.value(value: cubit)],
    );
    expect(_ink(tester, 'composer-submit').onTap, isNull);
    expect(find.text('Still needed: Text or a photo'), findsOneWidget);
    await tester.enterText(find.byType(EditableText).first, 'AKI case');
    await tester.pump();
    expect(_ink(tester, 'composer-submit').onTap, isNotNull);
    expect(find.textContaining('Still needed'), findsNothing);
  }, variant: _directions);

  testWidgets('post edit: ready untouched, follows what is typed', (
    tester,
  ) async {
    final cubit = CreatePostInCommunityCubit(_P1(), _P2(), _P3(), _P4());
    addTearDown(cubit.close);
    await _pump(
      tester,
      const CreatePostInCommunityScreen(
        currentDoctorModel: DoctorModel(id: 7, firstName: 'Sara'),
        homeDataModel: HomeModelResponse(verified: true),
        feed: PostCommunityModel(id: 4, content: 'AKI case', mediaPath: []),
      ),
      providers: [BlocProvider<CreatePostInCommunityCubit>.value(value: cubit)],
    );
    expect(_ink(tester, 'composer-submit').onTap, isNotNull);
    final box = find.byType(EditableText).first;
    await tester.enterText(box, 'AKI case, day 2');
    await tester.pump();
    expect(_ink(tester, 'composer-submit').onTap, isNotNull);
    await tester.enterText(box, '');
    await tester.pump();
    expect(_ink(tester, 'composer-submit').onTap, isNull);
    await tester.enterText(box, 'New words');
    await tester.pump();
    expect(_ink(tester, 'composer-submit').onTap, isNotNull);
  }, variant: _directions);

  testWidgets('chat group: Create waits for a name and members', (
    tester,
  ) async {
    di.sl.registerFactory(() => InboxMemberSearchCubit(_Members()));
    addTearDown(() => di.sl.unregister<InboxMemberSearchCubit>());
    await _pump(
      tester,
      const InboxGroupCreateScreen(
        currentDoctorModel: DoctorModel(id: 7),
        homeDataModel: HomeModelResponse(verified: true),
      ),
    );
    expect(find.text('Still needed: Group name, Members'), findsOneWidget);
    await tester.enterText(find.byType(EditableText).first, 'On call');
    await tester.pump();
    expect(find.text('Still needed: Members'), findsOneWidget);
    expect(tester.takeException(), isNull);
  }, variant: _directions);

  testWidgets('consultation: Send waits for a doctor', (tester) async {
    var sent = 0;
    Widget cta(int count) => Scaffold(
      bottomNavigationBar: SendConsultationBottomCta(
        isDark: false,
        selectedCount: count,
        label: 'Send',
        readyTitle: 'Ready',
        onPressed: () => sent++,
      ),
    );
    await _pump(tester, cta(0));
    await tester.tap(find.text('Send'));
    expect(sent, 0);
    expect(find.text(AppStrings.chooseAtLeastOneDoctor), findsOneWidget);
    await _pump(tester, cta(1));
    await tester.tap(find.text('Send'));
    expect(sent, 1);
  }, variant: _directions);
}
