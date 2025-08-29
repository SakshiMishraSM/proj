// lib/presentation/qr_code_generator/models/qr_code_models.dart

class QrCodeRequest {
  final String upiId;
  final String hostName;
  final String eventName;
  final String eventDate;
  final String venue;
  final double? amount;

  QrCodeRequest({
    required this.upiId,
    required this.hostName,
    required this.eventName,
    required this.eventDate,
    required this.venue,
    this.amount,
  });

  Map<String, dynamic> toJson() {
    return {
      'upi_id': upiId,
      'host_name': hostName,
      'event_name': eventName,
      'event_date': eventDate,
      'venue': venue,
      if (amount != null) 'amount': amount,
    };
  }
}

class QrCodeResponse {
  final String upiId;
  final String user;
  final String hostName;
  final String eventName;
  final String eventDate;
  final String venue;
  final String? amount;
  final String qrCode;

  QrCodeResponse({
    required this.upiId,
    required this.user,
    required this.hostName,
    required this.eventName,
    required this.eventDate,
    required this.venue,
    this.amount,
    required this.qrCode,
  });

  factory QrCodeResponse.fromJson(Map<String, dynamic> json) {
    return QrCodeResponse(
      upiId: json['upi_id'] ?? '',
      user: json['user']?.toString() ?? '',
      hostName: json['host_name'] ?? '',
      eventName: json['event_name'] ?? '',
      eventDate: json['event_date'] ?? '',
      venue: json['venue'] ?? '',
      amount: json['amount']?.toString(),
      qrCode: json['qr_code'] ?? '',
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'upi_id': upiId,
      'user': user,
      'host_name': hostName,
      'event_name': eventName,
      'event_date': eventDate,
      'venue': venue,
      if (amount != null) 'amount': amount,
      'qr_code': qrCode,
    };
  }
}