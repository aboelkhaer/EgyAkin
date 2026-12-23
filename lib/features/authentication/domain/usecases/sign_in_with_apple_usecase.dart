import 'package:dartz/dartz.dart';
import 'package:egy_akin/features/authentication/data/models/authentication_with_google_model_response.dart';
import '../../../../exports.dart';

class SignInWithAppleUsecase
    implements
        BaseUseCase<SignInWithAppleUseCaseInput,
            AuthenticationWithGoogleModelResponse> {
  final AuthenticationRepository repository;

  SignInWithAppleUsecase(this.repository);

  @override
  Future<Either<Failure, AuthenticationWithGoogleModelResponse>> execute(
      SignInWithAppleUseCaseInput input) async {
    return await repository.signInWithApple(
      identityToken: input.identityToken,
      authorizationCode: input.authorizationCode,
      deviceId: input.deviceId,
      fcmToken: input.fcmToken,
      user: input.user,
    );
  }
}

/// The doctor's name as the server reads it, or null when Apple gave none.
/// Apple gives it only the first time a doctor signs in to the app.
Map<String, dynamic>? appleUser(String? givenName, String? familyName) {
  final first = givenName?.trim() ?? '';
  final last = familyName?.trim() ?? '';
  if (first.isEmpty && last.isEmpty) return null;
  return {
    'name': {'firstName': first, 'lastName': last},
  };
}

class SignInWithAppleUseCaseInput {
  final String? identityToken;
  final String? authorizationCode;
  final String deviceId;
  final String? fcmToken;

  /// See [appleUser].
  final Map<String, dynamic>? user;
  const SignInWithAppleUseCaseInput({
    required this.identityToken,
    required this.authorizationCode,
    required this.deviceId,
    required this.fcmToken,
    this.user,
  });
}
