import 'dart:convert';
import 'dart:io';

import 'package:egy_akin/exports.dart';
import 'package:egy_akin/features/v4_patient_api/patient_api_models.dart';
import 'package:egy_akin/features/v4_patients_list/presentation/patients_list_cubit.dart';
import 'package:egy_akin/features/v4_patients_list/presentation/patients_list_page.dart';
import 'package:flutter_test/flutter_test.dart';

dynamic _c(String name) =>
    jsonDecode(File('test/fixtures/api/v4/contract/$name').readAsStringSync());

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

Future<void> _pump(
  WidgetTester tester,
  PatientsListCubit cubit, {
  ValueChanged<String>? onOpen,
}) async {
  final look = _looks.currentValue!;
  tester.view.physicalSize = Size(look.width, 1600);
  tester.view.devicePixelRatio = 1;
  addTearDown(tester.view.reset);
  await tester.pumpWidget(
    MultiBlocProvider(
      providers: [
        BlocProvider<ThemeBloc>(create: (_) => ThemeBloc()),
        BlocProvider<LocalizationBloc>(create: (_) => LocalizationBloc()),
      ],
      child: ScreenUtilInit(
        designSize: const Size(390, 844),
        builder: (_, __) => MaterialApp(
          theme: ThemeData(
            brightness: look.dark ? Brightness.dark : Brightness.light,
          ),
          builder: (context, c) => Directionality(
            textDirection: look.rtl ? TextDirection.rtl : TextDirection.ltr,
            child: c!,
          ),
          home: BlocProvider.value(
            value: cubit,
            child: V4PatientsListScreen(
              title: 'Follow-up due',
              onOpen: onOpen ?? (_) {},
            ),
          ),
        ),
      ),
    ),
  );
  await tester.pumpAndSettle();
}

void main() {
  test('cubit sends filters and pages', () async {
    final asked = <String>[];
    final cubit = PatientsListCubit((page, filters) async {
      asked.add('$page:${filters['follow_up_due']}');
      final body = _c('patients-list.json') as Map;
      body['meta'] = {'current_page': page, 'last_page': 2, 'total': 4};
      return PatientListPage.fromResponse(body);
    }, filters: const {'follow_up_due': 1});
    await cubit.load();
    expect(cubit.state.items, hasLength(2));
    expect(cubit.state.hasMore, isTrue);
    await cubit.loadMore();
    expect(cubit.state.items, hasLength(4));
    expect(cubit.state.hasMore, isFalse);
    expect(asked, ['1:1', '2:1']);
    await cubit.setFilters(const {'follow_up_due': 1, 'center': 3});
    expect(asked.last, '1:1');
    expect(cubit.state.filters['center'], 3);
  });

  testWidgets('rows: masked name for non-owner, completeness, tap opens', (
    tester,
  ) async {
    final opened = <String>[];
    final cubit = PatientsListCubit(
      (_, __) async => PatientListPage.fromResponse(_c('patients-list.json')),
    )..load();
    await _pump(tester, cubit, onOpen: opened.add);
    expect(tester.takeException(), isNull);
    expect(find.textContaining('Ahmed Mostafa Ali'), findsOneWidget);
    // In a right to left line an English name keeps its own direction.
    expect(
      find.byWidgetPredicate(
        (w) =>
            w is Text &&
            w.data?.replaceAll(RegExp('[\u2068\u2069]'), '') ==
                'S*** H***** I*******',
      ),
      findsOneWidget,
    );
    expect(find.byIcon(Icons.lock_outline_rounded), findsOneWidget);
    expect(find.text('62%'), findsOneWidget);
    expect(find.text('CKD · G3b'), findsOneWidget);
    await tester.tap(find.byKey(const ValueKey('patient-row-45')));
    expect(opened, ['45']);
  }, variant: _looks);

  testWidgets('empty and error states', (tester) async {
    final empty = PatientsListCubit(
      (_, __) async =>
          PatientListPage.fromResponse({'value': true, 'data': []}),
    )..load();
    await _pump(tester, empty);
    expect(find.byKey(const ValueKey('patients-empty')), findsOneWidget);

    var calls = 0;
    final failing = PatientsListCubit((_, __) async {
      calls++;
      throw Exception('offline');
    })..load();
    await _pump(tester, failing);
    expect(find.byKey(const ValueKey('patients-retry')), findsOneWidget);
    await tester.tap(find.byKey(const ValueKey('patients-retry')));
    await tester.pumpAndSettle();
    expect(calls, 2);
  }, variant: _looks);

  testWidgets('a phone card names two registries, then how many more', (
    tester,
  ) async {
    final body = _c('patients-list.json') as Map;
    final patient = (body['data'] as List).first as Map;
    final episode = (patient['episodes'] as List).first as Map;
    patient['episodes'] = [
      for (final (i, name) in ['AKI', 'CKD', 'Dialysis', 'GN'].indexed)
        {...episode, 'id': 90 + i, 'name': name},
    ];
    final cubit = PatientsListCubit(
      (_, __) async => PatientListPage.fromResponse(body),
    )..load();
    await _pump(tester, cubit);
    expect(tester.takeException(), isNull);
    final more = find.byKey(ValueKey('patient-more-${patient['id']}'));
    if (_looks.currentValue!.width >= 900) {
      expect(more, findsNothing);
      return;
    }
    expect(more, findsOneWidget);
    expect(
      find.descendant(of: more, matching: find.textContaining('+2')),
      findsOneWidget,
    );
    expect(find.textContaining('Dialysis'), findsNothing);
  }, variant: _looks);

  testWidgets('desktop: one table across the page; phone: a card per patient', (
    tester,
  ) async {
    final cubit = PatientsListCubit(
      (_, __) async => PatientListPage.fromResponse(_c('patients-list.json')),
    )..load();
    await _pump(tester, cubit);
    final desktop = _looks.currentValue!.width >= 900;
    expect(
      find.byKey(const ValueKey('patients-table')),
      desktop ? findsOneWidget : findsNothing,
    );
    expect(find.byType(PatientListRow), desktop ? findsNothing : findsWidgets);
    if (desktop) {
      // The table is wider than the old 760 column.
      final table = tester.getRect(
        find.byKey(const ValueKey('patients-table')),
      );
      expect(table.width, greaterThan(1100));
      expect(find.text('Registries'), findsOneWidget);
    }
    expect(tester.takeException(), isNull);
  }, variant: _looks);
}
