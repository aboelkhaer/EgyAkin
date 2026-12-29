import 'package:egy_akin/exports.dart';
import 'package:egy_akin/features/v4_account/data/account_api.dart';
import 'package:egy_akin/features/v4_account/presentation/points_guide_sheet.dart';
import 'package:flutter_test/flutter_test.dart';

import '../v4_doctor_profile/profile_harness.dart';

class _Api extends Fake implements AccountApi {
  @override
  Future<PointsGuide> pointsGuide() async => PointsGuide(
    rules: const [
      PointsRule(
        key: 'colleague_joined',
        points: 2,
        text: 'A colleague you invited, once their syndicate card is verified',
      ),
    ],
    badges: [
      for (var i = 1; i <= 12; i++)
        PointsBadge(
          name: '${i * 10} Patients',
          description: 'User achieved the goal of adding ${i * 10} patients.',
          score: i * 10,
        ),
    ],
  );
}

void main() {
  for (final (size, dark, rtl) in [
    (const Size(320, 640), true, true),
    (const Size(1200, 900), false, false),
  ]) {
    testWidgets('the points guide opens at $size', (tester) async {
      await pumpProfile(
        tester,
        Builder(
          builder: (context) => Scaffold(
            body: TextButton(
              onPressed: () => showPointsGuide(context, api: _Api()),
              child: const Text('open'),
            ),
          ),
        ),
        size: size,
        dark: dark,
        rtl: rtl,
      );
      await tester.tap(find.text('open'));
      await tester.pumpAndSettle();
      expect(byKey('points-rule-colleague_joined'), findsOneWidget);
      expect(find.text('+2'), findsOneWidget);
      await tester.ensureVisible(find.text('120 Patients'));
      await tester.pumpAndSettle();
      expect(tester.takeException(), isNull);
    });
  }
}
