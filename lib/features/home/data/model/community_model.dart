
import '../../domain/entity/community_entity.dart';

class CommunityModel extends Community {
  const CommunityModel({
    required super.id,
    required super.name,
    super.imageUrl,
  });

  factory CommunityModel.fromJson(Map<String, dynamic> json) {
    return CommunityModel(
      id: json['id'] as String,
      name: json['name'] as String,
      imageUrl: json['image_url'] as String?,
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'id': id,
      'name': name,
      'image_url': imageUrl,
    };
  }
}