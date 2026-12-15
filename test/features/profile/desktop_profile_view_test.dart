import 'package:egy_akin/exports.dart';
import 'package:egy_akin/features/profile/presentation/widgets/desktop/desktop_profile_tabs.dart';
import 'package:egy_akin/features/profile/presentation/widgets/desktop/desktop_profile_view.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  testWidgets('header, stats, menu and tabs call back', (tester) async {
    tester.view.physicalSize = const Size(1300, 1000);
    tester.view.devicePixelRatio = 1;
    addTearDown(tester.view.reset);
    final calls = <String>[];

    await tester.pumpWidget(
      BlocProvider<LocalizationBloc>(
        create: (_) => LocalizationBloc(),
        child: MaterialApp(
          home: Scaffold(
            body: DesktopProfileView(
              displayName: 'Dr. Mohamed Ibrahim',
              specialtyLine: 'Nephrology · Mansoura',
              initials: 'MI',
              imageUrl: null,
              userId: 7,
              imageRevision: 0,
              isVerified: true,
              isCameraBusy: false,
              onAvatarTap: () => calls.add('avatar'),
              onChangePhoto: () => calls.add('photo'),
              onEditProfile: () => calls.add('edit'),
              stats: [
                DesktopProfileStat(
                  value: '128',
                  label: 'Patients',
                  onTap: () => calls.add('stat-patients'),
                ),
                DesktopProfileStat(
                  value: '9',
                  label: 'Marked',
                  onTap: () => calls.add('stat-marked'),
                ),
              ],
              menu: [
                DesktopProfileMenuItem(
                  icon: Icons.person_outline,
                  title: 'Account details',
                  subtitle: 'Manage your personal info',
                  onTap: () => calls.add('account'),
                ),
              ],
              onSignOut: () => calls.add('signout'),
              signingOut: false,
              tabs: [
                DesktopProfileTab(
                  label: 'Posts',
                  builder: (_) => DesktopProfilePostsTab(
                    posts: const [
                      PostCommunityModel(id: 1, content: 'KDIGO update'),
                    ],
                    isLoading: false,
                    emptyMessage: 'No posts yet',
                    seeAllLabel: 'See all posts',
                    onPostTap: (_) => calls.add('post'),
                    onSeeAll: () => calls.add('all-posts'),
                  ),
                ),
                DesktopProfileTab(
                  label: 'Saved',
                  builder: (_) => DesktopProfilePostsTab(
                    posts: const [],
                    isLoading: false,
                    emptyMessage: 'No saved posts yet',
                    seeAllLabel: 'Saved posts',
                    onPostTap: (_) {},
                    onSeeAll: () {},
                  ),
                ),
              ],
            ),
          ),
        ),
      ),
    );

    expect(find.text('Dr. Mohamed Ibrahim'), findsOneWidget);
    expect(find.text(AppStrings.verified), findsOneWidget);

    await tester.tap(find.text(AppStrings.changePhoto));
    await tester.tap(find.text(AppStrings.editProfile));
    await tester.tap(find.text('128'));
    await tester.tap(find.text('9'));
    await tester.tap(find.text('Account details'));
    await tester.tap(find.text(AppStrings.signOut));
    await tester.tap(find.text('KDIGO update'));
    await tester.tap(find.text('See all posts'));
    await tester.pump();

    await tester.tap(find.text('Saved'));
    await tester.pump();
    expect(find.text('No saved posts yet'), findsOneWidget);
    expect(find.text('KDIGO update'), findsNothing);

    expect(calls, [
      'photo',
      'edit',
      'stat-patients',
      'stat-marked',
      'account',
      'signout',
      'post',
      'all-posts',
    ]);
  });
}
