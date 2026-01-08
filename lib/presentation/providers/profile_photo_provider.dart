import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:shared_preferences/shared_preferences.dart';

class ProfilePhotoNotifier extends AsyncNotifier<String?> {
  static const _key = 'profile_photo_path';

  @override
  Future<String?> build() async {
    final prefs = await SharedPreferences.getInstance();
    return prefs.getString(_key);
  }

  Future<void> setPath(String path) async {
    state = AsyncData(path);
    final prefs = await SharedPreferences.getInstance();
    await prefs.setString(_key, path);
  }

  Future<void> clear() async {
    state = const AsyncData(null);
    final prefs = await SharedPreferences.getInstance();
    await prefs.remove(_key);
  }
}

final profilePhotoProvider =
    AsyncNotifierProvider<ProfilePhotoNotifier, String?>(
  ProfilePhotoNotifier.new,
);
