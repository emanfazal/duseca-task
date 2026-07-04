import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';
import 'package:injectable/injectable.dart';
import 'package:supabase_flutter/supabase_flutter.dart';

import '../../../../profile/data/datasource/profile_remote_dss.dart';
import '../../../../profile/data/model/profile_model.dart';

@injectable
class ProfileSetupProvider extends ChangeNotifier {
  final ProfileRemoteDataSource remoteDataSource;

  ProfileSetupProvider({required this.remoteDataSource});

  bool _isLoading = false;
  bool get isLoading => _isLoading;

  String? _error;
  String? get error => _error;

  /// Sanitizes UI selection labels to match database lowercase ENUM variants
  String _sanitizeGender(String uiGender) {
    final normalized = uiGender.trim().toLowerCase();
    if (normalized == 'non-binary' || normalized == 'non_binary') {
      return 'non_binary';
    }
    if (['male', 'female', 'other'].contains(normalized)) {
      return normalized;
    }
    return 'other';
  }

  /// Sanitizes UI relationship strings to match database ENUM variants (image_82ebe2.jpg fix)
  String _sanitizeRelationshipStatus(String uiStatus) {
    switch (uiStatus.trim()) {
      case "Single":
        return "single";
      case "Dating/Romantic Relationship":
        return "dating"; // Maps complex UI text to simple DB variants
      case "Married":
        return "married";
      case "Divorced":
        return "divorced";
      case "Others":
      default:
        return "other";
    }
  }

  /// Sanitizes UI education text strings to match database snake_case ENUM variants
  String? _sanitizeEducation(String? uiEducation) {
    if (uiEducation == null || uiEducation.isEmpty) return null;

    switch (uiEducation.trim()) {
      case "Middle School":
        return "middle_school";
      case "High School":
        return "high_school";
      case "Bachelor’s":
      case "Bachelor":
        return "bachelors";
      case "Master’s/MBA/JD":
        return "masters_mba_jd";
      case "PhD":
        return "phd";
      case "Others":
      default:
        return "other";
    }
  }

  /// Updates profile configurations and navigates to core shell application
  Future<void> updateProfileSetup({
    required BuildContext context,
    required String username,
    required String email,
    required String gender,
    required String relationshipStatus,
    required String birthday,
    String? ethnicity,
    String? personalityEi,
    String? personalitySn,
    String? personalityFt,
    String? personalityPj,
    String? highestEducation,
  }) async {
    final user = Supabase.instance.client.auth.currentSession?.user;
    if (user == null) {
      _error = "Active user session not detected.";
      notifyListeners();
      return;
    }

    _isLoading = true;
    _error = null;
    notifyListeners();

    try {
      // Clean up all UI text parameters to prevent DB constraints crashes
      final safeDbGender = _sanitizeGender(gender);
      final safeDbRelationship = _sanitizeRelationshipStatus(relationshipStatus);
      final safeDbEducation = _sanitizeEducation(highestEducation);

      final profilePayload = ProfileModel(
        id: user.id,
        username: username,
        email: email,
        ethnicity: ethnicity,
        gender: safeDbGender,
        relationshipStatus: safeDbRelationship, // Applied fix here!
        birthday: birthday,
        personalityEi: personalityEi,
        personalitySn: personalitySn,
        personalityFt: personalityFt,
        personalityPj: personalityPj,
        highestEducation: safeDbEducation,
      );

      // 1. Write the payload data to the database
      await remoteDataSource.updateProfile(profilePayload);

      // 2. Force session tokens reload to pull down metadata modified via database triggers
      await Supabase.instance.client.auth.refreshSession();

      if (context.mounted) {
        // 3. Complete execution and forward to main hub navigation routing layers
        context.go('/main-screen');
      }
    } catch (e) {
      _error = e.toString();
    } finally {
      _isLoading = false;
      notifyListeners();
    }
  }
}