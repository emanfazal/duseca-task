// ---------- domain/usecases/resend_verification_email_usecase.dart ----------
import 'package:dartz/dartz.dart';
import 'package:injectable/injectable.dart';

import '../../../../../core/app_errors/failures.dart';
import '../repository/signup_repo.dart';

@injectable
class ResendVerificationEmailUseCase {
  final AuthRepository repository;
  ResendVerificationEmailUseCase(this.repository);

  Future<Either<Failure, void>> call({required String email}) {
    return repository.resendVerificationEmail(email: email);
  }
}