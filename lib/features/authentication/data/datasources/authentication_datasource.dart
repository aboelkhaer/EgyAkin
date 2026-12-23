import 'package:egy_akin/features/authentication/data/models/authentication_with_google_model_response.dart';

import '../../../../exports.dart';

abstract class AuthenticationDataSource {
  Future<AuthenticationModelResponse> signIn({
    required String email,
    required String password,
    required String? fcmToken,
    required String deviceId,
  });
  Future<AuthenticationModelResponse> register({
    required Map<String, dynamic> body,
  });
  Future<SendFCMTokenModelResponse> sendFCMToken({
    required String? fcmToken,
  });
  Future<AuthenticationWithGoogleModelResponse> signInWithGoogle({
    required String? accessToken,
    required String deviceId,
    required String? fcmToken,
  });
  Future<AuthenticationWithGoogleModelResponse> signInWithApple({
    required String? identityToken,
    required String? authorizationCode,
    required String deviceId,
    required String? fcmToken,
    Map<String, dynamic>? user,
  });
}

class AuthenticationDataSourceImpl implements AuthenticationDataSource {
  final ApiServices _apiServices;

  AuthenticationDataSourceImpl(this._apiServices);

  @override
  Future<AuthenticationModelResponse> signIn({
    required String email,
    required String password,
    required String? fcmToken,
    required String deviceId,
  }) async {
    return await _apiServices.signIn(email, password, fcmToken, deviceId);
  }

  @override
  Future<AuthenticationModelResponse> register({
    required Map<String, dynamic> body,
  }) async {
    final payload = Map<String, dynamic>.from(body);
    payload['dynamic_form'] = true;
    payload['locale'] =
        LocalizationService.instance.currentLanguageCode;
    // Drop empty optional keys rather than sending "".
    payload.removeWhere(
      (key, value) =>
          value == null || (value is String && value.trim().isEmpty),
    );
    return await _apiServices.register(payload);
  }

  @override
  Future<SendFCMTokenModelResponse> sendFCMToken(
      {required String? fcmToken}) async {
    return await _apiServices.sendFCMToken(fcmToken);
  }

  @override
  Future<AuthenticationWithGoogleModelResponse> signInWithGoogle({
    required String? accessToken,
    required String deviceId,
    required String? fcmToken,
  }) async {
    return await _apiServices.signInWithGoogle(accessToken, deviceId, fcmToken);
  }

  @override
  Future<AuthenticationWithGoogleModelResponse> signInWithApple({
    required String? identityToken,
    required String? authorizationCode,
    required String deviceId,
    required String? fcmToken,
    Map<String, dynamic>? user,
  }) async {
    return await _apiServices.signInWithApple(
        identityToken, authorizationCode, deviceId, fcmToken, user);
  }
}
