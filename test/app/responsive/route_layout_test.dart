import 'package:egy_akin/app/responsive/breakpoints.dart';
import 'package:egy_akin/app/routes/app_routes.dart';
import 'package:egy_akin/app/routes/route_layout.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  test('account forms and composers get their desktop card widths', () {
    for (final route in [
      AppRoutes.changePassword,
      AppRoutes.emailVerification,
      AppRoutes.contactUs,
    ]) {
      expect(RouteLayout.maxWidthFor(route), ContentWidth.account);
    }
    for (final route in [
      AppRoutes.createPostInCommunity,
      AppRoutes.createGroupInCommunity,
      AppRoutes.inviteMemberToGroupInCommunity,
      AppRoutes.createPoll,
      AppRoutes.doctorProfile,
      AppRoutes.aboutUs,
    ]) {
      expect(RouteLayout.maxWidthFor(route), ContentWidth.compose);
    }
    // Sign-in pages keep the short form width.
    expect(RouteLayout.maxWidthFor(AppRoutes.resetPassword), ContentWidth.form);
  });
}
