import 'package:food_ordering_app/data/models/user_model.dart';
import 'package:food_ordering_app/core/errors/exceptions.dart';

abstract class AuthRemoteDataSource {
  /// Throws a [ServerException] for all error codes.
  Future<UserModel> login(String email, String password);
  Future<UserModel> register(String name, String email, String password);
  Future<void> logout();

  /// Throws a [ServerException] when current password is invalid.
  Future<void> changePassword({
    required String email,
    required String currentPassword,
    required String newPassword,
  });
}

