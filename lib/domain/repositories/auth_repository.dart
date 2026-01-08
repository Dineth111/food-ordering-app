import 'package:dartz/dartz.dart';
import 'package:food_ordering_app/core/errors/failures.dart';
import 'package:food_ordering_app/domain/entities/user_entity.dart';

abstract class AuthRepository {
  Future<Either<Failure, UserEntity>> login(String email, String password);
  Future<Either<Failure, UserEntity>> register(
      String name, String email, String password);
  Future<Either<Failure, void>> logout();

  Future<Either<Failure, void>> changePassword({
    required String email,
    required String currentPassword,
    required String newPassword,
  });
}
