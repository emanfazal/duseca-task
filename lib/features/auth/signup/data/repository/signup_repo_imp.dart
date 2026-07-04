import 'package:dartz/dartz.dart';
import 'package:injectable/injectable.dart';
import 'package:supabase_flutter/supabase_flutter.dart';

import '../../../../../core/app_errors/failures.dart';
import '../../domain/entity/user_entity.dart';
import '../../domain/repository/signup_repo.dart';
import '../datasource/auth_remote_ds.dart';


@LazySingleton(as: AuthRepository)
class AuthRepositoryImpl implements AuthRepository {
  final AuthRemoteDataSource remoteDataSource;
  AuthRepositoryImpl(this.remoteDataSource);

  @override
  Future<Either<Failure, void>> signUp({
    required String email,
    required String password,
    required String username,
  }) async {
    try {
      await remoteDataSource.signUp(email: email, password: password, username: username);
      return const Right(null);
    } on AuthException catch (e) {
      return Left(AuthFailure(_mapAuthError(e)));
    } catch (e) {
      return Left(ServerFailure(e.toString()));
    }
  }

  @override
  Future<Either<Failure, void>> resendVerificationEmail({required String email}) async {
    try {
      await remoteDataSource.resendVerificationEmail(email: email);
      return const Right(null);
    } on AuthException catch (e) {
      return Left(AuthFailure(_mapAuthError(e)));
    } catch (e) {
      return Left(ServerFailure(e.toString()));
    }
  }

  String _mapAuthError(AuthException e) {
    final msg = e.message.toLowerCase();
    if (msg.contains('already registered') || msg.contains('already exists')) {
      return 'An account with this email already exists';
    }
    if (msg.contains('rate limit')) {
      return 'Too many attempts — please wait a moment and try again';
    }
    return e.message;
  }

  @override
  Future<Either<Failure, UserEntity>> signIn({
    required String identifier,
    required String password,
  }) async {
    try {
      final user = await remoteDataSource.signIn(identifier: identifier, password: password);
      return Right(user);
    } on AuthException catch (e) {
      return Left(AuthFailure(_mapAuthError(e)));
    } on PostgrestException catch (e) {
      // Thrown if signInWithPassword succeeds but the .from('profiles') fetch fails —
      // e.g. RLS blocking it, or a genuinely missing profile row
      return Left(ServerFailure('Could not load profile: ${e.message}'));
    } catch (e) {
      return Left(ServerFailure(e.toString()));
    }
  }
}