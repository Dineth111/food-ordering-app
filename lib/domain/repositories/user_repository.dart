import 'package:dartz/dartz.dart';
import 'package:food_ordering_app/core/errors/failures.dart';
import 'package:food_ordering_app/domain/entities/user_entity.dart';

abstract class UserRepository {
  Future<Either<Failure, UserEntity>> getUserProfile(String userId);
  Future<Either<Failure, UserEntity>> updateUserProfile(UserEntity user);
}

