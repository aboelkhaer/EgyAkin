import 'package:egy_akin/exports.dart';
import 'package:egy_akin/features/community/presentation/widgets/create_post_strip.dart';
import 'package:flutter_test/flutter_test.dart';

import '../community_moderation/moderation_harness.dart';

class _Feeds extends Fake implements GetAllFeedsUsecase {}

class _Like extends Fake implements AddLikeOnPostUsecase {}

class _Save extends Fake implements SaveOrUnsavePostUsecase {}

class _Delete extends Fake implements DeletePostInFeedsUsecase {}

const _me = DoctorModel(
  id: 7,
  firstName: 'Mona',
  lastName: 'Fathy',
  workingplace: 'Mansoura University Hospital',
);

const _post = PostCommunityModel(
  id: 1,
  content: 'A new guideline on anemia in dialysis is out. #nephrology',
  createdAt: '2026-12-20 10:00:00',
  isLiked: true,
  isSaved: true,
  likesCount: 128,
  commentsCount: 45,
  doctor: _me,
);

Future<void> _pump(WidgetTester tester, VoidCallback onCreate) async {
  final cubit = CommunityCubit(_Feeds(), _Like(), _Save(), _Delete());
  addTearDown(cubit.close);
  await pumpPhone(
    tester,
    Scaffold(
      backgroundColor: const Color(0xFFFBF8F2),
      body: ListView(
        children: [
          Padding(
            padding: const EdgeInsets.fromLTRB(16, 6, 16, 12),
            child: CreatePostStrip(
              isDark: false,
              primary: AppColors.primary,
              doctor: _me,
              onTap: onCreate,
            ),
          ),
          const PostCard(
            feed: _post,
            homeDataModel: HomeModelResponse(verified: true),
            currentDoctorModel: _me,
            showPostFrom: 'feedsTab',
          ),
        ],
      ),
    ),
    providers: [BlocProvider<CommunityCubit>.value(value: cubit)],
  );
}

void main() {
  setUp(registerModerationFakes);
  tearDown(sl.reset);

  testWidgets('the composer strip and a post card fit a phone', (tester) async {
    var opened = 0;
    await _pump(tester, () => opened++);
    expect(tester.takeException(), isNull);
    expect(find.text('128'), findsOneWidget);
    expect(find.text('45'), findsOneWidget);
    await tester.tap(find.byType(CreatePostStrip));
    expect(opened, 1);

    tester.view.physicalSize = const Size(320, 700);
    await tester.pump();
    expect(tester.takeException(), isNull);
  });
}
