import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:shared_preferences/shared_preferences.dart';

class SettingsState {
  final ThemeMode themeMode;
  final String localeCode;
  final bool notificationsEnabled;

  const SettingsState({
    required this.themeMode,
    required this.localeCode,
    required this.notificationsEnabled,
  });

  SettingsState copyWith({
    ThemeMode? themeMode,
    String? localeCode,
    bool? notificationsEnabled,
  }) {
    return SettingsState(
      themeMode: themeMode ?? this.themeMode,
      localeCode: localeCode ?? this.localeCode,
      notificationsEnabled: notificationsEnabled ?? this.notificationsEnabled,
    );
  }
}

class SettingsNotifier extends AsyncNotifier<SettingsState> {
  static const _themeKey = 'settings_theme_mode';
  static const _localeKey = 'settings_locale_code';
  static const _notifKey = 'settings_notifications_enabled';

  @override
  Future<SettingsState> build() async {
    final prefs = await SharedPreferences.getInstance();

    final themeRaw = prefs.getString(_themeKey);
    final themeMode = switch (themeRaw) {
      'dark' => ThemeMode.dark,
      'light' => ThemeMode.light,
      'system' => ThemeMode.system,
      _ => ThemeMode.light,
    };

    final localeCode = prefs.getString(_localeKey) ?? 'en';
    final notificationsEnabled = prefs.getBool(_notifKey) ?? true;

    return SettingsState(
      themeMode: themeMode,
      localeCode: localeCode,
      notificationsEnabled: notificationsEnabled,
    );
  }

  Future<void> setThemeMode(ThemeMode mode) async {
    final previous = state.valueOrNull;
    if (previous == null) return;

    state = AsyncData(previous.copyWith(themeMode: mode));

    final prefs = await SharedPreferences.getInstance();
    final raw = switch (mode) {
      ThemeMode.dark => 'dark',
      ThemeMode.light => 'light',
      ThemeMode.system => 'system',
    };
    await prefs.setString(_themeKey, raw);
  }

  Future<void> setLocaleCode(String code) async {
    final previous = state.valueOrNull;
    if (previous == null) return;

    state = AsyncData(previous.copyWith(localeCode: code));

    final prefs = await SharedPreferences.getInstance();
    await prefs.setString(_localeKey, code);
  }

  Future<void> setNotificationsEnabled(bool enabled) async {
    final previous = state.valueOrNull;
    if (previous == null) return;

    state = AsyncData(previous.copyWith(notificationsEnabled: enabled));

    final prefs = await SharedPreferences.getInstance();
    await prefs.setBool(_notifKey, enabled);
  }
}

final settingsProvider = AsyncNotifierProvider<SettingsNotifier, SettingsState>(
    SettingsNotifier.new);
