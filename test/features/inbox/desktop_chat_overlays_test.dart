import 'dart:async';

import 'package:egy_akin/app/responsive/responsive_design_size.dart';

import 'package:egy_akin/app/routes/desktop_route_overlay.dart';
import 'package:egy_akin/exports.dart';
import 'package:egy_akin/features/chat/data/services/chat_block_service.dart';
import 'package:egy_akin/features/chat/data/services/chat_realtime_service.dart';
import 'package:egy_akin/features/chat_room/domain/repositories/chat_room_repo.dart';
import 'package:egy_akin/features/chat_room/presentation/models/chat_message_item.dart';
import 'package:egy_akin/features/inbox/domain/usecases/get_inbox_usecase.dart';
import 'package:egy_akin/features/inbox/data/models/inbox_thread.dart';
import 'package:egy_akin/features/inbox/presentation/cubit/inbox_cubit.dart';
import 'package:egy_akin/features/inbox/presentation/desktop_chat_pane.dart';
import 'package:egy_akin/features/inbox/presentation/cubit/inbox_member_search_cubit.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:get_it/get_it.dart';

/// Answers every call with a request that never finishes, so each page
/// stays in its loading state.
mixin _Pending {
  dynamic pending(Invocation invocation) => Completer<Never>().future;
}

class _Repo extends Fake with _Pending implements ChatRoomRepository {
  @override
  dynamic noSuchMethod(Invocation invocation) => pending(invocation);
}

class _Realtime extends Fake with _Pending implements ChatRealtimeService {
  @override
  Stream<ChatRealtimeEvent> get events => const Stream.empty();

  @override
  Set<int> get appOnlineUserIds => const {};

  @override
  int? get subscribedConversationId => null;

  @override
  bool get hasEnteredAppPresence => false;

  @override
  dynamic noSuchMethod(Invocation invocation) => pending(invocation);
}

class _Inbox extends Fake with _Pending implements GetInboxUsecase {
  @override
  dynamic noSuchMethod(Invocation invocation) => pending(invocation);
}

class _Api extends Fake with _Pending implements ApiServices {
  @override
  dynamic noSuchMethod(Invocation invocation) => pending(invocation);
}

class _Network extends Fake with _Pending implements NetworkInfo {
  @override
  Stream<bool> get onConnectivityChanged => const Stream.empty();

  @override
  dynamic noSuchMethod(Invocation invocation) => pending(invocation);
}

const _doctor = DoctorModel(id: 7, firstName: 'Mohamed', lastName: 'Ali');
const _home = HomeModelResponse(verified: true);
const _base = {'currentDoctorModel': _doctor, 'homeDataModel': _home};

final _message = ChatMessageItem(
  id: '1',
  text: 'Labs attached',
  timeLabel: '10:42',
  isOutgoing: true,
);

/// Each page a chat or the Chats list opens over itself on desktop, with
/// the overlay and width it opens at.
final _pages = <(String, Map<String, dynamic>, DesktopRouteOverlay, double)>[
  (
    AppRoutes.chatInfo,
    {
      ..._base,
      'displayName': 'Kidney transplant team',
      'isGroup': true,
      'chatType': 'group',
      'contextId': 5,
      'conversationId': 5,
      'messages': <ChatMessageItem>[_message],
    },
    DesktopRouteOverlay.sidePanel,
    400,
  ),
  (
    AppRoutes.chatSearch,
    {
      ..._base,
      'peerDisplayName': 'Dr. Sara',
      'messages': [_message],
    },
    DesktopRouteOverlay.sidePanel,
    400,
  ),
  (
    AppRoutes.chatMediaGallery,
    {
      ..._base,
      'displayName': 'Dr. Sara',
      'messages': [_message],
    },
    DesktopRouteOverlay.dialog,
    720,
  ),
  (
    AppRoutes.chatForward,
    {
      ..._base,
      'messages': [_message],
    },
    DesktopRouteOverlay.dialog,
    460,
  ),
  (
    AppRoutes.chatAddMembers,
    {..._base, 'conversationId': 5, 'chatType': 'group'},
    DesktopRouteOverlay.dialog,
    460,
  ),
  (AppRoutes.inboxGlobalSearch, _base, DesktopRouteOverlay.dialog, 640),
  (AppRoutes.inboxMemberSearch, _base, DesktopRouteOverlay.dialog, 460),
  (AppRoutes.inboxGroupCreate, _base, DesktopRouteOverlay.dialog, 520),
  (AppRoutes.inboxArchived, _base, DesktopRouteOverlay.dialog, 520),
];

