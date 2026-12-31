import 'package:dartz/dartz.dart';
import 'package:egy_akin/app/theme/new_look/new_look.dart';
import 'package:egy_akin/exports.dart';
import 'package:egy_akin/features/community/data/community_api.dart';
import 'package:egy_akin/features/v4_doctor_profile/data/doctor_profile_api.dart';
import 'package:egy_akin/features/v4_doctor_profile/data/doctor_profile_models.dart';
import 'package:flutter_test/flutter_test.dart';

import '../community_moderation/moderation_harness.dart';

class _Like extends Fake implements AddLikeOnPostUsecase {}

class _Save extends Fake implements SaveOrUnsavePostUsecase {}

class _Feeds extends Fake implements GetAllFeedsUsecase {}

class _Delete extends Fake implements DeletePostInFeedsUsecase {}

class _Profiles extends Fake implements DoctorProfileApi {}

/// Posts that name the words they were found with, after [wait] of them.
class _Posts extends Fake implements GetResponseOfSearchInCommunityUsecase {
  final asked = <String>[];
  Duration Function(String query) wait = (_) =>
      const Duration(milliseconds: 200);

  @override
  Future<Either<Failure, GetResponseOfSearchModel>> execute(
    GetResponseOfSearchInCommunityUsecaseInput input,
  ) async {
    asked.add(input.searchContent);
    await Future<void>.delayed(wait(input.searchContent));
    return Right(
      GetResponseOfSearchModel(
        data: GetPostsCommunityDataModelResponse(
          lastPage: 1,
          data: [
            PostCommunityModel(
              id: input.searchContent.hashCode,
              content: 'Post about ${input.searchContent}',
              createdAt: '2026-12-20 10:00:00',
              likesCount: 0,
              commentsCount: 0,
              doctor: _me,
            ),
          ],
        ),
      ),
    );
  }
}

class _People extends Fake implements CommunityApi {
  Duration wait = const Duration(milliseconds: 500);

  @override
  Future<List<DoctorCard>> people(String query) async {
    await Future<void>.delayed(wait);
    return [
      for (var i = 1; i <= 4; i++)
        DoctorCard(
          id: i,
          fullName: '$query doctor $i',
          specialty: 'Nephrology',
        ),
    ];
  }
}

const _me = DoctorModel(id: 7, firstName: 'Mona', lastName: 'Fathy');

late _Posts _posts;
late _People _people;

Finder get _doctors => find.byKey(const ValueKey('people-results'));
Finder get _busy => find.byKey(const ValueKey('search-busy'));
Finder _post(String query) => find.byWidgetPredicate(
  (w) => w is PostCard && w.feed.content == 'Post about $query',
);

Future<void> _open(WidgetTester tester) async {
  final cubit = CommunitySearchCubit(
    _posts,
    _Like(),
    _Save(),
    communityApi: _people,
  );
  final community = CommunityCubit(_Feeds(), _Like(), _Save(), _Delete());
  addTearDown(cubit.close);
  addTearDown(community.close);
  await pumpPhone(
    tester,
    const CommunitySearchScreen(
      currentDoctorModel: _me,
      homeDataModel: HomeModelResponse(verified: true),
    ),
    providers: [
      BlocProvider<CommunitySearchCubit>.value(value: cubit),
      BlocProvider<CommunityCubit>.value(value: community),
    ],
  );
}

Future<void> _type(WidgetTester tester, String text) async {
  await tester.enterText(find.byType(EditableText), text);
  await tester.pump();
}

Future<void> _pass(WidgetTester tester, int milliseconds) async {
  for (var t = 0; t < milliseconds; t += 50) {
    await tester.pump(const Duration(milliseconds: 50));
  }
}

void main() {
  setUp(() {
    registerModerationFakes();
    sl.registerSingleton<DoctorProfileApi>(_Profiles());
    _posts = _Posts();
    _people = _People();
  });
  tearDown(sl.reset);

  testWidgets('posts wait for the doctors, so both show at once', (
    tester,
  ) async {
    await _open(tester);
    await _type(tester, 'dd');
    expect(_busy, findsOneWidget);
    // The posts are ready, the doctors are not.
    await _pass(tester, 850);
    expect(_post('dd'), findsNothing);
    expect(_doctors, findsNothing);
    await _pass(tester, 500);
    expect(_post('dd'), findsOneWidget);
    expect(_doctors, findsOneWidget);
    expect(_busy, findsNothing);
    final top = tester.getTopLeft(_post('dd')).dy;
    await tester.pumpAndSettle();
    expect(tester.getTopLeft(_post('dd')).dy, top);
    expect(tester.takeException(), isNull);
  });

  testWidgets('results stay while more is typed, then the new ones show', (
    tester,
  ) async {
    await _open(tester);
    await _type(tester, 'dd');
    await tester.pumpAndSettle(const Duration(milliseconds: 100));
    await _pass(tester, 1500);
    await _type(tester, 'dda');
    await _pass(tester, 600);
    expect(find.byType(ShimmerLoadingFeeds), findsNothing);
    expect(_post('dd'), findsOneWidget);
    expect(find.text('dd doctor 1'), findsOneWidget);
    expect(_busy, findsOneWidget);
    await _pass(tester, 1500);
    expect(_post('dd'), findsNothing);
    expect(_post('dda'), findsOneWidget);
    expect(find.text('dda doctor 1'), findsOneWidget);
    expect(_posts.asked, ['dd', 'dda']);
  });

  testWidgets('late doctors open slowly instead of jumping in', (tester) async {
    _people.wait = const Duration(seconds: 3);
    await _open(tester);
    await _type(tester, 'dd');
    await _pass(tester, 2000);
    expect(_post('dd'), findsOneWidget);
    expect(_doctors, findsNothing);
    final before = tester.getTopLeft(_post('dd')).dy;
    var last = before;
    var steps = 0;
    for (var t = 0; t < 2500; t += 50) {
      await tester.pump(const Duration(milliseconds: 50));
      final now = tester.getTopLeft(_post('dd')).dy;
      if (now > last) steps++;
      last = now;
    }
    expect(last, greaterThan(before));
    expect(steps, greaterThan(2));
  });

  testWidgets('an older answer never replaces the newer one', (tester) async {
    _posts.wait = (q) => Duration(milliseconds: q == 'dd' ? 3000 : 200);
    await _open(tester);
    await _type(tester, 'dd');
    await _pass(tester, 700);
    await _type(tester, 'nada');
    await _pass(tester, 4000);
    expect(_post('nada'), findsOneWidget);
    expect(_post('dd'), findsNothing);
    expect(find.text('nada doctor 1'), findsOneWidget);
  });

  testWidgets('an emptied box stops the search', (tester) async {
    await _open(tester);
    await _type(tester, 'dd');
    await _pass(tester, 600);
    await _type(tester, '');
    await _pass(tester, 3000);
    expect(_busy, findsNothing);
    expect(_post('dd'), findsNothing);
    expect(_doctors, findsNothing);
    expect(find.byType(ShimmerLoadingFeeds), findsNothing);
  });

  testWidgets('the search box is outlined in the app colour, not blue', (
    tester,
  ) async {
    await _open(tester);
    final box = tester.widget<InputDecorator>(find.byType(InputDecorator));
    expect(box.isFocused, isTrue);
    expect(
      box.decoration.focusedBorder!.borderSide.color,
      NewLookColors.light.panelAccent,
    );
  });
}
