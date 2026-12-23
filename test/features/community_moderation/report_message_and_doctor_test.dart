import 'package:egy_akin/exports.dart';
import 'package:egy_akin/features/chat_room/presentation/widgets/chat_message_overlay.dart';
import 'package:egy_akin/features/community_moderation/data/community_report_api.dart';
import 'package:egy_akin/features/community_moderation/presentation/community_moderation.dart';
import 'package:egy_akin/features/chat_room/presentation/models/chat_message_item.dart';
import 'package:flutter_test/flutter_test.dart';

import 'moderation_harness.dart';

ChatMessageItem _message({
  String id = '91',
  bool mine = false,
  bool deleted = false,
  bool system = false,
}) => ChatMessageItem(
  id: id,
  text: 'Hello',
  timeLabel: '9:00',
  isOutgoing: mine,
  isDeleted: deleted,
  isSystem: system,
  senderId: 57,
  senderName: 'Sara Adel',
);

void main() {
  late FakeReportApi reports;

  setUp(() => (reports, _) = registerModerationFakes());
  tearDown(() => sl.reset());

  test('the server words', () {
    expect(
      [for (final type in ReportItemType.values) type.wire],
      ['post', 'comment', 'chat_message', 'doctor'],
    );
  });

  test('only a real message of someone else can be reported', () {
    final target = ModerationTarget.ofMessage(_message())!;
    expect((target.type, target.id), (ReportItemType.chatMessage, 91));
    expect(target.authorId, 57);
    expect(ModerationTarget.ofMessage(_message(mine: true)), isNull);
    expect(ModerationTarget.ofMessage(_message(deleted: true)), isNull);
    expect(ModerationTarget.ofMessage(_message(system: true)), isNull);
    expect(ModerationTarget.ofMessage(_message(id: 'temp-1')), isNull);
    expect(ModerationTarget.ofDoctor(null, ''), isNull);
  });

  for (final mine in [false, true]) {
    testWidgets('message menu, ${mine ? 'my own' : 'from a doctor'}', (
      tester,
    ) async {
      final actions = <ChatMessageAction>[];
      await pumpPhone(
        tester,
        Scaffold(
          body: Stack(
            children: [
              ChatMessageOverlay(
                message: _message(mine: mine),
                anchorRect: const Rect.fromLTWH(20, 100, 300, 60),
                peerInitials: 'SA',
                onDismiss: () {},
                onEmojiSelected: (_) {},
                onAction: actions.add,
              ),
            ],
          ),
        ),
      );
      await tester.pumpAndSettle();
      final row = find.text(AppStrings.reportMessage);
      expect(row, mine ? findsNothing : findsOneWidget);
      if (mine) return;
      await tester.tap(row);
      await tester.pumpAndSettle();
      expect(actions, [ChatMessageAction.report]);
    });
  }

  for (final (target, title, hint) in [
    (
      ModerationTarget.ofMessage(_message())!,
      AppStrings.reportMessage,
      AppStrings.reportMessageHint,
    ),
    (
      ModerationTarget.ofDoctor(57, 'Sara Adel')!,
      AppStrings.reportDoctor,
      AppStrings.reportSheetHint,
    ),
  ]) {
    testWidgets('$title: title, hint and what is sent', (tester) async {
      await pumpPhone(
        tester,
        Scaffold(
          body: Builder(
            builder: (context) => TextButton(
              onPressed: () =>
                  onModerationSelected(context, kReportMenuValue, target),
              child: const Text('open'),
            ),
          ),
        ),
      );
      await tester.tap(find.text('open'));
      await tester.pumpAndSettle();
      expect(find.text(title), findsOneWidget);
      expect(find.text(hint), findsOneWidget);
      await tester.tap(find.text('Spam or advertising'));
      await tester.pump();
      final send = find.byKey(const ValueKey('report-send'));
      await tester.ensureVisible(send);
      await tester.tap(send);
      await tester.pumpAndSettle();
      expect(reports.sent, [(target.type, target.id, 'spam', '')]);
      expect(find.byKey(const ValueKey('report-block')), findsOneWidget);
    });
  }
}
