import 'package:dartz/dartz.dart';
import 'package:dio/dio.dart';
import 'package:egy_akin/exports.dart';
import 'package:egy_akin/features/authentication/data/models/authentication_with_google_model_response.dart';
import 'package:egy_akin/features/authentication/domain/usecases/sign_in_with_apple_usecase.dart';
import 'package:egy_akin/features/authentication/domain/usecases/sign_in_with_google_usecase.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:shared_preferences/shared_preferences.dart';
// ignore: depend_on_referenced_packages
import 'package:sign_in_with_apple_platform_interface/sign_in_with_apple_platform_interface.dart';

/// Keeps the body of each request.
class _Adapter implements HttpClientAdapter {
  final bodies = <Object?>[];

  @override
  Future<ResponseBody> fetch(
    RequestOptions options,
    Stream<Uint8List>? requestStream,
    Future<void>? cancelFuture,
  ) async {
    bodies.add(options.data);
    return ResponseBody.fromString(
      '{}',
      200,
      headers: {
        'content-type': ['application/json'],
      },
    );
  }

  @override
  void close({bool force = false}) {}
}

/// Apple's window: answers with the name only when it has one to give.
class _Apple extends SignInWithApplePlatform {
  _Apple(this.givenName, this.familyName);

  final String? givenName;
  final String? familyName;

  @override
  Future<bool> isAvailable() async => true;

  @override
  Future<AuthorizationCredentialAppleID> getAppleIDCredential({
    required List<AppleIDAuthorizationScopes> scopes,
    WebAuthenticationOptions? webAuthenticationOptions,
    String? nonce,
    String? state,
  }) async => AuthorizationCredentialAppleID(
    userIdentifier: 'u',
    givenName: givenName,
    familyName: familyName,
    email: null,
    authorizationCode: 'code',
    identityToken: 'token',
    state: null,
  );
}

/// Sends the input through the generated client, then stops the sign-in.
class _Repo extends Fake implements AuthenticationRepository {
  _Repo(this.api);

  final ApiServices api;

  @override
  Future<Either<Failure, AuthenticationWithGoogleModelResponse>>
  signInWithApple({
    required String? identityToken,
    required String? authorizationCode,
    required String deviceId,
    required String? fcmToken,
    Map<String, dynamic>? user,
  }) async {
    await AuthenticationDataSourceImpl(api).signInWithApple(
      identityToken: identityToken,
      authorizationCode: authorizationCode,
      deviceId: deviceId,
      fcmToken: fcmToken,
      user: user,
    );
    return Left(Failure(400, 'stop'));
  }
}

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();

  Future<Map<String, dynamic>> signIn(String? given, String? family) async {
    SharedPreferences.setMockInitialValues({});
    TestDefaultBinaryMessengerBinding.instance.defaultBinaryMessenger
        .setMockMethodCallHandler(
          const MethodChannel('plugins.it_nomads.com/flutter_secure_storage'),
          (call) async => null,
        );
    final before = SignInWithApplePlatform.instance;
    SignInWithApplePlatform.instance = _Apple(given, family);
    addTearDown(() => SignInWithApplePlatform.instance = before);
    final adapter = _Adapter();
    final repo = _Repo(ApiServices(Dio()..httpClientAdapter = adapter));
    final cubit = AuthenticationCubit(
      SignInUsecase(repo),
      RegisterUsecase(repo),
      SignInWithGoogleUsecase(repo),
      SignInWithAppleUsecase(repo),
    );
    addTearDown(cubit.close);
    await cubit.signInWithApple();
    return adapter.bodies.single! as Map<String, dynamic>;
  }

  test(
    'the name Apple gives at the first sign-in goes to the server',
    () async {
      final body = await signIn('Sara ', 'Ali');
      expect(body['identity_token'], 'token');
      expect(body['user'], {
        'name': {'firstName': 'Sara', 'lastName': 'Ali'},
      });
    },
  );

  test('one part of the name is enough', () async {
    expect((await signIn(null, 'Ali'))['user'], {
      'name': {'firstName': '', 'lastName': 'Ali'},
    });
  });

  test('later sign-ins send no name, so the request is as before', () async {
    expect((await signIn(null, null)).keys, isNot(contains('user')));
    expect((await signIn('', ' ')).keys, isNot(contains('user')));
  });
}
