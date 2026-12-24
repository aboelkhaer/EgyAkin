import 'package:dartz/dartz.dart';
import 'package:egy_akin/app/shared/widgets/desktop/desktop.dart';
import 'package:egy_akin/exports.dart';
import 'package:flutter_test/flutter_test.dart';

import '../desktop_harness.dart';

class _ChangePassword implements ChangePasswordUsecase {
  final sent = <(String, String)>[];

  @override
  Future<Either<Failure, ChangePasswordModelResponse>> execute(
    ChangePasswordUsecaseInput input,
  ) async {
    sent.add((input.oldPassword, input.newPassword));
    return const Right(ChangePasswordModelResponse(message: 'Changed'));
  }

  @override
  dynamic noSuchMethod(Invocation invocation) => super.noSuchMethod(invocation);
}

Future<_ChangePassword> _pump(
  WidgetTester tester, {
  bool darkRtl = false,
}) async {
  final usecase = _ChangePassword();
  final cubit = ChangePasswordCubit(usecase);
  addTearDown(cubit.close);
  await pumpDesktop(
    tester,
    const ChangePasswordScreen(),
    providers: [BlocProvider<ChangePasswordCubit>.value(value: cubit)],
    dark: darkRtl,
    rtl: darkRtl,
  );
  return usecase;
}

void main() {
  testWidgets('desktop page: title, breadcrumb and the form in one card', (
    tester,
  ) async {
    await _pump(tester);
    expect(find.byType(AppBar), findsNothing);
    expect(find.byType(AppPageHeader), findsOneWidget);
    expect(find.text(AppStrings.settingsAndMore), findsOneWidget);
    expect(
      find.byKey(const ValueKey('change-password-card')),
      findsOneWidget,
    );
    expect(find.byKey(const ValueKey('old-password')), findsOneWidget);
    expect(find.byKey(const ValueKey('new-password')), findsOneWidget);
    expect(tester.takeException(), isNull);
  }, variant: desktopWidths);

  testWidgets('Save sends the old and new password', (tester) async {
    final usecase = await _pump(tester);
    await tester.enterText(
      find.descendant(
        of: find.byKey(const ValueKey('old-password')),
        matching: find.byType(EditableText),
      ),
      'Old@pass12',
    );
    await tester.enterText(
      find.descendant(
        of: find.byKey(const ValueKey('new-password')),
        matching: find.byType(EditableText),
      ),
      'New@pass34',
    );
    await tester.pump();
    await tester.tap(find.byKey(const ValueKey('change-password-save')));
    await tester.pumpAndSettle();
    expect(usecase.sent, [('Old@pass12', 'New@pass34')]);
  }, variant: desktopWidths);

  testWidgets('dark RTL builds', (tester) async {
    await _pump(tester, darkRtl: true);
    expect(tester.takeException(), isNull);
  }, variant: desktopWidths);
}
