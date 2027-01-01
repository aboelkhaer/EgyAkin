import 'package:egy_akin/exports.dart';
import 'package:egy_akin/features/profile/presentation/widgets/profile_banner_art.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  Widget page({required bool still}) => MaterialApp(
    home: MediaQuery(
      data: MediaQueryData(disableAnimations: still),
      child: const SizedBox(
        height: 160,
        child: ProfileBannerArt(isDark: false),
      ),
    ),
  );

  testWidgets('the banner moves, and rests when the phone asks for it', (
    tester,
  ) async {
    await tester.pumpWidget(page(still: false));
    await tester.pump(const Duration(seconds: 1));
    expect(tester.hasRunningAnimations, isTrue);
    await tester.pumpWidget(page(still: true));
    await tester.pump();
    expect(tester.hasRunningAnimations, isFalse);
    await tester.pumpWidget(page(still: false));
    await tester.pump();
    expect(tester.hasRunningAnimations, isTrue);
  });
}
