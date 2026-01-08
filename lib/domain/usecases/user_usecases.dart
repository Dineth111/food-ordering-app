import 'package:dartz/dartz.dart';
import 'package:equatable/equatable.dart';
import 'package:food_ordering_app/core/errors/failures.dart';
import 'package:food_ordering_app/core/usecases/usecase.dart';
import 'package:food_ordering_app/domain/entities/user_entity.dart';
import 'package:food_ordering_app/domain/repositories/user_repository.dart';

class GetUserProfile implements UseCase<UserEntity, GetUserProfileParams> {
  final UserRepository repository;

  GetUserProfile(this.repository);

  @override
  Future<Either<Failure, UserEntity>> call(GetUserProfileParams params) async {
    return repository.getUserProfile(params.userId);
  }
}

class GetUserProfileParams extends Equatable {
  final String userId;

  const GetUserProfileParams({required this.userId});

  @override
  List<Object?> get props => [userId];
}

class UpdateUserProfile
    implements UseCase<UserEntity, UpdateUserProfileParams> {
  final UserRepository repository;

  UpdateUserProfile(this.repository);

  @override
  Future<Either<Failure, UserEntity>> call(
      UpdateUserProfileParams params) async {
    return repository.updateUserProfile(params.user);
  }
}

class UpdateUserProfileParams extends Equatable {
  final UserEntity user;

  const UpdateUserProfileParams({required this.user});

  @override
  List<Object?> get props => [user];
}
