import 'dart:convert';
import 'dart:io';

import 'package:egy_akin/app/theme/new_look/new_look.dart';
import 'package:egy_akin/app/responsive/desktop_shell_controller.dart';
import 'package:egy_akin/app/routes/route_layout.dart';
import 'package:egy_akin/exports.dart';
import 'package:egy_akin/features/v4_patient_file/data/patient_file_repository.dart';
import 'package:egy_akin/features/v4_patient_file/domain/patient_overview.dart';
import 'package:egy_akin/features/v4_patient_file/domain/patient_summary.dart';
import 'package:egy_akin/features/v4_patient_file/presentation/patient_file_actions.dart';
import 'package:egy_akin/features/v4_patient_file/presentation/patient_file_cubit.dart';
import 'package:egy_akin/features/v4_patient_file/presentation/patient_file_screen.dart';
import 'package:egy_akin/features/v4_patient_file/presentation/widgets/header_layout.dart';
import 'package:egy_akin/features/v4_patient_file/presentation/widgets/patient_file_header.dart';
import 'package:flutter/rendering.dart';
import 'package:flutter_test/flutter_test.dart';

/// The contract's owner file, changed by [change].
PatientOverview _overview([void Function(Map<String, dynamic> data)? change]) {
  final body =
      jsonDecode(
            File(
              'test/fixtures/api/v4/contract/patient-overview-owner.json',
            ).readAsStringSync(),
          )
          as Map<String, dynamic>;
  change?.call(body['data'] as Map<String, dynamic>);
  return PatientOverview.fromResponse(body);
}

class _Repo implements PatientFileRepository {
  _Repo(this.patient);
  final PatientOverview patient;

  @override
  Future<PatientOverview> overview(String patientId) async => patient;
  @override
  Future<List<JourneyItem>> journey(String patientId) async => const [];
  @override
  Future<PatientSummary> summary(String patientId) async =>
      throw Exception('no summary');
  @override
  Future<List<PatientFileItem>> files(String patientId) async => const [];
}

/// Content widths: small and usual phone, small and usual desktop window.
final _widths = ValueVariant<double>({320, 390, 932, 1192});

bool get _wide => _widths.currentValue! >= PatientFileScreen.wideWidth;

Finder _key(String k) => find.byKey(ValueKey(k));

Finder _inside(String key, String text) =>
    find.descendant(of: _key(key), matching: find.text(text));

Future<void> _pump(
  WidgetTester tester,
  PatientOverview patient, {
  PatientFileActions? actions,
  ValueChanged<PatientEpisode>? onReview,
  Widget? notice,
  bool rtl = false,
  double height = 800,
  bool underTrail = false,
}) async {
  final size = Size(_widths.currentValue!, height);
  tester.view.physicalSize = size;
  tester.view.devicePixelRatio = 1;
  addTearDown(tester.view.reset);
  final page = BlocProvider(
    create: (_) => PatientFileCubit(_Repo(patient), '45')..load(),
    child: PatientFileScreen(
      onReview: onReview ?? (_) {},
      onFillMissing: (_) {},
      onOpenEpisode: (_) {},
      onAddDataWith: (_) {},
      notice: notice,
      actions: actions == null ? null : (_) => actions,
      tabs: [
        PatientFileTab(
          key: 'data',
          icon: Icons.assignment_outlined,
          label: 'Data',
          builder: (_) => const SizedBox(height: 40),
        ),
        PatientFileTab(
          key: 'labs',
          icon: Icons.science_outlined,
          label: 'Labs & trends',
          shortLabel: 'Labs',
          builder: (_) => const Text('labs tab body'),
        ),
      ],
    ),
  );
  await tester.pumpWidget(
    MultiBlocProvider(
      providers: [
        BlocProvider<ThemeBloc>(create: (_) => ThemeBloc()),
        BlocProvider<LocalizationBloc>(create: (_) => LocalizationBloc()),
      ],
      child: ScreenUtilInit(
        designSize: responsiveDesignSize(size),
        builder: (_, _) => MaterialApp(
          builder: (context, child) => Directionality(
            textDirection: rtl ? TextDirection.rtl : TextDirection.ltr,
            child: DesktopShellScope(active: underTrail, child: child!),
          ),
          theme: underTrail ? Themes.lightTheme : null,
          navigatorObservers: [
            if (underTrail) DesktopShellController.instance.observer,
          ],
          home: underTrail ? null : page,
          onGenerateRoute: (_) => RouteLayout.tag(
            MaterialPageRoute<void>(builder: (_) => const Scaffold()),
            AppRoutes.home,
          ),
        ),
      ),
    ),
  );
  await tester.pumpAndSettle();
  if (!underTrail) return;
  // Beside the side menu, opened from home: "Back" is over the page.
  unawaited(
    tester
        .state<NavigatorState>(find.byType(Navigator))
        .push(
          RouteLayout.tag(
            MaterialPageRoute<void>(builder: (_) => page),
            AppRoutes.patientSections,
          ),
        ),
  );
  await tester.pumpAndSettle();
}

