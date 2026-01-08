import 'package:food_ordering_app/data/models/user_model.dart';
import 'package:food_ordering_app/core/errors/exceptions.dart';

abstract class UserLocalDataSource {
  /// Throws a [CacheException] for all error codes.
  Future<UserModel> getUserProfile(String userId);
  Future<UserModel> updateUserProfile(UserModel user);
}

