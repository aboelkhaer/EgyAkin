import 'dart:async';

import 'package:dartz/dartz.dart' hide State;
import 'package:egy_akin/app/shared/functions/permissions_helper.dart';
import 'package:egy_akin/exports.dart';
import 'package:egy_akin/features/agreements/agreements.dart';
import 'package:egy_akin/features/community/data/polls_api.dart';
import 'package:egy_akin/features/community/presentation/poll_rules.dart';
import 'package:egy_akin/features/community/presentation/poll_votes.dart';
import 'package:egy_akin/features/community/presentation/widgets/poll_option_tile.dart';
import 'package:egy_akin/features/create_post_in_community/data/models/create_post_in_community_model_response.dart';
import 'package:egy_akin/features/create_post_in_community/data/models/edit_post_in_community_model_response.dart';
import 'package:egy_akin/features/create_post_in_community/data/models/poll_model.dart';
import 'package:egy_akin/features/create_post_in_community/presentation/pages/create_poll_screen.dart';
import 'package:egy_akin/features/v4_patient_api/patient_api_exception.dart';
import 'package:flutter_test/flutter_test.dart';

import '../v4_cases/cases_harness.dart';

Map<String, dynamic> _poll({
  List<int> votes = const [2, 1],
  Set<int> mine = const {},
  bool many = false,
  bool names = false,
  bool add = false,
  int? voters,
}) => {
  'id': 9,
  'question': 'Start dialysis?',
  'allow_multiple_choice': many,
  'allow_add_options': add,
  'show_names': names,
  'voters_count': voters ?? votes.fold<int>(0, (a, b) => a + b),
  'options': [
    for (final (i, count) in votes.indexed)
      {
        'id': i + 1,
        'poll_id': 9,
        'option_text': 'Choice ${i + 1}',
        'votes_count': count,
        'is_voted': mine.contains(i + 1),
      },
  ],
};

PostCommunityModel _post(Map<String, dynamic> poll, {bool locked = false}) =>
    PostCommunityModel.fromJson({
      'id': 3,
      'content': 'A question',
      'media_path': <String>[],
      'poll': poll,
      if (locked) ...{'is_case': true, 'case_card_locked': true},
    });

class _Api implements PollsApi {
  final calls = <String>[];
  Object? error;
  Completer<void>? hold;
  Map<String, dynamic> answer = _poll();

  Future<PollModelResponse> _answer(String call) async {
    calls.add(call);
    await hold?.future;
    if (error case final error?) throw error;
    return PollModelResponse.fromJson(answer);
  }

  @override
  Future<PollModelResponse> vote(
    int pollId,
    int optionId, {
    required bool voted,
  }) => _answer('vote $pollId $optionId $voted');

  @override
  Future<PollModelResponse> addOption(int pollId, String text) =>
      _answer('add $pollId $text');
}

class _F1 extends Fake implements CreatePostWithImageInCommunityUsecase {}

class _Create extends Fake implements CreatePostWithTextInCommunityUsecase {
  final sent = <CreatePostWithTextInCommunityUsecaseInput>[];

  @override
  Future<Either<Failure, CreatePostInCommunityModelResponse>> execute(
    CreatePostWithTextInCommunityUsecaseInput input,
  ) async {
    sent.add(input);
    return Left(Failure(422, 'no'));
  }
}

class _F3 extends Fake implements EditPostWithImageInCommunityUsecase {}

class _Edit extends Fake implements EditPostWithTextInCommunityUsecase {
  final sent = <EditPostWithTextInCommunityUsecaseInput>[];

  @override
  Future<Either<Failure, EditPostInCommunityModelResponse>> execute(
    EditPostWithTextInCommunityUsecaseInput input,
  ) async {
    sent.add(input);
    return Left(Failure(422, 'no'));
  }
}

