import 'package:egy_akin/app/shared/widgets/desktop/desktop.dart';
import 'package:egy_akin/exports.dart';
import 'package:egy_akin/features/chat/data/services/chat_realtime_service.dart';
import 'package:egy_akin/features/chat_room/domain/repositories/chat_room_repo.dart';
import 'package:egy_akin/features/chat_room/presentation/cubit/chat_room_cubit.dart';
import 'package:egy_akin/features/chat_room/presentation/pages/chat_room_screen.dart';
import 'package:flutter_test/flutter_test.dart';

import '../desktop_harness.dart';

class _Repo extends Fake implements ChatRoomRepository {}

class _Realtime extends Fake implements ChatRealtimeService {
  @override
  Stream<ChatRealtimeEvent> get events => const Stream.empty();
}

class _Network extends Fake implements NetworkInfo {
  @override
  Stream<bool> get onConnectivityChanged => const Stream.empty();
}

List<BlocProvider> _providers() {
  final cubit = ChatRoomCubit(_Repo(), _Realtime(), _Network());
  addTearDown(cubit.close);
  return [BlocProvider<ChatRoomCubit>.value(value: cubit)];
}

void main() {
  testWidgets('a chat opened on its own is framed as a desktop page', (
    tester,
  ) async {
    await pumpDesktop(
      tester,
      const ChatRoomScreen(
        currentDoctorModel: DoctorModel(id: 7),
        homeDataModel: HomeModelResponse(verified: true),
        peerDisplayName: 'Dr. Sara Elhosary',
      ),
      providers: _providers(),
    );
    expect(
      find.byKey(const ValueKey('chat-room-desktop-card')),
      findsOneWidget,
    );
    expect(find.byType(AppPageHeader), findsOneWidget);
    // No chat was named: no sample messages, only a way back.
    expect(find.byKey(const ValueKey('chat-not-found')), findsOneWidget);
    expect(find.text(AppStrings.back), findsNWidgets(2));
    expect(tester.takeException(), isNull);
  }, variant: desktopWidths);

  testWidgets('in the Chats pane the chat is not framed again', (tester) async {
    await pumpDesktop(
      tester,
      ChatRoomScreen(
        currentDoctorModel: const DoctorModel(id: 7),
        homeDataModel: const HomeModelResponse(verified: true),
        peerDisplayName: 'Dr. Sara Elhosary',
        onClose: () {},
      ),
      providers: _providers(),
    );
    expect(find.byKey(const ValueKey('chat-room-desktop-card')), findsNothing);
    expect(find.byType(AppPageHeader), findsNothing);
  });

  testWidgets('dark RTL: a chat opened on its own builds', (tester) async {
    await pumpDesktop(
      tester,
      const ChatRoomScreen(
        currentDoctorModel: DoctorModel(id: 7),
        homeDataModel: HomeModelResponse(verified: true),
        peerDisplayName: 'Dr. Sara Elhosary',
      ),
      providers: _providers(),
      dark: true,
      rtl: true,
    );
    expect(tester.takeException(), isNull);
    expect(
      find.byKey(const ValueKey('chat-room-desktop-card')),
      findsOneWidget,
    );
  }, variant: desktopWidths);
}
