import 'dart:async';

import 'package:egy_akin/exports.dart';
import 'package:egy_akin/features/v4_completeness/domain/completeness.dart';
import 'package:egy_akin/features/v4_completeness/presentation/pages/review_screen.dart';
import 'package:egy_akin/features/v4_insights/data/insights_api.dart';
import 'package:egy_akin/features/v4_insights/presentation/insights_cubit.dart';
import 'package:flutter_test/flutter_test.dart';

import '../desktop_harness.dart';

const _line = ValueKey('review-unlinked-medicines');

UnlinkedMedicinesNotice? _parse(Object? notices) => InsightList.fromResponse({
  'value': true,
  'data': const [],
  'notices': notices,
}).unlinkedMedicines;

class _Api implements InsightsApi {
  _Api({this.fail = false});

  final bool fail;

  @override
  Future<InsightList> insights(
    String patientId, {
    String? episodeId,
    String? sectionId,
  }) async {
    if (fail) throw Exception('offline');
    return const InsightList(
      unlinkedMedicines: UnlinkedMedicinesNotice(count: 2),
    );
  }

  @override
  Future<void> dismiss(
    String patientId,
    String rule,
    InsightDismissReason reason, {
    String? note,
    String? episodeId,
  }) async {}

  @override
  Future<void> restore(
    String patientId,
    String rule, {
    String? episodeId,
  }) async {}
}

Future<void> _pump(
  WidgetTester tester,
  Future<UnlinkedMedicinesNotice?> Function()? load,
) async {
  await pumpDesktop(
    tester,
    ReviewScreen(
      load: () async => const CompletenessReport(percent: 100),
      loadUnlinkedMedicines: load,
      onGoToField: (_, _) {},
      onSubmit: ({required withMissing}) async {},
    ),
  );
  await tester.pumpAndSettle();
}

void main() {
  test('reads the notice the server sends', () {
    final notice = _parse([
      {'code': 'another_notice', 'message': 'Not about medicines'},
      {'code': 'medicines_not_linked', 'count': 2, 'message': 'Two medicines.'},
    ]);
    expect(notice?.count, 2);
    expect(notice?.message, 'Two medicines.');
  });

  test('absent or unknown shapes give no notice', () {
    expect(
      InsightList.fromResponse({'data': const []}).unlinkedMedicines,
      null,
    );
    for (final raw in <Object?>[
      null,
      const [],
      'text',
      3,
      {'code': 'medicines_not_linked', 'count': 2},
      ['medicines_not_linked', null, 5],
      [
        {'code': 'another_notice', 'count': 2, 'message': 'x'},
      ],
      [
        {'code': 'medicines_not_linked'},
      ],
      [
        {'code': 'medicines_not_linked', 'count': 0, 'message': 'x'},
      ],
      [
        {
          'code': 'medicines_not_linked',
          'count': {'n': 1},
          'message': ['x'],
        },
      ],
    ]) {
      expect(_parse(raw), isNull, reason: '$raw');
    }
  });

  test('cubit: reads the notice, quiet on failure', () async {
    final ok = InsightsCubit(_Api(), '45');
    expect((await ok.unlinkedMedicines('7'))?.count, 2);
    final failing = InsightsCubit(_Api(fail: true), '45');
    expect(await failing.unlinkedMedicines('7'), isNull);
    await ok.close();
    await failing.close();
  });

  testWidgets("Review shows the server's sentence and still submits", (
    tester,
  ) async {
    await _pump(
      tester,
      () async => const UnlinkedMedicinesNotice(count: 2, message: 'Two.'),
    );
    expect(
      find.descendant(of: find.byKey(_line), matching: find.text('Two.')),
      findsOneWidget,
    );
    expect(find.byKey(const ValueKey('review-final-submit')), findsOneWidget);
    expect(tester.takeException(), isNull);
  }, variant: desktopWidths);

  testWidgets('Review words it itself when the sentence is missing', (
    tester,
  ) async {
    await _pump(tester, () async => const UnlinkedMedicinesNotice(count: 3));
    expect(
      find.text(
        'Medicines typed by hand and not linked to the medicines list: 3. The medicine rules cannot read them.',
      ),
      findsOneWidget,
    );
  }, variant: desktopWidths);

  testWidgets('one medicine has its own wording', (tester) async {
    await _pump(tester, () async => const UnlinkedMedicinesNotice(count: 1));
    expect(
      find.text(
        'One medicine is typed by hand and not linked to the medicines list, so the medicine rules cannot read it.',
      ),
      findsOneWidget,
    );
  }, variant: desktopWidths);

  testWidgets('no notice, a failed or a slow read leave the review as it was', (
    tester,
  ) async {
    for (final load in <Future<UnlinkedMedicinesNotice?> Function()?>[
      null,
      () async => null,
      () async => throw Exception('offline'),
      () => Completer<UnlinkedMedicinesNotice?>().future,
    ]) {
      await _pump(tester, load);
      expect(find.byKey(_line), findsNothing);
      expect(find.byKey(const ValueKey('review-final-submit')), findsOneWidget);
      expect(tester.takeException(), isNull);
      await tester.pumpWidget(const SizedBox());
    }
  }, variant: desktopWidths);
}
