import 'package:egy_akin/app/theme/new_look/new_look.dart';
import 'package:egy_akin/exports.dart';
import 'package:egy_akin/features/v4_completeness/domain/completeness.dart';
import 'package:egy_akin/features/v4_insights/data/insights_api.dart';
import 'package:egy_akin/features/v4_patient_file/domain/patient_attention.dart';
import 'package:egy_akin/features/v4_patient_file/domain/patient_overview.dart';
import 'package:egy_akin/features/v4_patient_file/presentation/attention_cubit.dart';
import 'package:egy_akin/features/v4_patient_file/presentation/widgets/attention_card.dart';
import 'package:flutter_test/flutter_test.dart';

import '../desktop_harness.dart';

ReviewWarning _rule(
  String key, {
  String severity = 'review',
  String kind = 'out_of_range',
  List<String> questions = const ['1'],
}) => ReviewWarning(
  message: 'Rule $key',
  ruleKey: key,
  severity: severity,
  kind: kind,
  questionIds: questions,
  sectionId: '4',
);

const _missing = SectionMissing(
  sectionId: '6',
  name: 'Labs',
  missing: [
    MissingQuestion(questionId: '10', question: 'Basal creatinine'),
    MissingQuestion(questionId: '11', question: 'Urine ACR'),
  ],
);

PatientAttention _attention(CompletenessReport report) =>
    PatientAttention.fromReports([(episodeId: '7', report: report)]);

PatientOverview _overview({bool canEdit = true, bool followUpDue = false}) =>
    PatientOverview(
      id: '45',
      isOwner: true,
      canEdit: canEdit,
      followUpDue: followUpDue,
      episodes: const [PatientEpisode(id: '7', name: 'AKI')],
    );

