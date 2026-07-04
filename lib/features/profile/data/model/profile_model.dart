class ProfileModel {
  final String id;
  final String username;
  final String email;
  final String? ethnicity;
  final String? gender;
  final String? relationshipStatus;
  final String? birthday; // Formatted as YYYY-MM-DD for the database date type
  final String? personalityEi;
  final String? personalitySn;
  final String? personalityFt;
  final String? personalityPj;
  final String? highestEducation;

  ProfileModel({
    required this.id,
    required this.username,
    required this.email,
    this.ethnicity,
    this.gender,
    this.relationshipStatus,
    this.birthday,
    this.personalityEi,
    this.personalitySn,
    this.personalityFt,
    this.personalityPj,
    this.highestEducation,
  });

  /// Factory constructor to parse profile from Supabase response maps safely
  factory ProfileModel.fromJson(Map<String, dynamic> json) {
    return ProfileModel(
      id: json['id'] as String,
      username: json['username'] as String,
      email: json['email'] as String,
      ethnicity: json['ethnicity'] as String?,
      gender: json['gender'] as String?,
      relationshipStatus: json['relationship_status'] as String?,
      birthday: json['birthday'] as String?,
      personalityEi: json['personality_ei'] as String?,
      personalitySn: json['personality_sn'] as String?,
      personalityFt: json['personality_ft'] as String?,
      personalityPj: json['personality_pj'] as String?,
      highestEducation: json['highest_education'] as String?,
    );
  }

  /// Converts the model into a payload for updating rows
  Map<String, dynamic> toJson() {
    return {
      'username': username,
      'email': email,
      'ethnicity': ethnicity,
      'gender': gender,
      'relationship_status': relationshipStatus,
      'birthday': birthday,
      'personality_ei': personalityEi,
      'personality_sn': personalitySn,
      'personality_ft': personalityFt,
      'personality_pj': personalityPj,
      'highest_education': highestEducation,
    };
  }
}