void main() {
  late _Api api;

  setUp(() {
    api = _Api();
    PollVotes.clear();
    Agreements.assumeAgreed = true;
    PermissionHelper.setGrantedForTest(AppPermissions.values.toSet());
  });
  tearDown(() {
    Agreements.assumeAgreed = false;
    PermissionHelper.setGrantedForTest(const {});
  });

  Future<void> pump(WidgetTester tester, List<PostCommunityModel> posts) =>
      pumpCases(
        tester,
        Scaffold(
          body: ListView(
            children: [
              for (final post in posts)
                ViewPollWidget(
                  feed: post,
                  currentDoctorModel: doctor,
                  homeDataModel: home,
                  api: api,
                ),
            ],
          ),
        ),
      );

  Finder option(int id) => find.byKey(ValueKey('poll-option-$id'));
  PollOptionTile tile(WidgetTester tester, int id, {int at = 0}) =>
      tester.widget(option(id).at(at));

  testWidgets('what the server says is chosen shows as chosen', (tester) async {
    await pump(tester, [
      _post(_poll(mine: {2})),
    ]);
    expect(tile(tester, 1).isMine, isFalse);
    expect(tile(tester, 2).isMine, isTrue);
    expect(find.text(PollRules.secret), findsOneWidget);
    expect(find.byKey(const ValueKey('poll-voters-1')), findsNothing);
  });

  testWidgets('a vote shows on every card and then is the server\'s answer', (
    tester,
  ) async {
    await pump(tester, [_post(_poll()), _post(_poll())]);
    api
      ..hold = Completer()
      ..answer = _poll(votes: [6, 1], mine: {1});
    await tester.tap(option(1).first);
    await tester.pump();
    expect(tile(tester, 1, at: 1).isMine, isTrue);
    expect(
      find.text('{count} doctors voted'.replaceAll('{count}', '4')),
      findsNWidgets(2),
    );
    api.hold!.complete();
    await tester.pumpAndSettle();
    expect(api.calls, ['vote 9 1 true']);
    expect(
      find.text('{count} doctors voted'.replaceAll('{count}', '7')),
      findsNWidgets(2),
    );
    await tester.tap(option(1).first);
    await tester.pumpAndSettle();
    expect(api.calls.last, 'vote 9 1 false');
  });

  testWidgets('a page read after the vote is newer than the vote', (
    tester,
  ) async {
    await pump(tester, [_post(_poll())]);
    api.answer = _poll(votes: [3, 1], mine: {1});
    await tester.tap(option(1));
    await tester.pumpAndSettle();
    expect(tile(tester, 1).isMine, isTrue);
    await pump(tester, [
      _post(_poll(votes: [0, 5], mine: {2})),
    ]);
    expect(tile(tester, 1).isMine, isFalse);
    expect(tile(tester, 2).isMine, isTrue);
  });

  testWidgets('a refused vote is taken back and says why', (tester) async {
    await pump(tester, [_post(_poll())]);
    api.error = const PatientApiException(
      PatientApiFailure.invalid,
      message: 'Voting is over.',
    );
    await tester.tap(option(1));
    await tester.pumpAndSettle();
    expect(tile(tester, 1).isMine, isFalse);
    expect(find.text('Voting is over.'), findsOneWidget);
  });

  testWidgets('more than one choice: the share is of the doctors', (
    tester,
  ) async {
    await pump(tester, [
      _post(_poll(votes: [1, 1, 0], mine: {1, 2}, many: true, voters: 1)),
    ]);
    expect(tile(tester, 1).share, 1);
    expect(tile(tester, 2).share, 1);
    expect(find.text('100%'), findsNWidgets(2));
    expect(find.text('1 doctor voted'), findsOneWidget);
  });

  testWidgets('six choices always show', (tester) async {
    await pump(tester, [
      _post(_poll(votes: [1, 1, 1, 1, 1, 1])),
    ]);
    expect(find.byType(PollOptionTile, skipOffstage: false), findsNWidgets(6));
    expect(find.byKey(const ValueKey('poll-more')), findsNothing);
  });

  testWidgets('names: said before the vote, with a list to open', (
    tester,
  ) async {
    await pump(tester, [_post(_poll(names: true))]);
    expect(find.text(PollRules.namesShow), findsOneWidget);
    expect(find.byKey(const ValueKey('poll-voters-1')), findsOneWidget);
  });

  testWidgets('no vote on a case the doctor can\'t see', (tester) async {
    await pump(tester, [_post(_poll(add: true), locked: true)]);
    await tester.tap(option(1));
    await tester.pumpAndSettle();
    expect(api.calls, isEmpty);
    expect(find.text(PollRules.locked), findsOneWidget);
    expect(find.byType(TextField), findsNothing);
  });

  testWidgets('a repeated choice is refused and its text stays', (
    tester,
  ) async {
    await pump(tester, [_post(_poll(add: true))]);
    await tester.enterText(find.byType(TextField), ' choice  1 ');
    await tester.pump();
    await tester.testTextInput.receiveAction(TextInputAction.done);
    await tester.pumpAndSettle();
    expect(api.calls, isEmpty);
    expect(find.text(PollRules.alreadyThere), findsOneWidget);
    expect(
      tester.widget<TextField>(find.byType(TextField)).controller!.text,
      ' choice  1 ',
    );

    api.error = const PatientApiException(
      PatientApiFailure.invalid,
      message: 'Too late.',
    );
    await tester.enterText(find.byType(TextField), 'Wait');
    await tester.testTextInput.receiveAction(TextInputAction.done);
    await tester.pumpAndSettle();
    expect(api.calls, ['add 9 Wait']);
    expect(find.text('Too late.'), findsOneWidget);
    expect(
      tester.widget<TextField>(find.byType(TextField)).controller!.text,
      'Wait',
    );

    api
      ..error = null
      ..answer = _poll(votes: [2, 1, 0], add: true);
    await tester.testTextInput.receiveAction(TextInputAction.done);
    await tester.enterText(find.byType(TextField), 'Wait a day');
    await tester.testTextInput.receiveAction(TextInputAction.done);
    await tester.pumpAndSettle();
    expect(option(3), findsOneWidget);
    expect(
      tester.widget<TextField>(find.byType(TextField)).controller!.text,
      isEmpty,
    );
    await tester.pump(const Duration(seconds: 1));
  });

  for (final size in const [Size(390, 844), Size(1200, 900)]) {
    final width = size.width.toInt();

    testWidgets('$width: the form refuses a double and keeps names off', (
      tester,
    ) async {
      PollModel? made;
      await pumpCases(
        tester,
        Scaffold(body: CreatePollScreen(onPollCreated: (poll) => made = poll)),
        size: size,
      );
      final fields = find.byType(TextField);
      await tester.enterText(fields.at(0), 'Start dialysis?');
      await tester.enterText(fields.at(1), 'Yes');
      await tester.enterText(fields.at(2), ' yes');
      await tester.pumpAndSettle();
      await tester.tap(find.byKey(const ValueKey('poll-submit')));
      await tester.pumpAndSettle();
      expect(made, isNull);
      expect(find.text(PollRules.alreadyThere), findsOneWidget);
      await tester.enterText(fields.at(2), 'No');
      await tester.pumpAndSettle();
      await tester.tap(find.byKey(const ValueKey('poll-submit')));
      await tester.pumpAndSettle();
      expect(made!.toJson()['show_names'], isFalse);
      expect(made!.options, ['Yes', 'No']);
    });

    testWidgets('$width: my poll post can be edited, its poll can\'t', (
      tester,
    ) async {
      final edit = _Edit();
      final cubit = CreatePostInCommunityCubit(_F1(), _Create(), _F3(), edit);
      addTearDown(cubit.close);
      await pumpCases(
        tester,
        CreatePostInCommunityScreen(
          currentDoctorModel: doctor,
          homeDataModel: home,
          feed: _post(_poll()),
        ),
        size: size,
        settle: false,
        providers: [
          BlocProvider<CreatePostInCommunityCubit>.value(value: cubit),
        ],
      );
      await tester.pump(const Duration(seconds: 1));
      expect(find.byKey(const ValueKey('poll-published')), findsOneWidget);
      expect(find.text('Start dialysis?'), findsOneWidget);
      await tester.enterText(find.byType(TextField).first, 'New words');
      await tester.pump(const Duration(seconds: 1));
      await tester.tap(find.byKey(const ValueKey('composer-submit')));
      await tester.pump(const Duration(seconds: 1));
      expect(edit.sent.single.postContent, 'New words');
      await tester.pump(const Duration(seconds: 6));
    });
  }

  testWidgets('a poll is posted with its question alone', (tester) async {
    final create = _Create();
    final cubit = CreatePostInCommunityCubit(_F1(), create, _F3(), _Edit());
    addTearDown(cubit.close);
    const poll = PollModel(question: 'Start?', options: ['Yes', 'No']);
    expect(cubit.hasSomethingToPost(), isFalse);
    expect(cubit.hasSomethingToPost(poll), isTrue);
    expect(cubit.hasSomethingToPost(const PollModel(options: ['a'])), isFalse);
    late BuildContext context;
    await tester.pumpWidget(
      Builder(
        builder: (c) {
          context = c;
          return const SizedBox();
        },
      ),
    );
    await cubit.submitPost(context, null, poll);
    expect(create.sent.single.pollModel, poll);
  });
}
