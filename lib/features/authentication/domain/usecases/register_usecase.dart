import 'package:dartz/dartz.dart';
import '../../../../exports.dart';

class RegisterUsecase
    implements BaseUseCase<RegisterUsecaseInput, AuthenticationModelResponse> {
  final AuthenticationRepository repository;

  RegisterUsecase(this.repository);

  @override
  Future<Either<Failure, AuthenticationModelResponse>> execute(
      RegisterUsecaseInput input) async {
    return await repository.register(body: input.body);
  }
}

class RegisterUsecaseInput {
  final Map<String, dynamic> body;

  RegisterUsecaseInput({required this.body});
}
