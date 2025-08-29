import 'package:get/get.dart';
import '../../data/models/notification_models.dart';

class NotificationItem {
  final String id;
  final String title;
  final String message;
  final String time;
  final bool isRead;
  final NotificationType type;
  final bool isExpanded;
  final String? actionData;
  final String? imageUrl;
  final Map<String, dynamic>? additionalData;
  final String segment;

  NotificationItem({
    required this.id,
    required this.title,
    required this.message,
    required this.time,
    this.isRead = false,
    this.type = NotificationType.notification,
    this.isExpanded = false,
    this.actionData,
    this.imageUrl,
    this.additionalData,
    this.segment = 'All',
  });

  NotificationItem copyWith({
    String? id,
    String? title,
    String? message,
    String? time,
    bool? isRead,
    NotificationType? type,
    bool? isExpanded,
    String? actionData,
    String? imageUrl,
    Map<String, dynamic>? additionalData,
    String? segment,
  }) {
    return NotificationItem(
      id: id ?? this.id,
      title: title ?? this.title,
      message: message ?? this.message,
      time: time ?? this.time,
      isRead: isRead ?? this.isRead,
      type: type ?? this.type,
      isExpanded: isExpanded ?? this.isExpanded,
      actionData: actionData ?? this.actionData,
      imageUrl: imageUrl ?? this.imageUrl,
      additionalData: additionalData ?? this.additionalData,
      segment: segment ?? this.segment,
    );
  }

  factory NotificationItem.fromApiItem(NotificationApiItem apiItem) {
    return NotificationItem(
      id: apiItem.id.toString(),
      title: apiItem.title,
      message: apiItem.message,
      time: apiItem.formattedTime,
      isRead: false,
      type: NotificationType.notification,
      isExpanded: false,
      imageUrl: apiItem.imageUrl ?? apiItem.image,
      additionalData: apiItem.additionalData,
      segment: apiItem.segment,
    );
  }

  String? get navigationScreen {
    return additionalData?['screen'] as String?;
  }
}

enum NotificationType { notification, service, group, profile }

class NotificationsState {
  final RxList<NotificationItem> notifications = <NotificationItem>[].obs;
  final RxBool isLoading = false.obs;
  final RxString errorMessage = ''.obs;
}