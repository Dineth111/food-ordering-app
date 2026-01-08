import 'dart:convert';

import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:shared_preferences/shared_preferences.dart';

class AppNotification {
  final String id;
  final String title;
  final String body;
  final DateTime createdAt;
  final bool isRead;
  final String? payload;

  const AppNotification({
    required this.id,
    required this.title,
    required this.body,
    required this.createdAt,
    required this.isRead,
    this.payload,
  });

  AppNotification copyWith({
    String? id,
    String? title,
    String? body,
    DateTime? createdAt,
    bool? isRead,
    String? payload,
  }) {
    return AppNotification(
      id: id ?? this.id,
      title: title ?? this.title,
      body: body ?? this.body,
      createdAt: createdAt ?? this.createdAt,
      isRead: isRead ?? this.isRead,
      payload: payload ?? this.payload,
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'id': id,
      'title': title,
      'body': body,
      'createdAt': createdAt.toIso8601String(),
      'isRead': isRead,
      'payload': payload,
    };
  }

  factory AppNotification.fromJson(Map<String, dynamic> json) {
    return AppNotification(
      id: (json['id'] ?? '').toString(),
      title: (json['title'] ?? '').toString(),
      body: (json['body'] ?? '').toString(),
      createdAt: DateTime.tryParse((json['createdAt'] ?? '').toString()) ??
          DateTime.now(),
      isRead: (json['isRead'] as bool?) ?? false,
      payload: json['payload']?.toString(),
    );
  }
}

class NotificationsNotifier extends AsyncNotifier<List<AppNotification>> {
  static const _storageKey = 'notifications_v1';

  @override
  Future<List<AppNotification>> build() async {
    final prefs = await SharedPreferences.getInstance();
    final raw = prefs.getString(_storageKey);
    if (raw == null || raw.isEmpty) return const [];

    try {
      final decoded = jsonDecode(raw);
      if (decoded is! List) return const [];
      return decoded
          .whereType<Map>()
          .map((e) => AppNotification.fromJson(e.cast<String, dynamic>()))
          .toList(growable: false);
    } catch (_) {
      return const [];
    }
  }

  int get unreadCount {
    final list = state.valueOrNull;
    if (list == null) return 0;
    return list.where((n) => !n.isRead).length;
  }

  Future<void> addNotification({
    required String title,
    required String body,
    String? payload,
  }) async {
    final current = state.valueOrNull ?? const [];

    final next = <AppNotification>[
      AppNotification(
        id: DateTime.now().millisecondsSinceEpoch.toString(),
        title: title,
        body: body,
        createdAt: DateTime.now(),
        isRead: false,
        payload: payload,
      ),
      ...current,
    ];

    state = AsyncData(next);
    await _persist(next);
  }

  Future<void> markRead(String id) async {
    final current = state.valueOrNull ?? const [];
    final next = current
        .map((n) => n.id == id ? n.copyWith(isRead: true) : n)
        .toList(growable: false);
    state = AsyncData(next);
    await _persist(next);
  }

  Future<void> markAllRead() async {
    final current = state.valueOrNull ?? const [];
    final next = current
        .map((n) => n.isRead ? n : n.copyWith(isRead: true))
        .toList(growable: false);
    state = AsyncData(next);
    await _persist(next);
  }

  Future<void> removeNotification(String id) async {
    final current = state.valueOrNull ?? const [];
    final next =
        current.where((notification) => notification.id != id).toList();
    state = AsyncData(next);
    await _persist(next);
  }

  Future<void> clearAll() async {
    state = const AsyncData([]);
    final prefs = await SharedPreferences.getInstance();
    await prefs.remove(_storageKey);
  }

  Future<void> _persist(List<AppNotification> list) async {
    final prefs = await SharedPreferences.getInstance();
    final raw = jsonEncode(list.map((e) => e.toJson()).toList(growable: false));
    await prefs.setString(_storageKey, raw);
  }
}

final notificationProvider =
    AsyncNotifierProvider<NotificationsNotifier, List<AppNotification>>(
  NotificationsNotifier.new,
);
