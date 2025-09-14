import 'package:flutter/material.dart';
import 'package:fluttertoast/fluttertoast.dart';
import 'package:synq/core/theme/colors/app_colors.dart';

import '../../shared/models/models.dart';

enum NotificationType {
  info,
  success,
  warning,
  error,
}

class NotificationService {
  static NotificationService? _instance;
  static NotificationService get instance =>
      _instance ??= NotificationService._internal();

  NotificationService._internal();

  // Show toast notification
  Future<void> showToast({
    required String message,
    NotificationType type = NotificationType.info,
    Toast length = Toast.LENGTH_SHORT,
    Brightness? brightness,
  }) async {
    Color backgroundColor;
    Color textColor = Colors.white;
    final isDark = brightness == Brightness.dark;

    switch (type) {
      case NotificationType.info:
        backgroundColor = (isDark ? AppColors.darkPrimary : AppColors.lightPrimary).withOpacity(0.8);
        break;
      case NotificationType.success:
        backgroundColor = AppColors.success;
        break;
      case NotificationType.warning:
        backgroundColor = AppColors.secondary.withOpacity(0.8);
        break;
      case NotificationType.error:
        backgroundColor = AppColors.error;
        break;
    }

    await Fluttertoast.showToast(
      msg: message,
      toastLength: length,
      gravity: ToastGravity.BOTTOM,
      backgroundColor: backgroundColor,
      textColor: textColor,
      fontSize: 16.0,
    );
  }

  // Convenience methods
  Future<void> showInfo(String message) async {
    await showToast(message: message, type: NotificationType.info);
  }

  Future<void> showSuccess(String message) async {
    await showToast(message: message, type: NotificationType.success);
  }

  Future<void> showWarning(String message) async {
    await showToast(message: message, type: NotificationType.warning);
  }

  Future<void> showError(String message) async {
    await showToast(
        message: message,
        type: NotificationType.error,
        length: Toast.LENGTH_LONG);
  }

  // Handle API response messages
  Future<void> showApiResponse(ApiResponse response) async {
    if (response.success) {
      await showSuccess(response.message);
    } else {
      await showError(response.message);
    }
  }

  // Future: Local push notifications
  // When flutter_local_notifications is working, add methods like:

  /*
  Future<void> initializeLocalNotifications() async {
    const AndroidInitializationSettings initializationSettingsAndroid =
        AndroidInitializationSettings('@mipmap/ic_launcher');
    
    const DarwinInitializationSettings initializationSettingsIOS =
        DarwinInitializationSettings();
    
    const InitializationSettings initializationSettings =
        InitializationSettings(
      android: initializationSettingsAndroid,
      iOS: initializationSettingsIOS,
    );
    
    await flutterLocalNotificationsPlugin.initialize(initializationSettings);
  }

  Future<void> showLocalNotification({
    required String title,
    required String body,
    String? payload,
  }) async {
    const AndroidNotificationDetails androidPlatformChannelSpecifics =
        AndroidNotificationDetails(
      'chat_channel',
      'Chat Notifications',
      channelDescription: 'Notifications for new chat messages',
      importance: Importance.high,
      priority: Priority.high,
      showWhen: false,
    );
    
    const DarwinNotificationDetails iosPlatformChannelSpecifics =
        DarwinNotificationDetails();
    
    const NotificationDetails platformChannelSpecifics = NotificationDetails(
      android: androidPlatformChannelSpecifics,
      iOS: iosPlatformChannelSpecifics,
    );
    
    await flutterLocalNotificationsPlugin.show(
      DateTime.now().millisecondsSinceEpoch.remainder(100000),
      title,
      body,
      platformChannelSpecifics,
      payload: payload,
    );
  }

  Future<void> showMessageNotification(Message message) async {
    await showLocalNotification(
      title: 'New message from ${message.fromUserName}',
      body: message.content,
      payload: jsonEncode({
        'type': 'message',
        'conversationId': message.conversationId,
        'messageId': message.id,
      }),
    );
  }

  Future<void> showFriendRequestNotification(FriendRequest request) async {
    await showLocalNotification(
      title: 'Friend Request',
      body: '${request.fromUserName} wants to be your friend',
      payload: jsonEncode({
        'type': 'friend_request',
        'requestId': request.id,
      }),
    );
  }
  */

  // Cancel all notifications
  Future<void> cancelAllNotifications() async {
    // When local notifications are available:
    // await flutterLocalNotificationsPlugin.cancelAll();

    // For now, just cancel any active toasts
    await Fluttertoast.cancel();
  }
}
