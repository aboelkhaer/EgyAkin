import 'package:egy_akin/app/responsive/breakpoints.dart';
import 'package:egy_akin/app/responsive/responsive_page_frame.dart';
import 'package:egy_akin/app/routes/app_routes.dart';
import 'package:egy_akin/app/routes/route_layout.dart';
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';

const _compose = [
  AppRoutes.inviteMemberToGroupInCommunity,
  AppRoutes.createPoll,
];

void main() {
  test('composers get their desktop card width', () {
    for (final route in _compose) {
      expect(RouteLayout.desktopMaxWidthFor(route), ContentWidth.compose);
      expect(RouteLayout.maxWidthFor(route), ContentWidth.reading);
    }
    // Other routes are the same on desktop.
    expect(
      RouteLayout.desktopMaxWidthFor(AppRoutes.contactUs),
      ContentWidth.form,
    );
  });

  test('new-look auth pages fill the window, like sign in', () {
    for (final route in [
      AppRoutes.signIn,
      AppRoutes.resetPassword,
      AppRoutes.changePassword,
      AppRoutes.emailVerification,
    ]) {
      expect(RouteLayout.maxWidthFor(route), isNull, reason: route);
    }
  });

  Future<double> frameWidth(WidgetTester tester, double window) async {
    tester.view.physicalSize = Size(window, 900);
    tester.view.devicePixelRatio = 1;
    addTearDown(tester.view.reset);
    await tester.pumpWidget(
      const MaterialApp(
        home: ResponsivePageFrame(
          maxWidth: ContentWidth.form,
          desktopMaxWidth: ContentWidth.account,
          child: SizedBox.expand(key: ValueKey('page')),
        ),
      ),
    );
    return tester.getSize(find.byKey(const ValueKey('page'))).width;
  }

  testWidgets('the desktop width applies only from 900px', (tester) async {
    expect(await frameWidth(tester, 800), ContentWidth.form);
    expect(await frameWidth(tester, 1000), ContentWidth.account);
  });

  test('pages with their own desktop layout fill the content area', () {
    for (final route in [
      AppRoutes.markedPatients,
      AppRoutes.profilePatients,
      AppRoutes.showSingleFeed,
      AppRoutes.chatRoom,
      AppRoutes.blockedUsers,
      AppRoutes.deleteAccount,
      AppRoutes.consultationFromAi,
      AppRoutes.changePassword,
      AppRoutes.emailVerification,
      AppRoutes.contactUs,
      AppRoutes.aboutUs,
    ]) {
      expect(
        RouteLayout.fillsDesktop(
          MaterialPageRoute<void>(
            settings: RouteSettings(name: route),
            builder: (_) => const SizedBox(),
          ),
        ),
        isTrue,
        reason: route,
      );
    }
  });
}
