import 'dart:convert';
import 'dart:io';

import 'package:egy_akin/exports.dart';
import 'package:egy_akin/features/consultation_from_ai/presentation/widgets/ai_answer_actions.dart';
import 'package:egy_akin/features/consultation_from_ai/presentation/widgets/ask_ai_box.dart';
import 'package:egy_akin/features/v4_ai/data/ai_api.dart';
import 'package:flutter_test/flutter_test.dart';

import '../desktop_harness.dart';

Map<String, dynamic> _f(String name) =>
    jsonDecode(File('test/fixtures/api/v4/$name').readAsStringSync())
        as Map<String, dynamic>;

Finder _key(String value) => find.byKey(ValueKey(value));

void main() {
  final credits = AiCredits.fromResponse(_f('ai-credits.json'));
  final answer = '${_f('contract/ai-consultation.json')['response']}';

  Future<void> pump(WidgetTester tester, Widget child) async {
    await pumpDesktop(
      tester,
      Scaffold(body: SingleChildScrollView(child: child)),
    );
    await tester.pumpAndSettle();
  }

  testWidgets('one balance, an optional question, and one send', (
    tester,
  ) async {
    final asked = <String?>[];
    final hold = Completer<bool>();
    await pump(
      tester,
      AskAiBox(
        credits: credits,
        onAsk: (q) {
          asked.add(q);
          return hold.future;
        },
      ),
    );
    expect(_key('ai-balance-card'), findsOneWidget);
    await tester.enterText(_key('ask-ai-question'), ' Is a biopsy worth it? ');
    await tester.tap(_key('ask-ai-button'));
    await tester.pump();
    expect(asked, ['Is a biopsy worth it?']);
    // It stays until there is an answer.
    expect(find.textContaining('Is a biopsy'), findsOneWidget);
    hold.complete(true);
    await tester.pumpAndSettle();
    expect(find.textContaining('Is a biopsy'), findsNothing);
    await tester.tap(_key('ask-ai-button'));
    expect(asked.last, isNull);
  }, variant: desktopWidths);

  testWidgets('a refusal shows once, with the way to the credits window', (
    tester,
  ) async {
    await pump(
      tester,
      AskAiBox(
        credits: credits,
        refusal: AiRefusal.fromBody(_f('ai-refusal-daily-cap.json')),
        onAsk: (_) async => false,
      ),
    );
    expect(_key('ai-refusal-card'), findsOneWidget);
    expect(_key('ai-balance-card'), findsNothing);
    await tester.tap(_key('ai-refusal-credits'));
    await tester.pumpAndSettle();
    expect(_key('ai-credits-sheet'), findsOneWidget);
  }, variant: desktopWidths);

  testWidgets('an answer is copied, or a part of it goes in the discussion', (
    tester,
  ) async {
    String? copied;
    tester.binding.defaultBinaryMessenger.setMockMethodCallHandler(
      SystemChannels.platform,
      (call) async {
        if (call.method == 'Clipboard.setData') {
          copied = (call.arguments as Map)['text'] as String;
        }
        return null;
      },
    );
    addTearDown(
      () => tester.binding.defaultBinaryMessenger.setMockMethodCallHandler(
        SystemChannels.platform,
        null,
      ),
    );
    final added = <(String, String)>[];
    var works = false;
    await pump(
      tester,
      AiAnswerActions(
        answer: answer,
        patientId: '45',
        addComment: (id, text) async {
          added.add((id, text));
          return works;
        },
      ),
    );
    await tester.tap(_key('ai-answer-copy'));
    await tester.pumpAndSettle();
    expect(copied, answer);

    await tester.tap(_key('ai-answer-add'));
    await tester.pumpAndSettle();
    // The answer to the question comes first, and the doctor can change it.
    expect(
      find.text('Ask AI: Consider waiting for the urine ACR first.'),
      findsOneWidget,
    );
    await tester.enterText(_key('ai-add-text'), 'Wait for the ACR.');
    await tester.pump();
    await tester.tap(_key('ai-add-save'));
    await tester.pumpAndSettle();
    expect(find.text("Couldn't save. Try again."), findsOneWidget);
    works = true;
    await tester.tap(_key('ai-add-save'));
    await tester.pumpAndSettle();
    expect(added, [('45', 'Wait for the ACR.'), ('45', 'Wait for the ACR.')]);
    expect(_key('ai-add-sheet'), findsNothing);
  }, variant: desktopWidths);
}
