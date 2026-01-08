import 'package:food_ordering_app/core/errors/exceptions.dart';
import 'package:food_ordering_app/data/datasources/user_local_datasource.dart';
import 'package:food_ordering_app/data/models/user_model.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'dart:convert';

class UserLocalDataSourceImpl implements UserLocalDataSource {
  UserModel _currentUser =
      UserModel(id: '1', email: 'test@example.com', name: 'John Doe');

  static String _keyForUser(String userId) => 'user_profile_$userId';

  // Simulate a delay for local data operations
  Future<void> _mockLocalCall() async {
    await Future.delayed(const Duration(milliseconds: 200));
  }

  @override
  Future<UserModel> getUserProfile(String userId) async {
    await _mockLocalCall();

    final prefs = await SharedPreferences.getInstance();
    final jsonString = prefs.getString(_keyForUser(userId));
    if (jsonString != null) {
      try {
        final jsonMap = jsonDecode(jsonString) as Map<String, dynamic>;
        final user = UserModel.fromJson(jsonMap);
        _currentUser = user;
        return user;
      } catch (_) {
        // Fall through to in-memory value.
      }
    }

    if (_currentUser.id == userId) return _currentUser;
    throw CacheException(); // User not found locally
  }

  @override
  Future<UserModel> updateUserProfile(UserModel user) async {
    await _mockLocalCall();
    _currentUser = user;

    final prefs = await SharedPreferences.getInstance();
    await prefs.setString(_keyForUser(user.id), jsonEncode(user.toJson()));

    return _currentUser;
  }
}
