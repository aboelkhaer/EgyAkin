import 'dart:convert';
import 'dart:io';

import 'package:egy_akin/exports.dart';
import 'package:egy_akin/features/v4_patient_file/data/patient_file_repository.dart';
import 'package:egy_akin/features/v4_patient_file/domain/patient_overview.dart';
import 'package:egy_akin/features/v4_patient_file/presentation/patient_file_cubit.dart';
import 'package:egy_akin/features/v4_patient_file/presentation/patient_file_screen.dart';
import 'package:flutter_test/flutter_test.dart';

dynamic _fixture(String name) =>
    jsonDecode(File('test/fixtures/api/v4/$name').readAsStringSync());

class _Repo implements PatientFileRepository {
  _Repo(this.overviewFixture, {this.fail = false});
  final String overviewFixture;
  bool fail;

  @override
  Future<PatientOverview> overview(String patientId) async {
    if (fail) throw Exception('offline');
    return PatientOverview.fromResponse(_fixture(overviewFixture));
  }

  @override
  Future<List<JourneyItem>> journey(String patientId) async =>
      JourneyItem.listFromResponse(_fixture('patient-journey.json'));
}

/// Phone and desktop widths, light and dark, LTR and RTL.
class _Look {
  const _Look(this.width, {this.dark = false, this.rtl = false});
  final double width;
  final bool dark;
  final bool rtl;

  @override
  String toString() =>
      '${width.toInt()}${dark ? ' dark' : ''}${rtl ? ' rtl' : ''}';
}

final _looks = ValueVariant<_Look>({
  const _Look(390),
  const _Look(390, dark: true, rtl: true),
  const _Look(1280),
  const _Look(1280, dark: true),
});

Future<PatientFileCubit> _pump(
  WidgetTester tester,
  _Repo repo, {
  ValueChanged<PatientEpisode>? onReview,
  ValueChanged<PatientEpisode>? onFillMissing,
  ValueChanged<String>? onOpenEpisode,
}) async {
  final look = _looks.currentValue!;
  final size = Size(look.width, 1400);
  tester.view.physicalSize = size;
  tester.view.devicePixelRatio = 1;
  addTearDown(tester.view.reset);
  final cubit = PatientFileCubit(repo, '45')..load();
  await tester.pumpWidget(
    DesktopShellScope(
      active: look.width >= 900,
      child: MultiBlocProvider(
        providers: [
          BlocProvider<ThemeBloc>(create: (_) => ThemeBloc()),
          BlocProvider<LocalizationBloc>(create: (_) => LocalizationBloc()),
        ],
        child: ScreenUtilInit(
          designSize: responsiveDesignSize(size),
          builder: (_, __) => MaterialApp(
            theme: ThemeData(
              brightness: look.dark ? Brightness.dark : Brightness.light,
            ),
            builder: (context, child) => Directionality(
              textDirection: look.rtl ? TextDirection.rtl : TextDirection.ltr,
              child: child!,
            ),
            home: BlocProvider.value(
              value: cubit,
              child: PatientFileScreen(
                onReview: onReview ?? (_) {},
                onFillMissing: onFillMissing ?? (_) {},
                onOpenEpisode: onOpenEpisode ?? (_) {},
              ),
            ),
          ),
        ),
      ),
    ),
  );
  await tester.pumpAndSettle();
  return cubit;
}

void main() {
  testWidgets('full file: header, summary bar, cards, review', (tester) async {
    PatientEpisode? reviewed;
    PatientEpisode? filled;
    String? opened;
    await _pump(
      tester,
      _Repo('patient-overview.json'),
      onReview: (e) => reviewed = e,
      onFillMissing: (e) => filled = e,
      onOpenEpisode: (id) => opened = id,
    );
    expect(tester.takeException(), isNull);
    expect(find.text('Ahmed Ali'), findsOneWidget);
    expect(find.textContaining('eGFR 38.2'), findsOneWidget);
    expect(find.text('Penicillin allergy'), findsOneWidget);
    expect(find.text('AKI · Stage 2'), findsWidgets);
    expect(
      find.text('Creatinine rose 2.1× from baseline: AKI stage 2.'),
      findsOneWidget,
    );
    expect(find.byKey(const ValueKey('overview-completeness')), findsOneWidget);
    expect(find.byKey(const ValueKey('todo-follow-up')), findsOneWidget);
    expect(find.text('Dr. Mona'), findsOneWidget);
    expect(find.text('AKI outcomes 2027'), findsOneWidget);

    await tester.ensureVisible(
      find.byKey(const ValueKey('overview-fill-missing')),
    );
    await tester.tap(find.byKey(const ValueKey('overview-fill-missing')));
    expect(filled?.id, '7');

    await tester.ensureVisible(find.byKey(const ValueKey('registry-8')));
    await tester.tap(find.byKey(const ValueKey('registry-8')));
    expect(opened, '8');

    await tester.tap(find.byKey(const ValueKey('patient-file-review')));
    expect(reviewed?.id, '7');
  }, variant: _looks);

  testWidgets('early server: nulls and empties show safely, eGFR "—"', (
    tester,
  ) async {
    await _pump(tester, _Repo('patient-overview-early.json'));
    expect(tester.takeException(), isNull);
    expect(find.text('Patient #46'), findsOneWidget);
    expect(find.text('eGFR —'), findsOneWidget);
    expect(find.text('No registry yet.'), findsOneWidget);
    expect(find.byKey(const ValueKey('overview-completeness')), findsNothing);
    expect(find.byKey(const ValueKey('overview-todo')), findsNothing);
    expect(find.byKey(const ValueKey('patient-file-review')), findsNothing);
    expect(find.byIcon(Icons.lock_outline_rounded), findsOneWidget);
  }, variant: _looks);

  testWidgets('server contract: owner file renders, population indented', (
    tester,
  ) async {
    await _pump(tester, _Repo('contract/patient-overview-owner.json'));
    expect(tester.takeException(), isNull);
    expect(find.text('Ahmed Mostafa Ali'), findsOneWidget);
    expect(find.byKey(const ValueKey('registry-10')), findsOneWidget);
    final parent = tester.getRect(find.byKey(const ValueKey('registry-9')));
    final child = tester.getRect(find.byKey(const ValueKey('registry-10')));
    final rtl = _looks.currentValue!.rtl;
    expect(rtl ? child.right < parent.right : child.left > parent.left, isTrue);
    expect(find.byKey(const ValueKey('patient-file-review')), findsOneWidget);
  }, variant: _looks);

  testWidgets('load failure offers retry', (tester) async {
    final repo = _Repo('patient-overview.json', fail: true);
    await _pump(tester, repo);
    expect(find.byKey(const ValueKey('patient-file-retry')), findsOneWidget);
    repo.fail = false;
    await tester.tap(find.byKey(const ValueKey('patient-file-retry')));
    await tester.pumpAndSettle();
    expect(find.text('Ahmed Ali'), findsOneWidget);
  }, variant: _looks);
}
