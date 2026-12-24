import 'package:dartz/dartz.dart';
import 'package:egy_akin/exports.dart';
import 'package:egy_akin/features/contact_us/presentation/widgets/desktop/desktop_contact_us.dart';
import 'package:flutter_test/flutter_test.dart';

import '../desktop_harness.dart';

class _Send implements AddContactUsUsecase {
  final sent = <String>[];

  @override
  Future<Either<Failure, ContactUsModelResponseModelResponse>> execute(
    String message,
  ) async {
    sent.add(message);
    return const Right(ContactUsModelResponseModelResponse(message: 'Thanks'));
  }

  @override
  dynamic noSuchMethod(Invocation invocation) => super.noSuchMethod(invocation);
}

Future<(_Send, List<String>)> _pump(
  WidgetTester tester, {
  bool darkRtl = false,
}) async {
  final usecase = _Send();
  final opened = <String>[];
  final cubit = ContactUsCubit(usecase);
  addTearDown(cubit.close);
  await pumpDesktop(
    tester,
    DesktopContactUs(onOpenUrl: opened.add),
    providers: [BlocProvider<ContactUsCubit>.value(value: cubit)],
    dark: darkRtl,
    rtl: darkRtl,
  );
  return (usecase, opened);
}

void main() {
  testWidgets('support card sits beside the form when there is room', (
    tester,
  ) async {
    await _pump(tester);
    final form = find.byKey(const ValueKey('contact-feedback-card'));
    final support = find.byKey(const ValueKey('contact-support-card'));
    if (desktopWidths.currentValue! >= 1000) {
      expect(
        tester.getTopLeft(support).dx,
        greaterThan(tester.getTopRight(form).dx),
      );
    } else {
      expect(
        tester.getTopLeft(support).dy,
        greaterThan(tester.getBottomLeft(form).dy),
      );
    }
    expect(find.byType(AppBar), findsNothing);
    expect(find.text(AppStrings.settingsAndMore), findsOneWidget);
    expect(tester.takeException(), isNull);
  }, variant: desktopWidths);

  testWidgets('email and website open their links; Send sends', (tester) async {
    final (usecase, opened) = await _pump(tester);
    await tester.tap(find.byKey(const ValueKey('contact-email')));
    await tester.tap(find.byKey(const ValueKey('contact-website')));
    expect(opened, [
      'mailto:${AppStrings.contactUsSupportEmail}',
      AppStrings.contactUsWebsiteUrl,
    ]);

    await tester.enterText(
      find.descendant(
        of: find.byKey(const ValueKey('contact-feedback')),
        matching: find.byType(EditableText),
      ),
      'The GFR chart is great',
    );
    await tester.pump();
    expect(find.textContaining('Still needed'), findsNothing);
    await tester.tap(find.byKey(const ValueKey('contact-send')));
    await tester.pumpAndSettle();
    expect(usecase.sent, ['The GFR chart is great']);
  }, variant: desktopWidths);

  testWidgets('dark RTL builds', (tester) async {
    await _pump(tester, darkRtl: true);
    expect(tester.takeException(), isNull);
  }, variant: desktopWidths);
}
