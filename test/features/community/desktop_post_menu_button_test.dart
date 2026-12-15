import 'package:egy_akin/exports.dart';
import 'package:egy_akin/features/community/presentation/widgets/desktop/desktop_post_menu_button.dart';
import 'package:flutter_test/flutter_test.dart';

import '../desktop_harness.dart';

void main() {
  testWidgets('the post ••• button opens Edit and Delete under it', (
    tester,
  ) async {
    final chosen = <String>[];
    await pumpDesktop(
      tester,
      Scaffold(
        body: Align(
          alignment: Alignment.topRight,
          child: DesktopPostMenuButton(onSelected: chosen.add),
        ),
      ),
    );
    await tester.tap(find.byIcon(Icons.more_horiz));
    await tester.pumpAndSettle();
    final button = tester.getRect(find.byIcon(Icons.more_horiz));
    expect(
      tester.getTopLeft(find.text(AppStrings.edit)).dy,
      greaterThan(button.bottom),
    );
    await tester.tap(find.text(AppStrings.delete));
    await tester.pumpAndSettle();
    expect(chosen, ['Delete']);
    expect(find.text(AppStrings.edit), findsNothing);
  }, variant: desktopWidths);
}
