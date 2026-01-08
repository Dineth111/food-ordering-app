import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:food_ordering_app/core/errors/failures.dart';
import 'package:food_ordering_app/data/datasources/user_local_datasource.dart';
import 'package:food_ordering_app/data/datasources/user_local_datasource_impl.dart';
import 'package:food_ordering_app/data/repositories/user_repository_impl.dart';
import 'package:food_ordering_app/domain/entities/user_entity.dart';
import 'package:food_ordering_app/domain/repositories/user_repository.dart';
import 'package:food_ordering_app/domain/usecases/user_usecases.dart';

// Dependency Injection
final userLocalDataSourceProvider = Provider<UserLocalDataSource>((ref) {
  return UserLocalDataSourceImpl();
});

final userRepositoryProvider = Provider<UserRepository>((ref) {
  return UserRepositoryImpl(
      localDataSource: ref.watch(userLocalDataSourceProvider));
});

final getUserProfileUseCaseProvider = Provider<GetUserProfile>((ref) {
  return GetUserProfile(ref.watch(userRepositoryProvider));
});

final updateUserProfileUseCaseProvider = Provider<UpdateUserProfile>((ref) {
  return UpdateUserProfile(ref.watch(userRepositoryProvider));
});

// User Profile State Management
class UserProfileState {
  final UserEntity? user;
  final bool isLoading;
  final Failure? error;

  UserProfileState({this.user, this.isLoading = false, this.error});

  UserProfileState copyWith({
    UserEntity? user,
    bool? isLoading,
    Failure? error,
  }) {
    return UserProfileState(
      user: user ?? this.user,
      isLoading: isLoading ?? this.isLoading,
      error: error,
    );
  }
}

class UserProfileNotifier extends StateNotifier<UserProfileState> {
  final GetUserProfile _getUserProfile;
  final UpdateUserProfile _updateUserProfile;

  UserProfileNotifier(this._getUserProfile, this._updateUserProfile)
      : super(UserProfileState());

  Future<void> loadUserProfile(String userId) async {
    state = state.copyWith(isLoading: true, error: null);
    final result = await _getUserProfile(GetUserProfileParams(userId: userId));
    state = result.fold(
      (failure) => state.copyWith(isLoading: false, error: failure),
      (user) => state.copyWith(isLoading: false, user: user),
    );
  }

  Future<void> updateUserProfile(UserEntity user) async {
    state = state.copyWith(isLoading: true, error: null);
    final result =
        await _updateUserProfile(UpdateUserProfileParams(user: user));
    state = result.fold(
      (failure) => state.copyWith(isLoading: false, error: failure),
      (user) => state.copyWith(isLoading: false, user: user),
    );
  }
}

final userProfileProvider =
    StateNotifierProvider<UserProfileNotifier, UserProfileState>((ref) {
  return UserProfileNotifier(
    ref.watch(getUserProfileUseCaseProvider),
    ref.watch(updateUserProfileUseCaseProvider),
  );
});