PatientFileActions _all(void Function(String) tapped) => PatientFileActions(
  onAskDoctor: () => tapped('doctor'),
  onAskAi: () => tapped('ai'),
  onCaseChat: () => tapped('chat'),
  onDiscussCase: () => tapped('discuss'),
  onToggleMark: () => tapped('mark'),
  onDelete: () => tapped('delete'),
);

Future<void> _scrollDown(WidgetTester tester) async {
  await tester.drag(find.byType(CustomScrollView), const Offset(0, -600));
  await tester.pumpAndSettle();
}

void main() {
  testWidgets('every action of the owner works, in both directions', (
    tester,
  ) async {
    for (final rtl in [false, true]) {
      final tapped = <String>[];
      await _pump(tester, _overview(), actions: _all(tapped.add), rtl: rtl);
      expect(tester.takeException(), isNull);
      for (final (key, name) in [
        ('patient-action-ask-doctor', 'doctor'),
        ('patient-action-ask-ai', 'ai'),
        ('patient-action-case-chat', 'chat'),
        ('patient-action-discuss-case', 'discuss'),
        ('patient-action-mark', 'mark'),
      ]) {
        await tester.tap(_key(key));
        expect(tapped.last, name);
      }
    }
  }, variant: _widths);

  testWidgets('an odd number of actions fits too', (tester) async {
    var chats = 0;
    await _pump(
      tester,
      _overview(),
      actions: PatientFileActions(
        onAskDoctor: () {},
        onAskAi: () {},
        onCaseChat: () => chats++,
      ),
    );
    await tester.tap(_key('patient-action-case-chat'));
    expect(chats, 1);
    expect(tester.takeException(), isNull);
  }, variant: _widths);

  testWidgets('with "Back" over the page, the name starts where the text under '
      'it does', (tester) async {
    addTearDown(DesktopShellController.instance.reset);
    for (final rtl in [false, true]) {
      DesktopShellController.instance.reset();
      await tester.pumpWidget(const SizedBox());
      await _pump(
        tester,
        _overview(),
        actions: _all((_) {}),
        rtl: rtl,
        underTrail: true,
      );
      expect(tester.takeException(), isNull);
      expect(_key('page-trail-back'), findsOneWidget);
      expect(_key('patient-file-back'), findsNothing);
      double start(Finder f) {
        final rect = tester.getRect(f);
        return rtl ? _widths.currentValue! - rect.right : rect.left;
      }

      final edge = start(_key('patient-file-header'));
      expect(start(_key('patient-file-name')), edge + (_wide ? 24 : 16));
      await _scrollDown(tester);
      expect(
        start(
          find.descendant(
            of: _key('patient-file-bar'),
            matching: _key('patient-file-name'),
          ),
        ),
        _wide ? NLDesktopPageHeader.gutter : 16,
      );
    }
  }, variant: _widths);

  testWidgets('many open registries with long names: each has its name and '
      'number on a wide page, the phone has one summary', (tester) async {
    PatientOverview patient({required bool owner}) => _overview((d) {
      const names = [
        'AKI',
        'CKD',
        'Control group',
        'Glomerular disease (GN)',
        'Autosomal dominant tubulointerstitial kidney disease and others',
      ];
      d['is_owner'] = owner;
      d['episodes'] = [
        for (final (i, name) in names.indexed)
          {
            'id': i + 1,
            'name': name,
            'status': 'open',
            'completeness': {'percent': 11 + i, 'missing_count': 40},
          },
      ];
    });
    for (final (owner, rtl) in [(true, false), (false, false), (false, true)]) {
      // A new page, not the scrolled one with the patient before.
      await tester.pumpWidget(const SizedBox());
      await _pump(
        tester,
        patient(owner: owner),
        actions: owner ? _all((_) {}) : PatientFileActions(onCaseChat: () {}),
        rtl: rtl,
      );
      expect(tester.takeException(), isNull);
      final box = tester.getRect(_key('patient-file-header'));
      if (!_wide) {
        // The names in two lines, and the average of 11 to 15.
        final names = tester.renderObject<RenderParagraph>(
          find.descendant(
            of: _key('summary-registry-names'),
            matching: find.textContaining('AKI'),
          ),
        );
        expect(names.size.height, lessThan(60));
        expect(_inside('summary-registry-names', '5 registries'), findsOne);
        expect(_inside('summary-completeness', '13%'), findsOne);
        expect(
          _inside('summary-completeness', 'Average of 5 registries'),
          findsOne,
        );
        expect(find.text('11%'), findsNothing);
        await _scrollDown(tester);
        expect(tester.takeException(), isNull);
        continue;
      }
      expect(_key('summary-completeness'), findsNothing);
      for (var i = 0; i < 5; i++) {
        final number = tester.getRect(
          _inside('summary-registries', '${11 + i}%'),
        );
        expect(number.left, greaterThan(box.left));
        expect(number.right, lessThan(box.right));
      }
      for (final name in ['AKI', 'CKD']) {
        final text = tester.renderObject<RenderParagraph>(
          _inside('summary-registries', name),
        );
        expect(text.didExceedMaxLines, isFalse, reason: name);
      }
      expect(box.height, lessThan(420));

      await _scrollDown(tester);
      expect(tester.takeException(), isNull);
    }
  }, variant: _widths);

  testWidgets('the phone summary counts the open registries only', (
    tester,
  ) async {
    await _pump(
      tester,
      _overview(
        (d) => d['episodes'] = [
          for (final (i, status) in ['open', 'open', 'submitted'].indexed)
            {
              'id': i + 1,
              'name': 'Registry $i',
              'status': status,
              'completeness': {'percent': 20 + i * 30, 'missing_count': 4},
            },
        ],
      ),
    );
    if (_wide) return;
    expect(
      _inside('summary-registry-names', '3 registries · 2 open'),
      findsOne,
    );
    expect(_inside('summary-completeness', '35%'), findsOne);
  }, variant: _widths);

  testWidgets('one registry says since when it is open', (tester) async {
    await _pump(
      tester,
      _overview((d) => d['episodes'] = [(d['episodes'] as List).first]),
    );
    expect(_inside('summary-registry', 'CKD · G3b'), findsOneWidget);
    expect(_inside('summary-registry', 'Since 2 Mar'), findsOneWidget);
    expect(_inside('summary-completeness', '62%'), findsOneWidget);
    expect(_inside('summary-completeness', '9 missing'), findsOneWidget);
    expect(_key('summary-owner'), findsNothing);
  }, variant: _widths);

  testWidgets('a closed file: its state, view only, no Review', (tester) async {
    await _pump(
      tester,
      _overview((d) {
        d['episodes'] = [(d['episodes'] as List)[1]];
        d['permissions'] = {'edit': false, 'delete': false};
        d['is_owner'] = false;
      }),
    );
    expect(_inside('summary-registry', 'Submitted · 20 Oct'), findsOneWidget);
    expect(_key('patient-view-only'), findsOneWidget);
    expect(_key('summary-completeness'), findsNothing);
    expect(_key('patient-file-review'), findsNothing);
    expect(_key('patient-file-add-data'), findsNothing);
    expect(
      find.descendant(
        of: _key('patient-file-header'),
        matching: find.byIcon(Icons.lock_outline_rounded),
      ),
      findsOneWidget,
    );
    // Whose case it is: in the header on the desktop, on the phone in the
    // care team card.
    expect(_key('summary-owner'), _wide ? findsOneWidget : findsNothing);
  }, variant: _widths);

  testWidgets('scrolled: the name, the buttons and the tabs stay on top', (
    tester,
  ) async {
    PatientEpisode? reviewed;
    final tapped = <String>[];
    await _pump(
      tester,
      _overview(),
      actions: _all(tapped.add),
      onReview: (e) => reviewed = e,
      // Low enough for the file to be longer than the window.
      height: _wide ? 480 : 800,
    );
    expect(_key('patient-file-bar'), findsNothing);

    await _scrollDown(tester);
    final bar = tester.getRect(_key('patient-file-bar'));
    expect(bar.top, 0);
    expect(tester.getRect(find.byType(NLTabs)).top, bar.bottom);
    expect(_inside('patient-file-bar', 'Ahmed Mostafa Ali'), findsOneWidget);
    // One of each for the keyboard and screen readers, not two.
    await tester.tap(_key('patient-action-mark'));
    expect(tapped, ['mark']);
    await tester.tap(_key('patient-file-review'));
    expect(reviewed?.id, '7');

    // Back at the top: the whole header again.
    await tester.drag(find.byType(CustomScrollView), const Offset(0, 900));
    await tester.pumpAndSettle();
    expect(_key('patient-file-bar'), findsNothing);
    expect(tester.getRect(_key('patient-file-header')).top, _wide ? 16 : 0);
    expect(tester.takeException(), isNull);
  }, variant: _widths);

  testWidgets('a phone has the short tab names', (tester) async {
    await _pump(tester, _overview());
    final phone = _widths.currentValue! < 600;
    expect(find.text('Labs & trends'), phone ? findsNothing : findsOneWidget);
    await tester.tap(find.text(phone ? 'Labs' : 'Labs & trends'));
    await tester.pumpAndSettle();
    expect(find.text('labs tab body'), findsOneWidget);
  }, variant: _widths);

  testWidgets('an empty banner takes no room above the tabs', (tester) async {
    double tabsTop() => tester.getRect(find.byType(NLTabs)).top;
    await _pump(tester, _overview());
    final without = tabsTop();
    await _pump(
      tester,
      _overview(),
      notice: const GapAbove(gap: 12, child: SizedBox.shrink()),
    );
    expect(tabsTop(), without);
    await _pump(
      tester,
      _overview(),
      notice: const GapAbove(gap: 12, child: SizedBox(height: 30)),
    );
    // Where the tabs stand right under it, it keeps a gap below too.
    final below = _wide ? 0 : 12;
    expect(tabsTop(), without + 42 + below);
  }, variant: _widths);

  testWidgets('"Saved yesterday", never "1 days ago"', (tester) async {
    late BuildContext context;
    await tester.pumpWidget(
      BlocProvider<LocalizationBloc>(
        create: (_) => LocalizationBloc(),
        child: Builder(
          builder: (c) {
            context = c;
            return const SizedBox.shrink();
          },
        ),
      ),
    );
    final now = DateTime.now();
    final yesterday = DateTime(now.year, now.month, now.day - 1);
    expect(
      savedAgo(
        context,
        yesterday,
        now: DateTime(now.year, now.month, now.day, 12),
      ),
      'Saved yesterday',
    );
  });
}