Future<BuildContext> _pumpApp(
  WidgetTester tester, {
  required Size size,
  required bool darkRtl,
}) async {
  tester.view.physicalSize = size;
  tester.view.devicePixelRatio = 1;
  addTearDown(tester.view.reset);
  late BuildContext pageContext;
  await tester.pumpWidget(
    DesktopShellScope(
      active: true,
      child: MultiBlocProvider(
        providers: [
          BlocProvider<ThemeBloc>(create: (_) => ThemeBloc()),
          BlocProvider<LocalizationBloc>(create: (_) => LocalizationBloc()),
        ],
        child: ScreenUtilInit(
          designSize: responsiveDesignSize(size),
          builder: (_, __) => MaterialApp(
            navigatorKey: navigatorKey,
            onGenerateRoute: RouteGenerator.getRoute,
            theme: ThemeData(
              brightness: darkRtl ? Brightness.dark : Brightness.light,
            ),
            builder: (context, child) => Directionality(
              textDirection: darkRtl ? TextDirection.rtl : TextDirection.ltr,
              child: child!,
            ),
            home: Builder(
              builder: (context) {
                pageContext = context;
                return const Scaffold(body: SizedBox());
              },
            ),
          ),
        ),
      ),
    ),
  );
  return pageContext;
}

void main() {
  setUp(() {
    final repo = _Repo();
    final realtime = _Realtime();
    GetIt.I
      ..registerSingleton<ChatRoomRepository>(repo)
      ..registerSingleton<ChatRealtimeService>(realtime)
      ..registerSingleton<InboxCubit>(InboxCubit(_Inbox(), realtime, repo))
      ..registerFactory<InboxMemberSearchCubit>(
        () => InboxMemberSearchCubit(repo),
      )
      ..registerSingleton<ChatBlockService>(
        ChatBlockService(_Api(), _Network()),
      );
  });
  tearDown(() => GetIt.I.reset());

  for (final (route, args, overlay, width) in _pages) {
    for (final darkRtl in [false, true]) {
      for (final size in const [Size(1440, 900), Size(1000, 640)]) {
        testWidgets('$route opens as a ${overlay.name} $width wide '
            '(${size.width.toInt()}px${darkRtl ? ', dark RTL' : ''})', (
          tester,
        ) async {
          final context = await _pumpApp(tester, size: size, darkRtl: darkRtl);
          unawaited(
            pushNamedOrOverlay<Object?>(
              context,
              route,
              arguments: args,
              overlay: overlay,
              width: width,
            ),
          );
          for (var i = 0; i < 5; i++) {
            await tester.pump(const Duration(milliseconds: 100));
          }
          expect(tester.takeException(), isNull);

          final popup = find.byWidgetPredicate(
            (w) => w is Material && (w.elevation == 12 || w.elevation == 16),
          );
          expect(popup, findsWidgets);
          expect(tester.getSize(popup.first).width, width);

          navigatorKey.currentState!.pop();
          for (var i = 0; i < 5; i++) {
            await tester.pump(const Duration(milliseconds: 100));
          }
          expect(tester.takeException(), isNull);
        });
      }
    }
  }

  group('chat chosen in a dialog over Chats', () {
    const group = InboxThread(
      id: 'chat-2',
      title: 'Mansoura Nephrology',
      subtitle: '',
      preview: '',
      timeLabel: '',
      initials: 'MN',
      kind: InboxThreadKind.group,
      filter: InboxFilter.groups,
      chatType: 'social_group',
      contextId: 31,
      conversationId: 31,
    );

    test('finds its row by conversation, whatever the chat type says', () {
      expect(
        DesktopChatPane.isThreadOf(group, const {
          'conversationId': 31,
          'chatType': 'case_group',
          'contextId': 31,
        }),
        isTrue,
      );
      expect(
        DesktopChatPane.isThreadOf(group, const {'conversationId': 32}),
        isFalse,
      );
    });

    test('a second search hit in the open chat builds it again', () {
      final fromList = DesktopChatPane.paneKey('chat-2', null);
      final firstHit = DesktopChatPane.paneKey('chat-2', const {
        'focusMessageId': '900',
      });
      final secondHit = DesktopChatPane.paneKey('chat-2', const {
        'focusMessageId': '901',
      });
      expect({fromList, firstHit, secondHit}, hasLength(3));
    });
  });
}
