import 'package:egy_akin/app/routes/web_address.dart';
import 'package:egy_akin/app/routes/web_page_title.dart';
import 'package:egy_akin/exports.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  test('each address has the name of its page', () {
    expect(WebPageTitle.nameOf('/patients'), 'Patients');
    expect(WebPageTitle.nameOf('/patient/12'), 'Patient file');
    expect(WebPageTitle.nameOf('/patient/12?tab=data'), 'Patient file');
    expect(WebPageTitle.nameOf('/patient/12/comments'), 'Comments');
    expect(WebPageTitle.nameOf('/group/8'), 'Group');
    expect(WebPageTitle.nameOf('/study/3'), 'My research');
    expect(WebPageTitle.nameOf('/'), isNull);
    expect(WebPageTitle.nameOf(null), isNull);
  });

  testWidgets('the browser tab says which page is open', (tester) async {
    addTearDown(() => WebAddress.shown.value = null);
    await tester.pumpWidget(
      BlocProvider(
        create: (_) => LocalizationBloc(),
        child: const MaterialApp(
          home: WebPageTitle(enabled: true, child: SizedBox()),
        ),
      ),
    );
    String title() => tester
        .widget<Title>(
          find.descendant(
            of: find.byType(WebPageTitle),
            matching: find.byType(Title),
          ),
        )
        .title;
    expect(title(), WebPageTitle.app);
    WebAddress.shown.value = '/patients';
    await tester.pump();
    expect(title(), 'Patients · EGYAKIN');
  });
}
