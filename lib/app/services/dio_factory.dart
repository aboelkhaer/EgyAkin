import 'package:egy_akin/app/services/blocked_account_note.dart';
import 'package:egy_akin/app/services/app_analytics.dart';
import 'package:dio/dio.dart';
import 'package:egy_akin/app/shared/functions/permissions_helper.dart';
import 'package:egy_akin/features/chat/data/services/chat_session_cleanup.dart';
import '../../exports.dart';
import '../network/age_question.dart';
import '../network/identity_question.dart';
import '../network/missing_consultation.dart';
import '../network/no_photo.dart';
import '../network/page_reads.dart';

const String applicationJson = 'application/json';
const String contentType = 'content-type';
const String accept = 'accept';
// const String xtent = "X-Tenant";
const String xtentValue = 'sst';
const String authorization = 'authorization';
const String defaultLanguage = 'Accept-Language';

class DioFactory {
  DioFactory({required this.appPreferences});
  AppPreferences appPreferences;

  /// A server that cannot be reached is given up on after this long, instead
  /// of the system's own limit of a minute or more.
  static const _connectTimeout = Duration(seconds: 20);

  /// How long to wait for the server's answer. A save gets longer than a read:
  /// giving up on it early invites a second one.
  static const _readTimeout = Duration(seconds: 30);
  static const _saveTimeout = Duration(seconds: 60);

  /// Uploads, and the calls below.
  static const _slowTimeout = Duration(seconds: AppStrings.apiTimeOut);

  /// Calls the server really takes long to answer: reading a voice note or a
  /// photo and the AI opinion, making a PDF or an Excel file, and looking a
  /// doctor's papers up in PubMed.
  static final _slowCalls = RegExp(
    '/(AIconsultation|ai-form|ai-draft|generatePDF|exportFilteredPatients|'
    r'report|report\.pdf|research/me/export|certificates|me/papers)(/|$)',
  );

  static Duration _answerTimeout(RequestOptions options) {
    final data = options.data;
    if (data is FormData && data.files.isNotEmpty) return _slowTimeout;
    if (_slowCalls.hasMatch(options.uri.path)) return _slowTimeout;
    // The browser counts until the whole answer is in, so a big list on a
    // slow line needs the longer one.
    if (options.method.toUpperCase() == 'GET' && !kIsWeb) return _readTimeout;
    return _saveTimeout;
  }

  /// The generated client writes its own host in every address (and passes it
  /// as the base): [ApiEndPoint.baseUrl] decides instead.
  static void _useOneHost(RequestOptions options) {
    final generated = options.baseUrl;
    if (generated.isNotEmpty && options.path.startsWith('$generated/')) {
      options.path =
          ApiEndPoint.baseUrl + options.path.substring(generated.length);
    }
    options.baseUrl = ApiEndPoint.baseUrl;
  }

  /// Avoid stacking multiple sign-in redirects from parallel `/user/me` 401s.
  static bool _handlingUserMeUnauthorized = false;

  /// Why a request failed before any server answered, or null when the
  /// server did answer (those failures are recorded by the server).
  static String? _clientSideFailure(DioException e) {
    if (e.response != null) return null;
    return switch (e.type) {
      DioExceptionType.connectionTimeout ||
      DioExceptionType.sendTimeout ||
      DioExceptionType.receiveTimeout => 'timeout',
      DioExceptionType.connectionError => 'offline',
      DioExceptionType.badCertificate => 'certificate',
      _ => null,
    };
  }

  /// One client for the whole app, so its connections are used again. The
  /// session and the language are read at each request.
  Future<Dio> getDio() async => _dio ??= _newDio();

  Dio? _dio;

