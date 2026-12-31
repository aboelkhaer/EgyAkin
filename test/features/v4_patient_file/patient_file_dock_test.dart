import 'package:egy_akin/app/theme/new_look/new_look.dart';
import 'package:egy_akin/exports.dart';
import 'package:egy_akin/features/v4_patient_file/presentation/widgets/patient_file_dock.dart';
import 'package:flutter_test/flutter_test.dart';

/// The room left under the Review button, on a screen with [safeArea] below.
Future<double> _under(
  WidgetTester tester,
  TargetPlatform platform,
  double safeArea,
) async {
  tester.view.physicalSize = const Size(390, 844);
  tester.view.devicePixelRatio = 1;
  addTearDown(tester.view.reset);
  await tester.pumpWidget(
    MultiBlocProvider(
      providers: [
        BlocProvider<ThemeBloc>(create: (_) => ThemeBloc()),
        BlocProvider<LocalizationBloc>(create: (_) => LocalizationBloc()),
      ],
      child: MaterialApp(
        theme: ThemeData(platform: platform),
        home: NewLookTheme(
          child: Scaffold(
            body: Align(
              alignment: Alignment.bottomCenter,
              child: PatientFileDock(
                reviewLabel: 'Review',
                onReview: () {},
                onAddData: () {},
                bottom: safeArea,
              ),
            ),
          ),
        ),
      ),
    ),
  );
  await tester.pumpAndSettle();
  final button = find.byKey(const ValueKey('patient-file-review'));
  // 7 is the dock's own edge under the button.
  return 844 - tester.getBottomLeft(button).dy - 7;
}

void main() {
  testWidgets('the dock sits just over the home line of an iPhone', (
    tester,
  ) async {
    expect(await _under(tester, TargetPlatform.iOS, 34), 22);
    expect(await _under(tester, TargetPlatform.iOS, 0), 10);
  });

  testWidgets('the dock stays over the navigation keys of Android', (
    tester,
  ) async {
    expect(await _under(tester, TargetPlatform.android, 48), 58);
  });
}
