import 'package:cloud_firestore/cloud_firestore.dart';
import '../../domain/entities/user_entity.dart';

class UserModel extends UserEntity {
  const UserModel({
    required super.uid,
    required super.name,
    required super.email,
    required super.role,
    super.profileImage,
    required super.createdAt,
    required super.purchasedBooks,
    required super.notificationSettings,
  });

  factory UserModel.fromJson(Map<String, dynamic> json) {
    return UserModel(
      uid: json['uid'] as String,
      name: json['name'] as String,
      email: json['email'] as String,
      role: json['role'] as String,
      profileImage: json['profileImage'] as String?,
      createdAt: (json['createdAt'] as Timestamp).toDate(),
      purchasedBooks: List<String>.from(json['purchasedBooks'] ?? []),
      notificationSettings: json['notificationSettings'] as Map<String, dynamic>? ?? {},
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'uid': uid,
      'name': name,
      'email': email,
      'role': role,
      'profileImage': profileImage,
      'createdAt': Timestamp.fromDate(createdAt),
      'purchasedBooks': purchasedBooks,
      'notificationSettings': notificationSettings,
    };
  }

  factory UserModel.fromEntity(UserEntity entity) {
    return UserModel(
      uid: entity.uid,
      name: entity.name,
      email: entity.email,
      role: entity.role,
      profileImage: entity.profileImage,
      createdAt: entity.createdAt,
      purchasedBooks: entity.purchasedBooks,
      notificationSettings: entity.notificationSettings,
    );
  }
}
