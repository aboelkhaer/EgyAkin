import 'package:egy_akin/features/home/presentation/widgets/patients/patients_collapsing_header.dart';
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  testWidgets('the Patients header slides away and the list stays put', (
    tester,
  ) async {
    final hidden = ValueNotifier(false);
    final height = ValueNotifier(100.0);
    addTearDown(hidden.dispose);
    addTearDown(height.dispose);
    await tester.pumpWidget(
      MaterialApp(
        home: PatientsChrome(
          hidden: hidden,
          header: ValueListenableBuilder<double>(
            valueListenable: height,
            builder: (_, h, _) => SizedBox(key: const Key('header'), height: h),
          ),
          body: (_, inset) => ListView(
            key: const Key('list'),
            padding: EdgeInsets.only(top: inset),
            children: const [SizedBox(key: Key('first'), height: 50)],
          ),
        ),
      ),
    );

    final header = find.byKey(const Key('header'));
    final first = find.byKey(const Key('first'));
    expect(tester.getTopLeft(header).dy, 0);
    expect(tester.getTopLeft(first).dy, 100);

    hidden.value = true;
    await tester.pump();
    await tester.pump(const Duration(milliseconds: 120));
    expect(tester.getTopLeft(header).dy, inExclusiveRange(-100, 0));
    expect(tester.getTopLeft(first).dy, 100);
    await tester.pumpAndSettle();
    expect(tester.getBottomLeft(header).dy, 0);
    expect(tester.getTopLeft(first).dy, 100);

    hidden.value = false;
    await tester.pumpAndSettle();
    expect(tester.getTopLeft(header).dy, 0);

    height.value = 140;
    await tester.pump();
    expect(tester.getTopLeft(first).dy, 140);
  });
}
