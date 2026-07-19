import 'package:flutter/foundation.dart';
import 'package:shared_preferences/shared_preferences.dart';
import '../models/notification_model.dart';
import 'dart:convert';

class NotificationService {
  static final NotificationService _instance = NotificationService._internal();
  factory NotificationService() => _instance;
  NotificationService._internal();

  // ValueNotifier agar UI bisa bereaksi otomatis terhadap perubahan notifikasi
  final ValueNotifier<List<AppNotification>> notifications = ValueNotifier([]);

  String _getKey(String userId) => 'notifications_$userId';

  Future<void> loadNotifications(String userId) async {
    final prefs = await SharedPreferences.getInstance();
    final String? data = prefs.getString(_getKey(userId));
    if (data != null) {
      try {
        final List<dynamic> jsonList = json.decode(data);
        notifications.value = jsonList.map((x) => AppNotification.fromMap(x)).toList();
      } catch (e) {
        debugPrint("Error loading notifications: $e");
        notifications.value = [];
      }
    } else {
      notifications.value = [];
    }
  }

  Future<void> addNotification(String userId, {
    required String title,
    required String message,
    String type = 'system',
  }) async {
    final newNotif = AppNotification(
      id: DateTime.now().millisecondsSinceEpoch.toString(),
      title: title,
      message: message,
      timestamp: DateTime.now(),
      type: type,
    );

    // Tambahkan ke urutan pertama
    final updatedList = [newNotif, ...notifications.value];
    notifications.value = updatedList;

    await _saveToStorage(userId, updatedList);
  }

  Future<void> markAllAsRead(String userId) async {
    bool hasChanges = false;
    final updatedList = notifications.value.map((n) {
      if (!n.isRead) {
        n.isRead = true;
        hasChanges = true;
      }
      return n;
    }).toList();

    if (hasChanges) {
      // Force UI update
      notifications.value = [];
      notifications.value = updatedList;
      await _saveToStorage(userId, updatedList);
    }
  }
  
  int get unreadCount => notifications.value.where((n) => !n.isRead).length;

  Future<void> _saveToStorage(String userId, List<AppNotification> list) async {
    final prefs = await SharedPreferences.getInstance();
    final data = json.encode(list.map((n) => n.toMap()).toList());
    await prefs.setString(_getKey(userId), data);
  }

  Future<void> clearAll(String userId) async {
    notifications.value = [];
    final prefs = await SharedPreferences.getInstance();
    await prefs.remove(_getKey(userId));
  }
}
