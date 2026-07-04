import 'package:flutter/material.dart';
import 'package:injectable/injectable.dart';
import 'package:supabase_flutter/supabase_flutter.dart';

import '../../domain/usecase/resend_email_verificaiton_usecase.dart';
import '../../domain/usecase/signup_usecase.dart';


@injectable
class SignUpProvider extends ChangeNotifier {
  final SignUpUseCase _signUpUseCase;
  final ResendVerificationEmailUseCase _resendVerificationEmailUseCase;
  final SupabaseClient _supabaseClient;

  SignUpProvider(
      this._signUpUseCase,
      this._resendVerificationEmailUseCase,
      this._supabaseClient,
      ) {
    // Listen for the session being established the moment the user
    // clicks the verification link — this is what unblocks navigation
    // away from the "check your email" screen, with no code entry needed.
    _supabaseClient.auth.onAuthStateChange.listen((data) {
      if (data.event == AuthChangeEvent.signedIn && data.session != null) {
        _isVerified = true;
        notifyListeners();
      }
    });
  }

  bool _isLoading = false;
  String? _errorMessage;
  String _registeredEmail = '';
  bool _isVerified = false;

  bool get isLoading => _isLoading;
  String? get errorMessage => _errorMessage;
  String get registeredEmail => _registeredEmail;
  bool get isVerified => _isVerified; // the verify screen watches this to auto-navigate

  // 1. Username Field Validation
  String? validateUsername(String? value) {
    if (value == null || value.trim().isEmpty) {
      return 'Username cannot be empty';
    }
    if (value.trim().length < 3) {
      return 'Username must be at least 3 characters';
    }
    if (!RegExp(r'^[a-zA-Z0-9_]+$').hasMatch(value.trim())) {
      return 'Only letters, numbers, and underscores allowed';
    }
    return null;
  }

  // 2. Email Field Validation
  String? validateEmail(String? value) {
    if (value == null || value.trim().isEmpty) {
      return 'Email address cannot be empty';
    }
    final emailRegex = RegExp(r'^[\w-\.]+@([\w-]+\.)+[\w-]{2,4}$');
    if (!emailRegex.hasMatch(value.trim())) {
      return 'Please enter a valid email address';
    }
    return null;
  }

  // 3. Strict Standard Password Validation
  String? validatePassword(String? value) {
    if (value == null || value.isEmpty) {
      return 'Password cannot be empty';
    }
    if (value.length < 10) {
      return 'Password must be at least 10 characters long';
    }
    if (!RegExp(r'[A-Z]').hasMatch(value)) {
      return 'Password must contain at least one uppercase letter';
    }
    if (!RegExp(r'[0-9]').hasMatch(value)) {
      return 'Password must contain at least one number';
    }
    if (!RegExp(r'[!@#\$&*~•_-]').hasMatch(value)) {
      return 'Password must contain at least one special character';
    }
    return null;
  }

  // 4. Registration Submission Flow
  Future<bool> registerUser({
    required String username,
    required String email,
    required String password,
  }) async {
    _isLoading = true;
    _errorMessage = null;
    notifyListeners();

    final result = await _signUpUseCase(
      email: email,
      password: password,
      username: username,
    );

    return result.fold(
          (failure) {
        _errorMessage = failure.message;
        _isLoading = false;
        notifyListeners();
        return false;
      },
          (_) {
        _registeredEmail = email;
        _isLoading = false;
        notifyListeners();
        return true; // signup succeeded, verification email sent — navigate to waiting screen
      },
    );
  }

  // 5. Resend the verification email
  Future<bool> resendVerificationEmail() async {
    if (_registeredEmail.isEmpty) return false;

    _isLoading = true;
    _errorMessage = null;
    notifyListeners();

    final result = await _resendVerificationEmailUseCase(email: _registeredEmail);

    return result.fold(
          (failure) {
        _errorMessage = failure.message;
        _isLoading = false;
        notifyListeners();
        return false;
      },
          (_) {
        _isLoading = false;
        notifyListeners();
        return true;
      },
    );
  }
}