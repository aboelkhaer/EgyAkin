import 'package:dartz/dartz.dart' hide State;
import 'package:egy_akin/exports.dart';
import 'package:egy_akin/features/chat/data/models/chat_api_models.dart';
import 'package:egy_akin/features/chat_room/domain/repositories/chat_room_repo.dart';
import 'package:egy_akin/features/chat_room/presentation/pages/chat_search_screen.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:intl/date_symbol_data_local.dart';

import '../desktop_harness.dart';

class _Repo extends Fake implements ChatRoomRepository {
  final asked = <(String, int?)>[];
  final answers = <String, Completer<void>>{};

  @override
  Future<Either<Failure, ChatMessageSearchModelResponse>> searchMessages({
    required String query,
    int page = 1,
    int perPage = 30,
    int? conversationId,
  }) async {
    asked.add((query, conversationId));
    await (answers[query] ??= Completer<void>()).future;
    return Right(
      ChatMessageSearchModelResponse.fromJson({
        'value': true,
        'data': {
          'items': [
            {
              'message_id': query.length,
              'conversation_id': 5,
              'chat_type': 'group',
              'content': 'found $query',
              'created_at': '2026-01-01T10:00:00Z',
            },
          ],
          'meta': {'current_page': 1, 'last_page': 1, 'per_page': 40},
        },
      }),
    );
  }

  @override
  dynamic noSuchMethod(Invocation invocation) =>
      Future<Either<Failure, Never>>.value(Left(Failure(500, 'Not here')));
}

void main() {
  late _Repo repo;

  setUpAll(initializeDateFormatting);
  setUp(() => sl.registerSingleton<ChatRoomRepository>(repo = _Repo()));
  tearDown(() => sl.reset());

  Future<void> type(WidgetTester tester, String text) async {
    await tester.enterText(find.byType(TextField), text);
    await tester.pump(const Duration(milliseconds: 400));
  }

  Finder found(String text) =>
      find.textContaining('found $text', findRichText: true);

  testWidgets('asks for this chat only, and a slow answer for an older text '
      'does not replace the newer one', (tester) async {
    await pumpDesktop(
      tester,
      const ChatSearchScreen(
        currentDoctorModel: DoctorModel(id: 7),
        homeDataModel: HomeModelResponse(),
        chatType: 'group',
        contextId: 5,
        conversationId: 5,
      ),
    );
    await type(tester, 'pot');
    await type(tester, 'potas');
    expect(repo.asked, [('pot', 5), ('potas', 5)]);

    repo.answers['potas']!.complete();
    await tester.pump();
    expect(found('potas'), findsOneWidget);

    repo.answers['pot']!.complete();
    await tester.pump();
    expect(found('potas'), findsOneWidget);
    expect(tester.takeException(), isNull);
  }, variant: desktopWidths);

  testWidgets('an answer that comes after the text was cleared shows nothing', (
    tester,
  ) async {
    await pumpDesktop(
      tester,
      const ChatSearchScreen(
        currentDoctorModel: DoctorModel(id: 7),
        homeDataModel: HomeModelResponse(),
        chatType: 'group',
        contextId: 5,
        conversationId: 5,
      ),
    );
    await type(tester, 'pot');
    await type(tester, '');
    repo.answers['pot']!.complete();
    await tester.pump();
    expect(found('pot'), findsNothing);
    expect(tester.takeException(), isNull);
  }, variant: desktopWidths);
}