  Dio _newDio() {
    final dio = Dio();

    dio.interceptors.add(InterceptorsWrapper(
      onRequest: (options, handler) async {
        final token =
            await appPreferences.getString(AppLocalStrings.keyToken) ?? '';
        _useOneHost(options);
        // A read stops with the page that asked for it; nothing that saves,
        // uploads or sends ever does, nor the check of the session.
        if (options.method.toUpperCase() == 'GET' && !_isUserMePath(options)) {
          options.cancelToken ??= PageReads.current;
        }
        // The browser counts this limit until the whole answer is in.
        if (!kIsWeb) options.connectTimeout ??= _connectTimeout;
        options.headers[accept] = applicationJson;
        if (token.isEmpty) {
          options.headers.remove(authorization);
        } else {
          options.headers[authorization] = 'Bearer $token';
        }
        // Validation messages and `message` follow the app language.
        options.headers[defaultLanguage] =
            LocalizationService.instance.currentLanguageCode;

        // Never force JSON content-type onto multipart chat uploads
        // (images/voices/files) — that drops attachments on the server.
        final isMultipart = options.data is FormData ||
            (options.contentType?.toLowerCase().contains('multipart') ?? false);
        if (!isMultipart) {
          options.headers[contentType] = applicationJson;
          options.contentType = applicationJson;
        } else {
          options.headers.remove(contentType);
        }

        // Browser XHR only applies sendTimeout while uploading a body; setting
        // it on GET/HEAD dumps a Dio warning on every call.
        final answerTimeout = _answerTimeout(options);
        options.sendTimeout = options.data == null ? null : answerTimeout;
        options.receiveTimeout ??= answerTimeout;

        return handler.next(options);
      },
      onError: (e, handler) {
        final failure = _clientSideFailure(e);
        if (failure != null) unawaited(AppAnalytics.requestFailed(failure));
        final refusal = e.response?.data;
        if (refusal is Map && refusal['code'] == BlockedAccountNote.code) {
          unawaited(BlockedAccountNote.keep());
        }
        if (_isUserMeUnauthenticated(e)) {
          unawaited(_forceSignInFromUserMe());
        } else if (e.response?.statusCode == 401) {
          unawaited(_askWhetherSignedIn(dio, e.requestOptions));
        }
        final asks = IdentityQuestion.of(e);
        if (asks != null) {
          unawaited(
            IdentityQuestion.handle(
              dio,
              e,
              asks,
              handler,
              navigatorKey.currentContext,
            ),
          );
          return;
        }
        final askedAge = AgeQuestion.of(e);
        if (askedAge != null) {
          unawaited(
            AgeQuestion.handle(
              dio,
              e,
              askedAge,
              handler,
              navigatorKey.currentContext,
            ),
          );
          return;
        }
        return handler.next(e);
      },
      onResponse: (e, handler) {
        NoPhoto.clear(e.data);
        if (e.statusCode == 401 && _isUserMePath(e.requestOptions)) {
          unawaited(_forceSignInFromUserMe());
        } else if (e.statusCode == 401) {
          unawaited(_askWhetherSignedIn(dio, e.requestOptions));
        }
        final missing = MissingConsultation.of(e);
        if (missing != null) return handler.reject(missing);
        return handler.next(e);
      },
    ));

    if (!kReleaseMode) {
      // its debug mode so print app logs
      dio.interceptors.add(PrettyDioLogger(
          requestHeader: true,
          requestBody: true,
          responseHeader: true,
          request: true,
          responseBody: true,
          error: true,
          compact: true));
    }

    return dio;
  }

  static bool _askingWhetherSignedIn = false;

  /// Any page can be the first to be told "not signed in". One refusal does
  /// not end the session (a wrong password answers 401 too), so `/user/me` is
  /// asked once, and its own 401 signs the doctor out and says why.
  Future<void> _askWhetherSignedIn(Dio dio, RequestOptions refused) async {
    if (_askingWhetherSignedIn || _handlingUserMeUnauthorized) return;
    _askingWhetherSignedIn = true;
    try {
      final current =
          await appPreferences.getString(AppLocalStrings.keyToken) ?? '';
      // Nobody is signed in, or the refusal is for a session that is over.
      if (current.isEmpty ||
          refused.headers[authorization] != 'Bearer $current') {
        return;
      }
      await dio.get<dynamic>(ApiEndPoint.userMe);
    } catch (_) {
      // The interceptor above has already acted on a refusal.
    } finally {
      _askingWhetherSignedIn = false;
    }
  }

  bool _isUserMePath(RequestOptions options) {
    final path = options.path.toLowerCase();
    final uri = options.uri.toString().toLowerCase();
    return path.contains('/user/me') || uri.contains('/user/me');
  }

  /// `/user/me` + [DioExceptionType.badResponse] auth failure.
  bool _isUserMeUnauthenticated(DioException e) {
    if (!_isUserMePath(e.requestOptions)) return false;

    final status = e.response?.statusCode;
    if (status == 401) return true;

    if (e.type != DioExceptionType.badResponse) return false;

    final data = e.response?.data;
    if (data is! Map) return false;

    final message = data['message']?.toString().toLowerCase() ?? '';
    if (message.contains('authentication required') ||
        message.contains('unauthenticated')) {
      return true;
    }

    final errors = data['errors'];
    if (errors is Map) {
      final title = errors['title']?.toString().toLowerCase() ?? '';
      final errStatus = errors['status']?.toString();
      if (title.contains('unauthenticated') || errStatus == '401') {
        return true;
      }
    }

    return false;
  }

  Future<void> _forceSignInFromUserMe() async {
    if (_handlingUserMeUnauthorized) return;
    _handlingUserMeUnauthorized = true;

    try {
      try {
        if (sl.isRegistered<HomeCubit>()) {
          // Session clear + single Sign In navigation live in the cubit.
          await sl<HomeCubit>().signOutForUnUnauthenticated(ended: true);
        } else {
          await appPreferences.removeDoctorData();
          await appPreferences.removeData(AppLocalStrings.permissions);
          PermissionHelper.clearCache();
          await clearChatSessionOnSignOut();
          WidgetsBinding.instance.addPostFrameCallback((_) {
            final nav = navigatorKey.currentState;
            if (nav == null) return;
            final context = navigatorKey.currentContext;
            final currentName =
                context != null ? ModalRoute.of(context)?.settings.name : null;
            if (currentName == AppRoutes.signIn) return;
            nav.pushNamedAndRemoveUntil(AppRoutes.signIn, (route) => false);
          });
        }
      } catch (e) {
        debugPrint('user/me forceSignIn clear failed: $e');
        try {
          await appPreferences.removeDoctorData();
        } catch (_) {}
      }
    } finally {
      Future<void>.delayed(const Duration(seconds: 2), () {
        _handlingUserMeUnauthorized = false;
      });
    }
  }
}
