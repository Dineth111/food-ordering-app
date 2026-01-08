import 'package:dartz/dartz.dart';
import 'package:food_ordering_app/core/errors/exceptions.dart';
import 'package:food_ordering_app/core/errors/failures.dart';
import 'package:food_ordering_app/data/datasources/user_local_datasource.dart';
import 'package:food_ordering_app/data/models/user_model.dart';
import 'package:food_ordering_app/domain/entities/user_entity.dart';
import 'package:food_ordering_app/domain/repositories/user_repository.dart';

class UserRepositoryImpl implements UserRepository {
  final UserLocalDataSource localDataSource;

  UserRepositoryImpl({required this.localDataSource});

  @override
  Future<Either<Failure, UserEntity>> getUserProfile(String userId) async {
    try {
      final userModel = await localDataSource.getUserProfile(userId);
      return Right(userModel);
    } on CacheException {
      return Left(CacheFailure());
    }
  }

  @override
  Future<Either<Failure, UserEntity>> updateUserProfile(UserEntity user) async {
    try {
      final userModel =
          UserModel(id: user.id, email: user.email, name: user.name);
      final updatedUser = await localDataSource.updateUserProfile(userModel);
      return Right(updatedUser);
    } on CacheException {
      return Left(CacheFailure());
    }
  }
}
