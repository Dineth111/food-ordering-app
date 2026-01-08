import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:food_ordering_app/core/errors/failures.dart';
import 'package:food_ordering_app/core/usecases/usecase.dart';
import 'package:food_ordering_app/data/datasources/auth_remote_datasource.dart';
import 'package:food_ordering_app/data/datasources/auth_remote_datasource_impl.dart';
import 'package:food_ordering_app/data/repositories/auth_repository_impl.dart';
import 'package:food_ordering_app/domain/entities/user_entity.dart';
import 'package:food_ordering_app/domain/repositories/auth_repository.dart';
import 'package:food_ordering_app/domain/usecases/auth_usecases.dart';

// Dependency Injection
final authRemoteDataSourceProvider = Provider<AuthRemoteDataSource>((ref) {
  return AuthRemoteDataSourceImpl();
});

final authRepositoryProvider = Provider<AuthRepository>((ref) {
  return AuthRepositoryImpl(
      remoteDataSource: ref.watch(authRemoteDataSourceProvider));
});

final loginUserUseCaseProvider = Provider<LoginUser>((ref) {
  return LoginUser(ref.watch(authRepositoryProvider));
});

final registerUserUseCaseProvider = Provider<RegisterUser>((ref) {
  return RegisterUser(ref.watch(authRepositoryProvider));
});

final logoutUserUseCaseProvider = Provider<LogoutUser>((ref) {
  return LogoutUser(ref.watch(authRepositoryProvider));
});

final changePasswordUseCaseProvider = Provider<ChangePassword>((ref) {
  return ChangePassword(ref.watch(authRepositoryProvider));
});

// Auth State Management
class AuthState {
  final UserEntity? user;
  final bool isLoading;
  final Failure? error;

  AuthState({this.user, this.isLoading = false, this.error});

  AuthState copyWith({
    UserEntity? user,
    bool? isLoading,
    Failure? error,
  }) {
    return AuthState(
      user: user ?? this.user,
      isLoading: isLoading ?? this.isLoading,
      error: error,
    );
  }
}

class AuthNotifier extends StateNotifier<AuthState> {
  final LoginUser _loginUser;
  final RegisterUser _registerUser;
  final LogoutUser _logoutUser;
  final ChangePassword _changePassword;

  AuthNotifier(
    this._loginUser,
    this._registerUser,
    this._logoutUser,
    this._changePassword,
  ) : super(AuthState());

  Future<void> login(String email, String password) async {
    state = state.copyWith(isLoading: true, error: null);
    final result =
        await _loginUser(LoginParams(email: email, password: password));
    state = result.fold(
      (failure) => state.copyWith(isLoading: false, error: failure),
      (user) => state.copyWith(isLoading: false, user: user),
    );
  }

  Future<void> register(String name, String email, String password) async {
    state = state.copyWith(isLoading: true, error: null);
    final result = await _registerUser(
        RegisterParams(name: name, email: email, password: password));
    state = result.fold(
      (failure) => state.copyWith(isLoading: false, error: failure),
      (user) => state.copyWith(isLoading: false, user: user),
    );
  }

  Future<void> logout() async {
    state = state.copyWith(isLoading: true, error: null);
    final result = await _logoutUser(NoParams());
    state = result.fold(
      (failure) => state.copyWith(isLoading: false, error: failure),
      (_) => AuthState(isLoading: false), // Clear user on logout
    );
  }

  /// Returns true when password is updated.
  Future<bool> changePassword({
    required String currentPassword,
    required String newPassword,
  }) async {
    final email = state.user?.email;
    if (email == null || email.isEmpty) return false;

    state = state.copyWith(isLoading: true, error: null);
    final result = await _changePassword(
      ChangePasswordParams(
        email: email,
        currentPassword: currentPassword,
        newPassword: newPassword,
      ),
    );

    var ok = false;
    state = result.fold(
      (failure) {
        ok = false;
        return state.copyWith(isLoading: false, error: failure);
      },
      (_) {
        ok = true;
        return state.copyWith(isLoading: false);
      },
    );

    return ok;
  }
}

final authProvider = StateNotifierProvider<AuthNotifier, AuthState>((ref) {
  return AuthNotifier(
    ref.watch(loginUserUseCaseProvider),
    ref.watch(registerUserUseCaseProvider),
    ref.watch(logoutUserUseCaseProvider),
    ref.watch(changePasswordUseCaseProvider),
  );
});
