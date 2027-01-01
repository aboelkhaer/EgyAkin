import 'package:dartz/dartz.dart';
import '../../../../exports.dart';

class ChangePasswordForResetPasswordUsecase
    implements
        BaseUseCase<ChangePasswordForResetPasswordUseCaseInput,
            ResetPasswordModelResponse> {
  final ResetPasswordRepository repository;

  ChangePasswordForResetPasswordUsecase(this.repository);

  @override
  Future<Either<Failure, ResetPasswordModelResponse>> execute(
      ChangePasswordForResetPasswordUseCaseInput input) async {
    return await repository.changePasswordForResetPassword(
        email: input.email,
        password: input.password,
        resetToken: input.resetToken);
  }
}

class ChangePasswordForResetPasswordUseCaseInput {
  final String email;
  final String password;

  /// What the server gave for the right code.
  final String? resetToken;
  const ChangePasswordForResetPasswordUseCaseInput({
    required this.email,
    required this.password,
    this.resetToken,
  });
}
