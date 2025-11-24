import 'package:dartz/dartz.dart';
import '../../core/error/failures.dart';
import '../entities/user_entity.dart';

abstract class UserRepository {
  Future<Either<Failure, UserEntity>> getUserById(String uid);
  Future<Either<Failure, void>> updateUser(UserEntity user);
  Future<Either<Failure, void>> updateUserRole(String uid, String newRole);
  Stream<UserEntity> getUserStream(String uid);
}
