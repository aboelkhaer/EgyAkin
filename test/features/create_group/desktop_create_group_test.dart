import 'package:egy_akin/app/shared/widgets/desktop/desktop.dart';
import 'package:egy_akin/exports.dart';
import 'package:egy_akin/features/create_group_in_community/domain/usecases/update_group_with_header_and_group_image_usecase.dart';
import 'package:flutter_test/flutter_test.dart';

import '../desktop_harness.dart';

class _F1 extends Fake implements CreateGroupInCommunityUsecase {}

class _F2 extends Fake implements UpdateGroupTextsInCommunityUsecase {}

class _F3 extends Fake implements UpdateGroupHeaderImageInCommunityUsecase {}

class _F4 extends Fake implements UpdateGroupImageInCommunityUsecase {}

class _F5 extends Fake implements UpdateGroupWithHeaderAndGroupImageUsecase {}

void main() {
  Future<CreateGroupInCommunityCubit> pump(
    WidgetTester tester, {
    GroupModel? group,
  }) async {
    final cubit = CreateGroupInCommunityCubit(
      _F1(),
      _F2(),
      _F3(),
      _F4(),
      _F5(),
    );
    addTearDown(cubit.close);
    await pumpDesktop(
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

  testWidgets('new group: fields and privacy reach the cubit', (tester) async {
    final cubit = await pump(tester);
    await tester.enterText(
      find.byKey(const ValueKey('group-title')),
      'Mansoura Nephrology',
    );
    await tester.enterText(
      find.byKey(const ValueKey('group-description')),
      'Journal club',
    );
    await tester.tap(find.byKey(const ValueKey('privacy-private')));
    await tester.pump();
    expect(cubit.groupHeaderText, 'Mansoura Nephrology');
    expect(cubit.groupDescriptionText, 'Journal club');
    expect(cubit.privacy, GroupPrivacy.private);
    expect(find.text('12 / 500'), findsOneWidget);

    // No pictures yet: the button is off and says so.
    expect(
      find.text('Still needed: Cover image, Group image'),
      findsOneWidget,
    );
    final submit = find.byKey(const ValueKey('group-submit'));
    await tester.ensureVisible(submit);
    await tester.tap(submit);
    await tester.pump();
    expect(cubit.state.toString(), isNot(contains('required')));
  }, variant: desktopWidths);

  testWidgets('update group starts from the saved values', (tester) async {
    final cubit = await pump(
      tester,
      group: const GroupModel(id: 3, name: 'AKI team', privacy: 'private'),
    );
    expect(find.text('AKI team'), findsOneWidget);
    expect(
      tester
          .widget<AppButton>(find.byKey(const ValueKey('group-submit')))
          .label,
      AppStrings.update,
    );

    // The saved title counts, and it is what is sent when nobody touches it.
    AppButton submit() => tester.widget<AppButton>(
      find.byKey(const ValueKey('group-submit')),
    );
    expect(cubit.groupHeaderText, 'AKI team');
    expect(submit().onPressed, isNotNull);
    await tester.enterText(find.byKey(const ValueKey('group-title')), '');
    await tester.pump();
    expect(submit().onPressed, isNull);
    expect(find.text('Still needed: Title'), findsOneWidget);
  }, variant: desktopWidths);
}
