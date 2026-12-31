import 'package:egy_akin/app/shared/widgets/keyboard_dismisser.dart';
import 'package:egy_akin/app/theme/new_look/new_look.dart';
import 'package:egy_akin/exports.dart';
import 'package:egy_akin/features/community/data/community_api.dart';
import 'package:egy_akin/features/community/data/community_media_files.dart';
import 'package:egy_akin/features/show_single_feed/presentation/widgets/edit_comment_sheet.dart';
import 'package:flutter_test/flutter_test.dart';

class _Api implements CommunityApi {
  final calls = <String>[];

  @override
  Future<CommentModelInCommunity> editComment(
    int commentId,
    String text, {
    CommunityUpload upload = CommunityUpload.none,
  }) async {
    calls.add('$commentId $text');
    return CommentModelInCommunity(id: commentId, comment: text);
  }

  @override
  dynamic noSuchMethod(Invocation invocation) => super.noSuchMethod(invocation);
}

const _reply = CommentModelInCommunity(
  id: 7,
  parentId: 3,
  comment: 'Check the potassium',
  doctor: DoctorModel(id: 71, firstName: 'Mona', lastName: 'Fathy'),
);

final _field = find.byKey(const ValueKey('edit-comment-text'));
final _save = find.byKey(const ValueKey('save-comment'));

/// Opens the sheet on a small phone; the keyboard is up while the field has
/// the focus.
Future<_Api> _open(WidgetTester tester) async {
  final api = _Api();
  tester.view.devicePixelRatio = 1;
  tester.view.physicalSize = const Size(320, 568);
  addTearDown(tester.view.reset);
  await tester.pumpWidget(
    MultiBlocProvider(
      providers: [
        BlocProvider<ThemeBloc>(create: (_) => ThemeBloc()),
        BlocProvider<LocalizationBloc>(create: (_) => LocalizationBloc()),
      ],
      child: MaterialApp(
        theme: Themes.lightTheme,
        builder: (_, child) =>
            KeyboardDismisser(child: NewLookTheme(child: child!)),
        home: Builder(
          builder: (context) => Scaffold(
            body: TextButton(
              onPressed: () => showEditCommentSheet(context, _reply, api: api),
              child: const Text('open'),
            ),
          ),
        ),
      ),
    ),
  );
  await tester.tap(find.text('open'));
  await tester.pumpAndSettle();
  await _keyboard(tester);
  return api;
}

bool _typing(WidgetTester tester) =>
    tester.widget<TextField>(_field).focusNode!.hasFocus;

Future<void> _keyboard(WidgetTester tester) async {
  tester.view.viewInsets = _typing(tester)
      ? const FakeViewPadding(bottom: 260)
      : FakeViewPadding.zero;
  await tester.pumpAndSettle();
}

Future<void> _pressOutside(WidgetTester tester) async {
  await tester.tapAt(const Offset(160, 8));
  await tester.pumpAndSettle();
  if (_field.evaluate().isNotEmpty) await _keyboard(tester);
}

void main() {
  testWidgets('the first press outside closes only the keyboard', (
    tester,
  ) async {
    await _open(tester);
    expect(tester.takeException(), isNull);
    expect(find.text('Edit reply'), findsOneWidget);
    expect(_typing(tester), isTrue);
    // The whole text box has room above the keyboard.
    expect(
      tester
          .state<ScrollableState>(
            find.ancestor(of: _field, matching: find.byType(Scrollable)).first,
          )
          .position
          .maxScrollExtent,
      0,
    );

    await _pressOutside(tester);
    expect(_field, findsOneWidget);
    expect(_typing(tester), isFalse);

    await _pressOutside(tester);
    expect(_field, findsNothing);
  });

  testWidgets('an empty part of the sheet closes the keyboard too', (
    tester,
  ) async {
    await _open(tester);
    await tester.tap(find.text('Edit reply'));
    await tester.pumpAndSettle();
    await _keyboard(tester);
    expect(_typing(tester), isFalse);
    expect(_field, findsOneWidget);
  });

  testWidgets('changed words are asked about, then saved', (tester) async {
    final api = await _open(tester);
    await tester.enterText(_field, 'Check the potassium again');
    await tester.pumpAndSettle();

    await _pressOutside(tester);
    expect(find.text('Leave without saving?'), findsNothing);
    expect(_typing(tester), isFalse);
    await _pressOutside(tester);
    expect(find.text('Leave without saving?'), findsOneWidget);
    await tester.tap(find.text('Keep editing'));
    await tester.pumpAndSettle();

    await tester.tap(_save);
    await tester.pumpAndSettle();
    expect(api.calls, ['7 Check the potassium again']);
    expect(_field, findsNothing);
  });
}
