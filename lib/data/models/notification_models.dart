import 'package:intl/intl.dart';

class NotificationResponse {
  final int count;
  final String? next;
  final String? previous;
  final List<NotificationApiItem> results;

  NotificationResponse({
    required this.count,
    this.next,
    this.previous,
    required this.results,
  });

  factory NotificationResponse.fromJson(Map<String, dynamic> json) {
    return NotificationResponse(
      count: json['count'] ?? 0,
      next: json['next'],
      previous: json['previous'],
      results: (json['results'] as List<dynamic>?)
              ?.map((item) => NotificationApiItem.fromJson(item))
              .toList() ??
          [],
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'count': count,
      'next': next,
      'previous': previous,
      'results': results.map((item) => item.toJson()).toList(),
    };
  }
}

class NotificationApiItem {
  final int id;
  final String title;
  final String message;
  final String segment;
  final String? image;
  final String? imageUrl;
  final Map<String, dynamic>? additionalData;
  final String createdAt;

  NotificationApiItem({
    required this.id,
    required this.title,
    required this.message,
    required this.segment,
    this.image,
    this.imageUrl,
    this.additionalData,
    required this.createdAt,
  });

  factory NotificationApiItem.fromJson(Map<String, dynamic> json) {
    return NotificationApiItem(
      id: json['id'] ?? 0,
      title: json['title'] ?? '',
      message: json['message'] ?? '',
      segment: json['segment'] ?? '',
      image: json['image'],
      imageUrl: json['image_url'],
      additionalData: json['additionalData'] as Map<String, dynamic>?,
      createdAt: json['created_at'] ?? '',
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'id': id,
      'title': title,
      'message': message,
      'segment': segment,
      'image': image,
      'image_url': imageUrl,
      'additionalData': additionalData,
      'created_at': createdAt,
    };
  }

  String get formattedTime {
    try {
      final DateTime parsedDate = DateTime.parse(createdAt);
      final DateTime now = DateTime.now();
      final Duration difference = now.difference(parsedDate);

      if (difference.inMinutes < 1) {
        return 'now';
      } else if (difference.inHours < 1) {
        return '${difference.inMinutes}m ago';
      } else if (difference.inDays < 1) {
        return '${difference.inHours}h ago';
      } else if (difference.inDays < 7) {
        return '${difference.inDays}d ago';
      } else {
        return DateFormat('MMM dd, yyyy').format(parsedDate);
      }
    } catch (e) {
      return 'now';
    }
  }

  String? get navigationScreen {
    return additionalData?['screen'] as String?;
  }
}