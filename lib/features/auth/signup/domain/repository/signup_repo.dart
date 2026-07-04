import 'package:dartz/dartz.dart'; // Imports the Either functional type wrapper
import 'package:injectable/injectable.dart';
import '../../../../../core/app_errors/failures.dart';
import '../entity/user_entity.dart';
abstract class AuthRepository {
  /// Calls Supabase signUp() — creates the auth.users row (unconfirmed),
  /// which triggers Supabase to automatically send the verification email
  /// (per Requirement A.2). No session is returned — Supabase does not
  /// grant one until the user clicks the link in that email.
  Future<Either<Failure, void>> signUp({
    required String email,
    required String password,
    required String username,
  });

  /// Lets the user request the verification email again, in case
  /// it didn't arrive or expired.
  Future<Either<Failure, void>> resendVerificationEmail({
    required String email,
  });
  Future<Either<Failure, UserEntity>> signIn({
    required String identifier, // Changed from email
    required String password,
  });
}