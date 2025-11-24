import 'package:cloud_firestore/cloud_firestore.dart';
import '../../core/constants/firebase_constants.dart';
import '../models/user_model.dart';

abstract class UserRemoteDataSource {
  Future<UserModel> getUserById(String uid);
  Future<void> updateUser(UserModel user);
  Future<void> updateUserRole(String uid, String newRole);
  Stream<UserModel> getUserStream(String uid);
}

class UserRemoteDataSourceImpl implements UserRemoteDataSource {
  final FirebaseFirestore firestore;

  UserRemoteDataSourceImpl({required this.firestore});

  @override
  Future<UserModel> getUserById(String uid) async {
    final doc = await firestore
        .collection(FirebaseConstants.usersCollection)
        .doc(uid)
        .get();

    if (!doc.exists) {
      throw Exception('User not found');
    }

    return UserModel.fromJson(doc.data()!);
  }

  @override
  Future<void> updateUser(UserModel user) async {
    await firestore
        .collection(FirebaseConstants.usersCollection)
        .doc(user.uid)
        .update(user.toJson());
  }

  @override
  Future<void> updateUserRole(String uid, String newRole) async {
    await firestore
        .collection(FirebaseConstants.usersCollection)
        .doc(uid)
        .update({'role': newRole});
  }

  @override
  Stream<UserModel> getUserStream(String uid) {
    return firestore
        .collection(FirebaseConstants.usersCollection)
        .doc(uid)
        .snapshots()
        .map((doc) {
      if (!doc.exists) {
        throw Exception('User not found');
      }
      return UserModel.fromJson(doc.data()!);
    });
  }
}