void main() {
  group('what goes where', () {
    test('most severe alerts first, data quality among values to check', () {
      final a = _attention(
        CompletenessReport(
          percent: 50,
          insights: [
            _rule('info', severity: 'info'),
            _rule('review'),
            _rule('units', kind: 'data_quality', questions: ['3']),
            _rule('warning', severity: 'warning'),
            _rule('critical', severity: 'critical'),
          ],
          warnings: const [
            ReviewWarning(message: '22 is unusual', questionIds: ['71']),
          ],
        ),
      );
      expect(a.alerts.map((f) => f.rule), [
        'critical',
        'warning',
        'review',
        'info',
      ]);
      expect(a.criticalCount, 1);
      expect(a.checks.map((f) => f.finding.message), [
        'Rule units',
        '22 is unusual',
      ]);
    });

    test('a critical contradiction or data-quality rule is an alert', () {
      final a = _attention(
        CompletenessReport(
          percent: 50,
          insights: [
            _rule('units', kind: 'data_quality', severity: 'critical'),
          ],
          warnings: [_rule('clash', kind: 'x', severity: 'critical')],
        ),
      );
      expect(a.criticalCount, 2);
      expect(a.checks, isEmpty);
    });

    test('a mild rule about a missing answer goes under that answer', () {
      final a = _attention(
        CompletenessReport(
          percent: 50,
          sections: const [_missing],
          insights: [
            _rule(
              'acr',
              kind: 'missing_data',
              severity: 'info',
              questions: ['11'],
            ),
            _rule(
              'biopsy',
              kind: 'missing_data',
              severity: 'warning',
              questions: ['10'],
            ),
            _rule('other', kind: 'missing_data', questions: ['99']),
          ],
        ),
      );
      expect(a.alerts.map((f) => f.rule), ['biopsy', 'other']);
      expect(a.missing.first.questionId, '11');
      expect(a.missing.first.note?.rule, 'acr');
      expect(a.missingCount, 2);
    });

    test('the same rule, or the same answer to check, shows once', () {
      final report = CompletenessReport(
        percent: 50,
        insights: [
          _rule('k', severity: 'warning'),
          _rule('units', kind: 'data_quality', questions: ['71']),
        ],
        warnings: const [
          ReviewWarning(message: '22 is unusual', questionIds: ['71']),
        ],
      );
      final a = PatientAttention.fromReports([
        (episodeId: '7', report: report),
        (episodeId: '9', report: report),
      ]);
      expect(a.alerts.single.episodeIds, ['7', '9']);
      expect(a.checks.single.rule, 'units');
    });

    test('each open registry has its own missing answers', () {
      final a = PatientAttention.fromReports([
        (episodeId: '7', report: const CompletenessReport(percent: 100)),
        (
          episodeId: '9',
          report: CompletenessReport(
            percent: 50,
            sections: const [_missing],
            insights: [
              _rule(
                'acr',
                kind: 'missing_data',
                severity: 'info',
                questions: ['11'],
              ),
            ],
          ),
        ),
      ]);
      expect(a.registries.single.episodeId, '9');
      expect(a.registries.single.count, 2);
      expect(a.missing.first.note?.rule, 'acr');
      expect(a.alerts, isEmpty);
    });

    test('a dismissed rule leaves every list; the answer stays missing', () {
      final a = _attention(
        CompletenessReport(
          percent: 50,
          sections: const [_missing],
          insights: [
            _rule('k'),
            _rule('acr', kind: 'missing_data', questions: ['11']),
          ],
        ),
      );
      expect(a.without('k').alerts, isEmpty);
      final b = a.without('acr');
      expect(b.missing.map((m) => m.note), [null, null]);
      expect(b.missingCount, 2);
    });
  });

  group('cubit', () {
    test('a failed first read is failed, never "nothing"', () async {
      final cubit = AttentionCubit((_) async => throw Exception('offline'));
      await cubit.load(_overview());
      expect(cubit.state.failed, isTrue);
      expect(cubit.state.data, isNull);
    });

    test('a failed refresh keeps the list and says so', () async {
      var fail = false;
      final cubit = AttentionCubit((_) async {
        if (fail) throw Exception('offline');
        return CompletenessReport(percent: 1, insights: [_rule('k')]);
      });
      await cubit.load(_overview());
      fail = true;
      await cubit.reload();
      expect(cubit.state.data?.alerts.single.rule, 'k');
      expect(cubit.state.failed, isTrue);
    });

    test('a submitted case lists only what is not locked', () async {
      Future<AttentionState> read(
        EpisodeStatus status,
        Future<Set<String>> Function(String) open,
      ) async {
        final cubit = AttentionCubit(
          (_) async =>
              const CompletenessReport(percent: 50, sections: [_missing]),
          openQuestions: open,
        );
        await cubit.load(
          PatientOverview(
            id: '45',
            isOwner: true,
            episodes: [PatientEpisode(id: '7', name: 'AKI', status: status)],
          ),
        );
        addTearDown(cubit.close);
        return cubit.state;
      }

      final closed = await read(
        EpisodeStatus.submitted,
        (_) async => {'11', '20'},
      );
      expect(closed.data!.missing.single.questionId, '11');
      expect(closed.data!.missingCount, 1);
      // Which ones are locked could not be read: none is offered.
      final unknown = await read(
        EpisodeStatus.submitted,
        (_) async => throw Exception('offline'),
      );
      expect(unknown.data!.missingCount, 0);
      final running = await read(
        EpisodeStatus.open,
        (_) async => fail('not asked for an open case'),
      );
      expect(running.data!.missingCount, 2);
    });

    test('an answer several registries miss is shared, unless a rule speaks '
        'about it', () {
      CompletenessReport report(
        List<String> ids, {
        List<ReviewWarning> insights = const [],
      }) => CompletenessReport(
        percent: 10,
        missingCount: ids.length,
        insights: insights,
        sections: [
          SectionMissing(
            sectionId: '6',
            name: 'Labs',
            missing: [
              for (final id in ids)
                MissingQuestion(questionId: id, question: id),
            ],
          ),
        ],
      );
      final a = PatientAttention.fromReports([
        (
          episodeId: '7',
          report: report(
            ['1', '2', '3'],
            insights: [
              _rule(
                'why',
                kind: 'missing_data',
                severity: 'info',
                questions: ['2'],
              ),
            ],
          ),
        ),
        (episodeId: '8', report: report(['1', '2', '4'])),
      ]);
      expect(a.shared.map((m) => m.questionId), ['1']);
      // The first registry's question opens; the counts stay the server's.
      expect(a.shared.single.episodeId, '7');
      expect(a.registries.map((r) => r.count), [3, 3]);
      final one = PatientAttention.fromReports([
        (episodeId: '7', report: report(['1', '2'])),
      ]);
      expect(one.shared, isEmpty);
    });

    test('an older answer never replaces a newer one', () async {
      final calls = <Completer<CompletenessReport>>[];
      final cubit = AttentionCubit((_) {
        calls.add(Completer());
        return calls.last.future;
      });
      final first = cubit.load(_overview());
      final second = cubit.reload();
      calls[1].complete(
        CompletenessReport(percent: 1, insights: [_rule('new')]),
      );
      await second;
      calls[0].complete(
        CompletenessReport(percent: 1, insights: [_rule('old')]),
      );
      await first;
      expect(cubit.state.data?.alerts.single.rule, 'new');
    });

    test('reads the main episode first, then the other open ones', () {
      const o = PatientOverview(
        id: '45',
        isOwner: true,
        episodes: [
          PatientEpisode(id: '1', name: 'AKI', status: EpisodeStatus.ended),
          PatientEpisode(id: '2', name: 'CKD'),
          PatientEpisode(id: '3', name: 'HD'),
          PatientEpisode(id: '4', name: 'Pregnancy', isPopulation: true),
        ],
      );
      expect(AttentionCubit.episodesOf(o), ['2', '3']);
      expect(
        AttentionCubit.episodesOf(
          const PatientOverview(id: '1', isOwner: true),
        ),
        [null],
      );
    });
  });

  group('card', () {
    Future<void> pump(
      WidgetTester tester,
      AttentionState state, {
      PatientOverview? overview,
      AttentionActions actions = const AttentionActions(),
      ValueChanged<String?>? onFillMissing,
      bool rtl = false,
      bool dark = false,
    }) => pumpDesktop(
      tester,
      Scaffold(
        body: SingleChildScrollView(
          child: AttentionCard(
            overview: overview ?? _overview(),
            state: state,
            wide: desktopWidths.currentValue! >= 900,
            actions: actions,
            onFillMissing: onFillMissing ?? (_) {},
            onFollowUp: () {},
          ),
        ),
      ),
      rtl: rtl,
      dark: dark,
    );

    testWidgets('many alerts: the serious ones, then Show all', (tester) async {
      final shown = <String?>{};
      await pump(
        tester,
        AttentionState(
          data: _attention(
            CompletenessReport(
              percent: 50,
              insights: [
                for (var i = 0; i < 12; i++) _rule('r$i'),
                _rule('c1', severity: 'critical'),
              ],
            ),
          ),
        ),
        actions: AttentionActions(onShown: (f) => shown.add(f.rule)),
        rtl: true,
        dark: true,
      );
      expect(tester.takeException(), isNull);
      expect(
        find.byKey(const ValueKey('attention-critical-count')),
        findsOneWidget,
      );
      expect(shown, {'c1', 'r0', 'r1'});
      expect(find.text('Rule r2'), findsNothing);
      await tester.tap(find.text('Show all (13)'));
      await tester.pumpAndSettle();
      expect(find.text('Rule r11'), findsOneWidget);
      expect(shown.length, 13);
    }, variant: desktopWidths);

    testWidgets('a wide card is two even columns, missing answers side by '
        'side', (tester) async {
      await pump(
        tester,
        AttentionState(
          data: _attention(
            CompletenessReport(
              percent: 50,
              insights: [for (var i = 0; i < 3; i++) _rule('r$i')],
              sections: [
                SectionMissing(
                  sectionId: '6',
                  name: 'Labs',
                  missing: [
                    for (var i = 0; i < 3; i++)
                      MissingQuestion(
                        questionId: '2$i',
                        question: 'Missing $i',
                      ),
                  ],
                ),
              ],
            ),
          ),
        ),
      );
      expect(tester.takeException(), isNull);
      final wide = desktopWidths.currentValue! >= 900;
      expect(
        find.byKey(const ValueKey('attention-columns')),
        wide ? findsOneWidget : findsNothing,
      );
      final first = tester.getRect(find.text('Missing 0'));
      final second = tester.getRect(find.text('Missing 1'));
      if (wide) {
        expect(first.top, second.top);
        expect(
          first.left,
          greaterThan(tester.getRect(find.text('Rule r0')).right),
        );
      }
    }, variant: desktopWidths);

    testWidgets('what two registries miss shows once, then what each misses', (
      tester,
    ) async {
      CompletenessReport report(List<String> names) => CompletenessReport(
        percent: 10,
        missingCount: 20,
        sections: [
          SectionMissing(
            sectionId: '6',
            name: 'Labs',
            missing: [
              for (final n in names)
                MissingQuestion(questionId: n, question: n),
            ],
          ),
        ],
      );
      for (final rtl in [false, true]) {
        await pump(
          tester,
          AttentionState(
            data: PatientAttention.fromReports([
              (episodeId: '7', report: report(['Country', 'Donor type'])),
              (episodeId: '8', report: report(['Country', 'CKD stage'])),
            ]),
          ),
          overview: const PatientOverview(
            id: '45',
            isOwner: true,
            canEdit: true,
            episodes: [
              PatientEpisode(id: '7', name: 'AKI'),
              PatientEpisode(id: '8', name: 'CKD'),
            ],
          ),
          rtl: rtl,
        );
        expect(tester.takeException(), isNull);
        expect(find.text('Country'), findsOneWidget);
        expect(
          find.descendant(
            of: find.byKey(const ValueKey('attention-missing-shared')),
            matching: find.text('Country'),
          ),
          findsOneWidget,
        );
        expect(find.text('Donor type'), findsOneWidget);
        expect(find.text('CKD stage'), findsOneWidget);
        expect(find.text('Fill missing'), findsNWidgets(2));
      }
    }, variant: desktopWidths);

    testWidgets('an info alert is marked Note, on the warning fill', (
      tester,
    ) async {
      await pump(
        tester,
        AttentionState(
          data: _attention(
            CompletenessReport(
              percent: 50,
              insights: [
                _rule('lipids', severity: 'info'),
                _rule('rise', severity: 'warning'),
              ],
              warnings: const [
                ReviewWarning(message: '22 is unusual', questionIds: ['71']),
              ],
            ),
          ),
        ),
      );
      expect(find.text('Note'), findsOneWidget);
      expect(find.text('Rule lipids'), findsOneWidget);
      expect(
        find.descendant(
          of: find.byKey(const ValueKey('attention-alert-lipids')),
          matching: find.byIcon(Icons.notifications_active_outlined),
        ),
        findsOneWidget,
      );
      expect(
        find.descendant(
          of: find.byKey(const ValueKey('attention-alert-lipids')),
          matching: find.byIcon(Icons.info_outline_rounded),
        ),
        findsNothing,
      );
      final fill = tester
          .widget<Material>(
            find
                .descendant(
                  of: find.byKey(const ValueKey('attention-alert-lipids')),
                  matching: find.byType(Material),
                )
                .first,
          )
          .color;
      expect(fill, NewLookColors.light.warningFill);
      expect(fill, isNot(NewLookColors.light.infoFill));

      final check = tester.widget<Material>(
        find
            .descendant(
              of: find.byKey(const ValueKey('attention-check-0')),
              matching: find.byType(Material),
            )
            .first,
      );
      expect(check.color, isNot(NewLookColors.light.warningFill));
    });

    testWidgets('two alerts about one reading say what differs', (
      tester,
    ) async {
      ReviewWarning about(String key, String title) => ReviewWarning(
        message: 'Why $key',
        title: title,
        ruleKey: key,
        severity: 'review',
        kind: 'trend_alert',
        questionIds: const ['71'],
        sectionId: '4',
      );
      await pump(
        tester,
        AttentionState(
          data: _attention(
            CompletenessReport(
              percent: 50,
              insights: [
                about('graft', 'Creatinine 1.9'),
                about('rise', 'Creatinine 1.9'),
                about('lipids', 'No lipids'),
              ],
            ),
          ),
        ),
      );
      expect(find.text('Creatinine 1.9'), findsNWidgets(2));
      expect(find.text('Why graft'), findsOneWidget);
      expect(find.text('Why rise'), findsOneWidget);
      expect(find.text('Why lipids'), findsNothing);
    });

    testWidgets('critical alerts are not cut at three', (tester) async {
      await pump(
        tester,
        AttentionState(
          data: _attention(
            CompletenessReport(
              percent: 50,
              insights: [
                for (var i = 0; i < 5; i++) _rule('c$i', severity: 'critical'),
                _rule('r'),
              ],
            ),
          ),
        ),
      );
      expect(find.text('Rule c4'), findsOneWidget);
      expect(find.text('Rule r'), findsNothing);
    }, variant: desktopWidths);

    testWidgets('details: go to the question, dismiss with a reason', (
      tester,
    ) async {
      final opened = <String>[];
      final dismissed = <String>[];
      await pump(
        tester,
        AttentionState(
          data: _attention(
            CompletenessReport(
              percent: 50,
              sections: const [_missing],
              insights: [_rule('k', severity: 'critical')],
            ),
          ),
        ),
        actions: AttentionActions(
          openQuestion: (e, s, q) => opened.add('$e/$s/$q'),
          dismiss: (f, reason, note) async {
            dismissed.add('${f.rule}|${reason.value}');
            return true;
          },
        ),
      );
      await tester.tap(find.byKey(const ValueKey('attention-missing-10')));
      expect(opened, ['7/6/10']);

      await tester.tap(find.text('Rule k'));
      await tester.pumpAndSettle();
      await tester.tap(find.byKey(const ValueKey('insight-go-k')));
      await tester.pumpAndSettle();
      expect(opened.last, '7/4/1');
      expect(find.byKey(const ValueKey('attention-details')), findsNothing);

      await tester.tap(find.text('Rule k'));
      await tester.pumpAndSettle();
      await tester.tap(find.byKey(const ValueKey('insight-dismiss-k')));
      await tester.pumpAndSettle();
      await tester.tap(
        find.byKey(
          ValueKey('insight-reason-${InsightDismissReason.alreadyDone.value}'),
        ),
      );
      await tester.pumpAndSettle();
      await tester.tap(find.byKey(const ValueKey('insight-dismiss-send')));
      await tester.pumpAndSettle();
      expect(dismissed, ['k|already_done']);
      expect(find.byKey(const ValueKey('attention-details')), findsNothing);
    }, variant: desktopWidths);

    testWidgets('a viewer has no Dismiss', (tester) async {
      await pump(
        tester,
        AttentionState(
          data: _attention(
            CompletenessReport(percent: 50, insights: [_rule('k')]),
          ),
        ),
        overview: _overview(canEdit: false),
      );
      await tester.tap(find.text('Rule k'));
      await tester.pumpAndSettle();
      expect(find.byKey(const ValueKey('attention-details')), findsOneWidget);
      expect(find.byKey(const ValueKey('insight-dismiss-k')), findsNothing);
    }, variant: desktopWidths);

    testWidgets('nothing to show is one quiet line, unless the read failed', (
      tester,
    ) async {
      const nothing = PatientAttention();
      await pump(tester, const AttentionState(data: nothing));
      expect(find.byKey(const ValueKey('attention-quiet')), findsOneWidget);

      var retried = 0;
      await pump(
        tester,
        const AttentionState(data: nothing, failed: true),
        actions: AttentionActions(onRetry: () => retried++),
      );
      expect(find.byKey(const ValueKey('attention-quiet')), findsNothing);
      await tester.tap(find.byKey(const ValueKey('attention-retry')));
      expect(retried, 1);

      await pump(
        tester,
        const AttentionState(data: nothing),
        overview: _overview(followUpDue: true),
      );
      expect(find.byKey(const ValueKey('todo-follow-up')), findsOneWidget);
      expect(find.byKey(const ValueKey('attention-quiet')), findsNothing);
    }, variant: desktopWidths);

    PatientOverview withCompleteness({
      int missing = 0,
      bool? minimum = true,
      EpisodeStatus status = EpisodeStatus.open,
      bool second = false,
    }) => PatientOverview(
      id: '45',
      isOwner: true,
      episodes: [
        PatientEpisode(
          id: '7',
          name: 'AKI',
          status: status,
          completeness: EpisodeCompleteness(
            percent: 80,
            missingCount: missing,
            minimumComplete: minimum,
          ),
        ),
        if (second)
          const PatientEpisode(id: '9', name: 'Pregnancy', isPopulation: true),
      ],
    );

    testWidgets('missing data says if the minimum is reached', (tester) async {
      await pump(
        tester,
        AttentionState(
          data: _attention(
            const CompletenessReport(percent: 80, sections: [_missing]),
          ),
        ),
        overview: withCompleteness(missing: 2, minimum: false, second: true),
      );
      expect(find.text('Missing data · 2'), findsOneWidget);
      expect(find.text('AKI · Below minimum case'), findsOneWidget);
      expect(find.byKey(const ValueKey('attention-complete')), findsNothing);
    }, variant: desktopWidths);

    testWidgets('nothing missing: it says so, next to the minimum', (
      tester,
    ) async {
      await pump(
        tester,
        AttentionState(
          data: _attention(
            CompletenessReport(percent: 100, insights: [_rule('k')]),
          ),
        ),
        overview: withCompleteness(),
      );
      expect(find.text('All required answers are filled in.'), findsOneWidget);
      expect(find.text('Minimum reached'), findsOneWidget);

      await pump(
        tester,
        const AttentionState(data: PatientAttention()),
        overview: withCompleteness(),
      );
      expect(find.byKey(const ValueKey('attention-quiet')), findsOneWidget);
      expect(find.text('Minimum reached'), findsOneWidget);
    }, variant: desktopWidths);

    testWidgets('a closed file: no minimum', (tester) async {
      await pump(
        tester,
        const AttentionState(data: PatientAttention()),
        overview: withCompleteness(status: EpisodeStatus.submitted),
      );
      expect(find.byKey(const ValueKey('attention-minimum')), findsNothing);
    }, variant: desktopWidths);
  });
}
