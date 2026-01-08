import 'package:food_ordering_app/data/datasources/auth_remote_datasource.dart';
import 'package:food_ordering_app/data/models/user_model.dart';
import 'package:food_ordering_app/core/errors/exceptions.dart';
import 'package:shared_preferences/shared_preferences.dart';

class AuthRemoteDataSourceImpl implements AuthRemoteDataSource {
  static String _passwordKey(String email) => 'auth_password_$email';

  // Simulate a delay for network requests
  Future<void> _mockApiCall() async {
    await Future.delayed(const Duration(seconds: 1));
  }

  Future<String> _getStoredPassword(String email) async {
    final prefs = await SharedPreferences.getInstance();
    final stored = prefs.getString(_passwordKey(email));
    if (stored != null && stored.isNotEmpty) return stored;

    // Default for demo user.
    if (email == 'test@example.com') return 'password123';
    return '';
  }

  Future<void> _setStoredPassword(String email, String password) async {
    final prefs = await SharedPreferences.getInstance();
    await prefs.setString(_passwordKey(email), password);
  }

  @override
  Future<UserModel> login(String email, String password) async {
    await _mockApiCall();

    final stored = await _getStoredPassword(email);
    if (stored.isEmpty) {
      throw ServerException();
    }
    if (password != stored) {
      throw ServerException();
    }

    // In this demo, the user id is stable for the default user.
    if (email == 'test@example.com') {
      return UserModel(id: '1', email: email, name: 'Test User');
    }

    // For other users, simulate existing account.
    return UserModel(
      id: email.hashCode.toString(),
      email: email,
      name: 'User',
    );
  }

  @override
  Future<UserModel> register(String name, String email, String password) async {
    await _mockApiCall();
    await _setStoredPassword(email, password);
    return UserModel(
      id: DateTime.now().millisecondsSinceEpoch.toString(),
      email: email,
      name: name,
    );
  }

  @override
  Future<void> logout() async {
    await _mockApiCall();
    // Simulate successful logout
    return;
  }

  @override
  Future<void> changePassword({
    required String email,
    required String currentPassword,
    required String newPassword,
  }) async {
    await _mockApiCall();
    final stored = await _getStoredPassword(email);
    if (stored.isEmpty || stored != currentPassword) {
      throw ServerException();
    }
    await _setStoredPassword(email, newPassword);
  }
}
