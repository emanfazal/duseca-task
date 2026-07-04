import 'package:dartz/dartz.dart';
import 'package:injectable/injectable.dart';
import '../../../../../core/app_errors/failures.dart';
import '../../../signup/domain/entity/user_entity.dart';
import '../../../signup/domain/repository/signup_repo.dart';


 // Adjust import to your path

@injectable
class SignInUseCase {
  final AuthRepository repository;

  SignInUseCase(this.repository);

  // Renamed parameter to identifier to match the updated Provider and Repository
  Future<Either<Failure, UserEntity>> call({
    required String identifier,
    required String password,
  }) {
    return repository.signIn(identifier: identifier, password: password);
  }
}