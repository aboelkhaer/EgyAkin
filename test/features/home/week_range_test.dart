import 'package:egy_akin/exports.dart';
import 'package:egy_akin/features/home/presentation/widgets/week_range.dart';
import 'package:flutter_test/flutter_test.dart';

import '../desktop_harness.dart';

void main() {
  testWidgets('seven days, with both months only when they differ', (
    tester,
  ) async {
    late BuildContext context;
    await pumpDesktop(
      tester,
      Builder(
        builder: (c) {
          context = c;
          return const SizedBox();
        },
      ),
    );
    String? range(String? to) =>
        weekRange(context, WeekRecapModel.fromJson({'from': 'x', 'to': to}));
    expect(range('2026-12-24T12:00:00'), '18–24 Dec');
    expect(range('2027-01-03T12:00:00'), '28 Dec – 3 Jan');
    expect(range(null), isNull);
  }, variant: desktopWidths);
}
