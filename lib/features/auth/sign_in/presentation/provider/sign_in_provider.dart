import 'package:flutter/material.dart';
import 'package:injectable/injectable.dart';

import '../../../signup/domain/entity/user_entity.dart';
import '../../domain/usecase/sign_in_usecase.dart';

enum SignInStatus { initial, loading, success, error }

@injectable
class SignInProvider extends ChangeNotifier {
  final SignInUseCase _signInUseCase;

  SignInProvider(this._signInUseCase);

  SignInStatus _status = SignInStatus.initial;
  String? _errorMessage;
  UserEntity? _currentUser;

  SignInStatus get status => _status;
  String? get errorMessage => _errorMessage;
  UserEntity? get currentUser => _currentUser;
  bool get isLoading => _status == SignInStatus.loading;

  /// Validates that the input is not empty (supports email or username)
  String? validateIdentifier(String? value) {
    if (value == null || value.trim().isEmpty) {
      return 'Email or username cannot be empty';
    }
    // We allow general text here; the backend/usecase handles the
    // resolution of username vs email.
    return null;
  }

  String? validatePassword(String? value) {
    if (value == null || value.isEmpty) {
      return 'Password cannot be empty';
    }
    return null;
  }

  Future<bool> signIn({
    required String identifier,
    required String password,
  }) async {
    _status = SignInStatus.loading;
    _errorMessage = null;
    notifyListeners();

    // Ensure your SignInUseCase is updated to accept 'identifier'
    final result = await _signInUseCase(identifier: identifier, password: password);

    return result.fold(
          (failure) {
        _status = SignInStatus.error;
        _errorMessage = failure.message;
        notifyListeners();
        return false;
      },
          (user) {
        _status = SignInStatus.success;
        _currentUser = user;
        notifyListeners();
        return true;
      },
    );
  }

  void resetError() {
    _errorMessage = null;
    notifyListeners();
  }
}