import 'package:egy_akin/features/home/presentation/widgets/patients/patients_collapsing_header.dart';
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  testWidgets('the Patients header folds away and comes back', (tester) async {
    final hidden = ValueNotifier(false);
    addTearDown(hidden.dispose);
    await tester.pumpWidget(
      MaterialApp(
        home: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            PatientsCollapsingHeader(
              hidden: hidden,
              child: const SizedBox(key: Key('header'), height: 100),
            ),
            const Expanded(child: SizedBox()),
          ],
        ),
      ),
    );

    final box = find.byType(PatientsCollapsingHeader);
    expect(tester.getSize(box), const Size(800, 100));

    hidden.value = true;
    await tester.pumpAndSettle();
    expect(tester.getSize(box).height, 0);

    hidden.value = false;
    await tester.pumpAndSettle();
    expect(tester.getSize(box).height, 100);
  });
}
