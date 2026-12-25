import 'package:egy_akin/app/shared/functions/chat_text_direction.dart';
import 'package:egy_akin/exports.dart';
import 'package:egy_akin/features/chat_room/presentation/widgets/chat_room_header.dart';
import 'package:egy_akin/features/inbox/data/models/inbox_thread.dart';
import 'package:egy_akin/features/inbox/presentation/widgets/desktop/desktop_inbox_list.dart';
import 'package:flutter/gestures.dart';
import 'package:flutter_test/flutter_test.dart';

Future<void> _pump(WidgetTester tester, Widget child, {double width = 1300}) {
  tester.view.physicalSize = Size(width, 900);
  tester.view.devicePixelRatio = 1;
  addTearDown(tester.view.reset);
  return tester.pumpWidget(
    BlocProvider<LocalizationBloc>(
      create: (_) => LocalizationBloc(),
      child: MaterialApp(home: Scaffold(body: child)),
    ),
  );
}

const _sara = InboxThread(
  id: 'chat-1',
  title: 'Dr. Sara Elhosary',
  subtitle: '',
  preview: 'Repeat potassium at 6 pm',
  timeLabel: '2m',
  initials: 'SE',
  kind: InboxThreadKind.doctor,
  filter: InboxFilter.doctors,
  unreadCount: 2,
  isOnline: true,
  isPinned: true,
);

const _group = InboxThread(
  id: 'chat-2',
  title: 'Mansoura Nephrology',
  subtitle: '',
  preview: 'Anyone has the new KDIGO slides?',
  timeLabel: '14m',
  initials: 'MN',
  kind: InboxThreadKind.group,
  filter: InboxFilter.groups,
  chatType: 'group',
  isMuted: true,
);

void main() {
  testWidgets('rows, filters, compose, search and archived call back', (
    tester,
  ) async {
    final calls = <String>[];
    await _pump(
      tester,
      SizedBox(
        width: 360,
        child: DesktopInboxList(
          threads: const [_sara, _group],
          selectedThreadId: 'chat-2',
          filters: [
            DesktopInboxFilter(
              label: 'All',
              selected: true,
              onTap: () => calls.add('all'),
            ),
            DesktopInboxFilter(
              label: 'Unread',
              selected: false,
              onTap: () => calls.add('unread'),
            ),
          ],
          onSearch: () => calls.add('search'),
          onCompose: (_) => calls.add('compose'),
          onThreadTap: (t) => calls.add('open ${t.id}'),
          onThreadMenu: (t, _) => calls.add('menu ${t.id}'),
          archivedCount: 3,
          onOpenArchived: () => calls.add('archived'),
        ),
      ),
    );

    expect(find.text('Dr. Sara Elhosary'), findsOneWidget);
    expect(find.text(ChatTextDirection.isolate('Repeat potassium at 6 pm')), findsOneWidget);
    expect(find.text('2'), findsOneWidget); // unread badge
    expect(find.byIcon(Icons.push_pin_rounded), findsOneWidget);
    expect(find.byIcon(Icons.volume_off_rounded), findsOneWidget);
    expect(find.text('Archived · 3'), findsOneWidget);

    await tester.tap(find.text('Unread'));
    await tester.tap(find.text('Search chats & messages'));
    await tester.tap(find.byIcon(Icons.add_rounded));
    await tester.tap(find.text('Dr. Sara Elhosary'));
    await tester.tap(
      find.text('Mansoura Nephrology'),
      buttons: kSecondaryButton,
    );
    // The selected row shows its ⋯ button without hover.
    await tester.tap(find.byIcon(Icons.more_horiz_rounded));
    await tester.tap(find.text('Archived · 3'));
    expect(calls, [
      'unread',
      'search',
      'compose',
      'open chat-1',
      'menu chat-2',
      'menu chat-2',
      'archived',
    ]);
    expect(tester.takeException(), isNull);
  });

  testWidgets('empty, loading and error states', (tester) async {
    Widget list({
      List<InboxThread> threads = const [],
      bool loading = false,
      String? error,
      VoidCallback? retry,
    }) => SizedBox(
      width: 360,
      child: DesktopInboxList(
        threads: threads,
        filters: const [],
        onSearch: () {},
        onCompose: (_) {},
        onThreadTap: (_) {},
        onThreadMenu: (_, __) {},
        isLoading: loading,
        errorMessage: error,
        onRetry: retry,
      ),
    );
    await _pump(tester, list());
    expect(find.text(AppStrings.noMessages), findsOneWidget);
    expect(find.textContaining('Archived'), findsNothing);

    await _pump(tester, list(loading: true));
    expect(find.text(AppStrings.noMessages), findsNothing);

    var retried = false;
    await _pump(
      tester,
      list(error: 'Network error', retry: () => retried = true),
    );
    await tester.tap(find.text('Try Again'));
    expect(retried, isTrue);
  });

  testWidgets('desktop chat header shows status and shortcut buttons', (
    tester,
  ) async {
    final calls = <String>[];
    await _pump(
      tester,
      ChatRoomHeader(
        displayName: 'Dr. Sara Elhosary',
        initials: 'SE',
        isOnline: true,
        onSearch: () => calls.add('search'),
        onMedia: () => calls.add('media'),
        onInfo: () => calls.add('info'),
        onClose: () => calls.add('close'),
      ),
    );
    expect(find.text('Dr. Sara Elhosary'), findsOneWidget);
    expect(find.text('Online now'), findsOneWidget);
    await tester.tap(find.byIcon(Icons.search_rounded));
    await tester.tap(find.byIcon(Icons.photo_library_outlined));
    await tester.tap(find.byIcon(Icons.info_outline_rounded));
    await tester.tap(find.byIcon(Icons.close_rounded));
    await tester.tap(find.text('Dr. Sara Elhosary'));
    expect(calls, ['search', 'media', 'info', 'close', 'info']);
  });
}
