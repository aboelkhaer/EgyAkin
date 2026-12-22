import 'package:egy_akin/exports.dart';
import 'package:egy_akin/features/chat/data/models/chat_api_models.dart';
import 'package:egy_akin/features/chat/data/services/chat_block_service.dart';
import 'package:egy_akin/features/community_moderation/data/community_report_api.dart';
import 'package:egy_akin/features/v4_patient_api/patient_api_exception.dart';
import 'package:flutter_test/flutter_test.dart';

/// The report endpoints, answering as the contract says.
class FakeReportApi implements CommunityReportApi {
  static const thanks = 'Thank you. Our team will review your report.';

  static const list = [
    ReportReason(key: 'patient_privacy', label: 'Private patient data'),
    ReportReason(key: 'spam', label: 'Spam or advertising'),
    ReportReason(key: 'other', label: 'Something else', noteRequired: true),
  ];

  PatientApiException? reasonsError;
  PatientApiException? reportError;
  final sent = <(ReportItemType, int, String, String?)>[];

  @override
  Future<List<ReportReason>> reasons() async {
    final error = reasonsError;
    if (error != null) throw error;
    return list;
  }

  @override
  Future<String?> report({
    required ReportItemType type,
    required int id,
    required String reason,
    String? note,
  }) async {
    final error = reportError;
    if (error != null) throw error;
    sent.add((type, id, reason, note));
    return thanks;
  }
}

/// The chat block routes.
class FakeBlockApi implements ApiServices {
  bool fails = false;
  final blocked = <int>[];

  @override
  Future<ChatEnvelopeModel> blockChatUser(int userId) async {
    if (fails) throw Exception('500');
    blocked.add(userId);
    return const ChatEnvelopeModel();
  }

  @override
  Future<ChatUsersSearchModelResponse> getChatBlockedUsers() async =>
      ChatUsersSearchModelResponse(
        data: [for (final id in blocked) ChatUserModel(id: id)],
      );

  @override
  dynamic noSuchMethod(Invocation invocation) => super.noSuchMethod(invocation);
}

class _Online implements NetworkInfo {
  @override
  Future<bool> get isConnected async => true;

  @override
  dynamic noSuchMethod(Invocation invocation) => super.noSuchMethod(invocation);
}

/// Registers both fakes; call from setUp and reset [sl] in tearDown.
(FakeReportApi, FakeBlockApi) registerModerationFakes() {
  final reports = FakeReportApi();
  final blocks = FakeBlockApi();
  sl
    ..registerSingleton<CommunityReportApi>(reports)
    ..registerSingleton<ChatBlockService>(ChatBlockService(blocks, _Online()));
  return (reports, blocks);
}

/// Pumps [page] on a phone.
Future<void> pumpPhone(
  WidgetTester tester,
  Widget page, {
  List<BlocProvider> providers = const [],
}) async {
  const size = Size(400, 860);
  tester.view.physicalSize = size;
  tester.view.devicePixelRatio = 1;
  addTearDown(tester.view.reset);
  await tester.pumpWidget(
    MultiBlocProvider(
      providers: [
        BlocProvider<ThemeBloc>(create: (_) => ThemeBloc()),
        BlocProvider<LocalizationBloc>(create: (_) => LocalizationBloc()),
        ...providers,
      ],
      child: ScreenUtilInit(
        designSize: responsiveDesignSize(size),
        builder: (_, __) => MaterialApp(navigatorKey: navigatorKey, home: page),
      ),
    ),
  );
  await tester.pump(const Duration(seconds: 1));
}

/// Confirms the block dialog that is on screen.
Future<void> confirmBlock(WidgetTester tester) async {
  await tester.tap(find.widgetWithText(ElevatedButton, AppStrings.block));
  await tester.pumpAndSettle();
}
