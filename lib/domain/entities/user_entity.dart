import 'package:equatable/equatable.dart';

class UserEntity extends Equatable {
  final String uid;
  final String name;
  final String email;
  final String role;
  final String? profileImage;
  final DateTime createdAt;
  final List<String> purchasedBooks;
  final Map<String, dynamic> notificationSettings;

  const UserEntity({
    required this.uid,
    required this.name,
    required this.email,
    required this.role,
    this.profileImage,
    required this.createdAt,
    required this.purchasedBooks,
    required this.notificationSettings,
  });

  @override
  List<Object?> get props => [
        uid,
        name,
        email,
        role,
        profileImage,
        createdAt,
        purchasedBooks,
        notificationSettings,
      ];
}
