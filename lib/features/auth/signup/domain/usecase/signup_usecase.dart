import 'package:dartz/dartz.dart';
import 'package:injectable/injectable.dart';

import '../../../../../core/app_errors/failures.dart';
import '../repository/signup_repo.dart';

@injectable
class SignUpUseCase {
  final AuthRepository repository;
  SignUpUseCase(this.repository);

  Future<Either<Failure, void>> call({
    required String email,
    required String password,
    required String username,
  }) {
    return repository.signUp(email: email, password: password, username: username);
  }
}
