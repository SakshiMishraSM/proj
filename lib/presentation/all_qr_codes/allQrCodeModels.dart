// lib/presentation/all_qr_codes/allQrCodeModels.dart

import 'package:flutter/foundation.dart';

class QrCodeListResponse {
  final int count;
  final String? next;
  final String? previous;
  final List<QrCodeItem> results;

  QrCodeListResponse({
    required this.count,
    this.next,
    this.previous,
    required this.results,
  });

  factory QrCodeListResponse.fromJson(Map<String, dynamic> json) {
    try {
      return QrCodeListResponse(
        count: json['count'] ?? 0,
        next: json['next']?.toString(),
        previous: json['previous']?.toString(),
        results: (json['results'] as List<dynamic>?)
            ?.map((item) => QrCodeItem.fromJson(item as Map<String, dynamic>))
            .toList() ??
            [],
      );
    } catch (e) {
      debugPrint('Error parsing QrCodeListResponse: $e');
      debugPrint('JSON data: $json');
      rethrow;
    }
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

class QrCodeItem {
  final int id;
  final String upiId;
  final int user;
  final String hostName;
  final String eventName;
  final String eventDate;
  final String venue;
  final String? amount;
  final String qrCode;
  final String venueMapLink; // Default value


  QrCodeItem({
    required this.id,
    required this.upiId,
    required this.user,
    required this.hostName,
    required this.eventName,
    required this.eventDate,
    required this.venue,
    this.amount,
    required this.qrCode,
    required this.venueMapLink,
  });

  factory QrCodeItem.fromJson(Map<String, dynamic> json) {
    try {
      return QrCodeItem(
        id: json['id'] is int ? json['id'] : int.tryParse(json['id'].toString()) ?? 0,
        upiId: json['upi_id']?.toString() ?? '',
        user: json['user'] is int ? json['user'] : int.tryParse(json['user'].toString()) ?? 0,
        hostName: json['host_name']?.toString() ?? '',
        eventName: json['event_name']?.toString() ?? '',
        eventDate: json['event_date']?.toString() ?? '',
        venue: json['venue']?.toString() ?? '',
        amount: json['amount']?.toString(),
        qrCode: json['qr_code']?.toString() ?? '',
        venueMapLink: json['venue_map_link']?.toString() ?? '', // Default value
      );
    } catch (e) {
      debugPrint('Error parsing QrCodeItem: $e');
      debugPrint('JSON data: $json');
      rethrow;
    }
  }

  Map<String, dynamic> toJson() {
    return {
      'id': id,
      'upi_id': upiId,
      'user': user,
      'host_name': hostName,
      'event_name': eventName,
      'event_date': eventDate,
      'venue': venue,
      'amount': amount,
      'qr_code': qrCode,
      'venue_map_link': venueMapLink, // Include venue map link
    };
  }

  // Convert to the format expected by QR detail screen
  Map<String, dynamic> toDetailMap() {
    return {
      'id': id,
      'upiId': upiId,
      'hostName': hostName,
      'eventName': eventName,
      'eventDate': eventDate,
      'venue': venue,
      'amount': amount,
      'qrCodeUrl': qrCode,
      'venueMapLink': venueMapLink, // Include venue map link
    };
  }
}