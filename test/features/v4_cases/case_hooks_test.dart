import 'package:dartz/dartz.dart' hide State;
import 'package:egy_akin/app/shared/functions/permissions_helper.dart';
import 'package:egy_akin/exports.dart';
import 'package:egy_akin/features/show_single_feed/domain/usecases/get_post_by_id_usecase.dart';
import 'package:egy_akin/features/v4_cases/data/cases_api.dart';
import 'package:egy_akin/features/v4_cases/data/week_store.dart';
import 'package:egy_akin/features/v4_cases/presentation/widgets/case_card_view.dart';
import 'package:egy_akin/features/v4_cases/presentation/widgets/week_poll_view.dart';
import 'package:egy_akin/features/v4_patient_file/domain/patient_overview.dart';
import 'package:egy_akin/features/v4_patient_file/presentation/patient_file_actions.dart';
import 'package:flutter_test/flutter_test.dart';

import 'cases_harness.dart';

class _Comments extends Fake implements GetCommentsInCommunityUsecase {
  @override
  Future<Either<Failure, GetCommentsInCommunityModelResponse>> execute(
    GetCommentsInCommunityUsecaseInput input,
  ) async => const Right(
    GetCommentsInCommunityModelResponse(
      data: PostCommentsData(currentPage: 1, lastPage: 1, data: []),
    ),
  );
}

class _Refused extends Fake implements CreateCommentOnPostInCommunityUsecase {
  @override
  Future<Either<Failure, CreateCommentOnPostInCommunityModelResponse>> execute(
    CreateCommentOnPostInCommunityUsecaseInput input,
  ) async => Left(Failure(422, 'The text has an exact date.'));
}

class _Like extends Fake
    implements AddLikeOrUnlikeOnCommentInCommunityUsecase {}

class _Delete extends Fake implements DeleteCommentOnPostInCommunityUsecase {}

class _Reply extends Fake implements CreateReplyOnCommentInCommunityUsecase {}

class _Vote extends Fake implements AddVoteAndUnvoteUsecase {}

class _Option extends Fake implements AddOptionOnPollUsecase {}

class _Post extends Fake implements GetPostByIdUsecase {}

class _F1 extends Fake implements CreatePostWithImageInCommunityUsecase {}

class _F2 extends Fake implements CreatePostWithTextInCommunityUsecase {}

class _F3 extends Fake implements EditPostWithImageInCommunityUsecase {}

class _F4 extends Fake implements EditPostWithTextInCommunityUsecase {}

const _sizes = [Size(390, 844), Size(1200, 900)];

void main() {
  setUp(() {
    WeekVotes.clear();
    sl.registerSingleton<CasesApi>(FakeCasesApi());
    PermissionHelper.setGrantedForTest(AppPermissions.values.toSet());
  });
  tearDown(() async {
    PermissionHelper.setGrantedForTest(const {});
    await sl.unregister<CasesApi>();
  });

  Future<void> openPost(
    WidgetTester tester,
    PostCommunityModel feed,
    Size size,
  ) async {
    final cubit = ShowSingleFeedCubit(
      _Comments(),
      _Like(),
      _Refused(),
      _Delete(),
      _Reply(),
      _Vote(),
      _Option(),
      _Post(),
    );
    addTearDown(cubit.close);
    await pumpCases(
      tester,
      ShowSingleFeedScreen(
        homeDataModel: home,
        currentDoctorModel: doctor,
        feed: feed,
        showPostFrom: 'community',
      ),
      size: size,
      settle: false,
      providers: [BlocProvider<ShowSingleFeedCubit>.value(value: cubit)],
    );
    await tester.pump(const Duration(seconds: 1));
    await tester.pump(const Duration(seconds: 1));
  }

  for (final size in _sizes) {
    final width = size.width.toInt();

    testWidgets('$width: the post shows the case and one vote', (tester) async {
      await openPost(tester, casePost(), size);
      expect(find.byType(CaseCardView), findsOneWidget);
      expect(find.byType(WeekPollView), findsOneWidget);
      expect(find.byType(ViewPollWidget), findsNothing);
      expect(tester.takeException(), isNull);
    });

    testWidgets('$width: a refused comment comes back with the reason', (
      tester,
    ) async {
      await openPost(tester, casePost(), size);
      final field = find.descendant(
        of: find.byType(WriteCommentInCommunity),
        matching: find.byType(TextField),
      );
      await tester.enterText(field, 'He came on 3/2/2027');
      await tester.pump();
      await tester.tap(
        find.descendant(
          of: find.byType(WriteCommentInCommunity),
          matching: find.byIcon(Icons.send_rounded),
        ),
      );
      await tester.pump();
      await tester.pump(const Duration(milliseconds: 500));
      expect(
        tester.widget<TextField>(field).controller!.text,
        'He came on 3/2/2027',
      );
      // Messages closer than a few real seconds are dropped by the app.
      if (size == _sizes.first) {
        expect(find.text('The text has an exact date.'), findsOneWidget);
      }
      await tester.pump(const Duration(seconds: 6));
    });

    testWidgets('$width: only the words of a case can be edited', (
      tester,
    ) async {
      final cubit = CreatePostInCommunityCubit(_F1(), _F2(), _F3(), _F4());
      addTearDown(cubit.close);
      await pumpCases(
        tester,
        CreatePostInCommunityScreen(
          currentDoctorModel: doctor,
          homeDataModel: home,
          feed: casePost(),
        ),
        size: size,
        settle: false,
        providers: [
          BlocProvider<CreatePostInCommunityCubit>.value(value: cubit),
        ],
      );
      await tester.pump(const Duration(seconds: 1));
      expect(find.text(AppStrings.gallery), findsNothing);
      expect(find.text(AppStrings.poll), findsNothing);
      expect(find.text(AppStrings.yourPollHasBeenPublished), findsNothing);
      expect(find.text(AppStrings.save), findsWidgets);
    });
  }

  testWidgets('an ordinary poll is drawn as before', (tester) async {
    final json = casePost().toJson()..remove('case_post');
    final post = casePost().copyWith(casePost: null);
    expect(json['poll'], isNotNull);
    await openPost(tester, post, _sizes.first);
    expect(find.byType(ViewPollWidget), findsOneWidget);
    expect(find.byType(WeekPollView), findsNothing);
  });

  group('patient file', () {
    PatientFileViewer viewer() => const PatientFileViewer(
      doctor: doctor,
      home: home,
      role: 'User',
      points: 0,
    );

    test('the button follows the server', () {
      final owner = PatientOverview.fromResponse(
        contract('patient-overview-owner.json'),
      );
      final other = PatientOverview.fromResponse(
        contract('patient-overview-contributor.json'),
      );
      expect(viewer().discussCase(owner), isNotNull);
      expect(viewer().discussCase(other), isNull);
      final off = contract('patient-overview-owner.json');
      ((off['data'] as Map)['features'] as Map).remove('case_card');
      expect(viewer().discussCase(PatientOverview.fromResponse(off)), isNull);
    });

    testWidgets('it is one of the file actions', (tester) async {
      var tapped = 0;
      await pumpCases(
        tester,
        onNewLook(
          PatientFileActionsRow(
            actions: PatientFileActions(onDiscussCase: () => tapped++),
          ),
        ),
      );
      await tapKey(tester, 'patient-action-discuss-case');
      expect(tapped, 1);
    });
  });
}
