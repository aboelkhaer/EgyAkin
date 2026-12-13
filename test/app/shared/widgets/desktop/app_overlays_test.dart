import 'package:egy_akin/app/shared/widgets/desktop/desktop.dart';
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';

Future<BuildContext> _host(WidgetTester tester) async {
  tester.view.physicalSize = const Size(1300, 900);
  tester.view.devicePixelRatio = 1;
  addTearDown(tester.view.reset);
  late BuildContext captured;
  await tester.pumpWidget(
    MaterialApp(
      home: Scaffold(
        body: Builder(
          builder: (context) {
            captured = context;
            return const SizedBox.expand();
          },
        ),
      ),
    ),
  );
  return captured;
}

void main() {
  testWidgets('confirm dialog resolves true only on confirm', (tester) async {
    final context = await _host(tester);
    bool? result;
    showAppConfirmDialog(
      context: context,
      title: 'Delete chat?',
      message: 'This cannot be undone.',
      confirmLabel: 'Delete',
      cancelLabel: 'Cancel',
      destructive: true,
    ).then((v) => result = v);
    await tester.pumpAndSettle();
    expect(find.text('Delete chat?'), findsOneWidget);
    await tester.tap(find.text('Cancel'));
    await tester.pumpAndSettle();
    expect(result, isFalse);

    showAppConfirmDialog(
      context: context,
      title: 'Delete chat?',
      message: 'This cannot be undone.',
      confirmLabel: 'Delete',
      cancelLabel: 'Cancel',
    ).then((v) => result = v);
    await tester.pumpAndSettle();
    await tester.tap(find.text('Delete'));
    await tester.pumpAndSettle();
    expect(result, isTrue);
  });

  testWidgets('side panel sits on the end edge at full height', (
    tester,
  ) async {
    final context = await _host(tester);
    showAppSidePanel<void>(
      context: context,
      width: 400,
      builder: (_) => const Column(
        children: [
          AppOverlayHeader(title: 'Filter patients'),
          Expanded(child: Text('panel body')),
        ],
      ),
    );
    await tester.pumpAndSettle();
    final rect = tester.getRect(find.text('panel body'));
    expect(rect.left, greaterThanOrEqualTo(900));
    final panel = tester.getSize(
      find
          .ancestor(of: find.text('panel body'), matching: find.byType(Material))
          .first,
    );
    expect(panel.width, 400);
    expect(panel.height, 900);

    await tester.tap(find.byIcon(Icons.close_rounded));
    await tester.pumpAndSettle();
    expect(find.text('panel body'), findsNothing);
  });

  testWidgets('menu returns the picked value', (tester) async {
    final context = await _host(tester);
    String? picked;
    showAppMenu<String>(
      context: context,
      position: const Offset(200, 200),
      items: const [
        AppMenuItem(value: 'pin', label: 'Pin', icon: Icons.push_pin_outlined),
        AppMenuItem(value: 'read', label: 'Mark as read', checked: true),
        AppMenuItem(
          value: 'delete',
          label: 'Delete',
          destructive: true,
          dividerBefore: true,
        ),
      ],
    ).then((v) => picked = v);
    await tester.pumpAndSettle();
    expect(find.byIcon(Icons.check_rounded), findsOneWidget);
    await tester.tap(find.text('Delete'));
    await tester.pumpAndSettle();
    expect(picked, 'delete');
  });
}
