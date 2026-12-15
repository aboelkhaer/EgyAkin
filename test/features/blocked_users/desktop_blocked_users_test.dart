import 'package:dartz/dartz.dart';
import 'package:egy_akin/app/shared/widgets/desktop/desktop.dart';
import 'package:egy_akin/exports.dart';
import 'package:egy_akin/features/chat/data/models/chat_api_models.dart';
import 'package:egy_akin/features/chat/data/services/chat_block_service.dart';
import 'package:egy_akin/features/chat/presentation/pages/blocked_users_screen.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:get_it/get_it.dart';

import '../desktop_harness.dart';

class _Api implements ApiServices {
  @override
  dynamic noSuchMethod(Invocation invocation) => super.noSuchMethod(invocation);
}

class _Network implements NetworkInfo {
  @override
  dynamic noSuchMethod(Invocation invocation) => super.noSuchMethod(invocation);
}

class _Blocks extends ChatBlockService {
  _Blocks(this._users) : super(_Api(), _Network());

  List<ChatUserModel> _users;
  final unblocked = <int>[];

  @override
  List<ChatUserModel> get blockedUsers => _users;

  @override
  Future<Either<Failure, List<ChatUserModel>>> refresh() async => Right(_users);

  @override
  Future<Either<Failure, void>> unblockUser(int userId) async {
    unblocked.add(userId);
    _users = _users.where((u) => u.id != userId).toList();
    revision.value++;
    return const Right(null);
  }
}

void main() {
  tearDown(() => GetIt.I.reset());

  testWidgets('blocked doctors are rows in one card, and unblock removes one', (
    tester,
  ) async {
    final blocks = _Blocks(const [
      ChatUserModel(
        id: 4,
        name: 'Sara',
        lname: 'Adel',
        specialty: 'Nephrology',
      ),
      ChatUserModel(id: 9, name: 'Omar', lname: 'Fathy'),
    ]);
    GetIt.I.registerSingleton<ChatBlockService>(blocks);

    await pumpDesktop(tester, const BlockedUsersScreen());
    await tester.pumpAndSettle();

    expect(find.byType(AppCard), findsOneWidget);
    expect(find.text('Nephrology'), findsOneWidget);
    expect(find.byType(AppBar), findsNothing);
    expect(find.text('Settings & more'), findsOneWidget);

    await tester.tap(find.byKey(const ValueKey('unblock-4')));
    await tester.pumpAndSettle();
    expect(blocks.unblocked, [4]);
    expect(find.text('Nephrology'), findsNothing);
    expect(find.byKey(const ValueKey('unblock-9')), findsOneWidget);
  }, variant: desktopWidths);

  testWidgets('no blocked doctors shows the empty state', (tester) async {
    GetIt.I.registerSingleton<ChatBlockService>(_Blocks(const []));
    await pumpDesktop(tester, const BlockedUsersScreen());
    await tester.pumpAndSettle();
    expect(find.byType(AppEmptyState), findsOneWidget);
  }, variant: desktopWidths);

  testWidgets('dark RTL: the blocked list builds', (tester) async {
    GetIt.I.registerSingleton<ChatBlockService>(
      _Blocks(const [ChatUserModel(id: 4, name: 'Sara', lname: 'Adel')]),
    );
    await pumpDesktop(
      tester,
      const BlockedUsersScreen(),
      dark: true,
      rtl: true,
    );
    await tester.pumpAndSettle();
    expect(tester.takeException(), isNull);
    expect(find.byKey(const ValueKey('unblock-4')), findsOneWidget);
  }, variant: desktopWidths);
}
