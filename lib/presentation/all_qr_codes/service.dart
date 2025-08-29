// Add this method to your NetworkApiServices class
import 'dart:async';
import 'dart:convert';
import 'dart:io';
import 'package:flutter/foundation.dart';
import 'package:http/http.dart' as http;

class ApiService{
/// DELETE API method
Future<dynamic> deleteApi(String url, String token) async {
  dynamic responseJson;

  try {
    final headers = {
      'Content-Type': 'application/json',
      'Authorization': 'Bearer $token',
      // Add CSRF token if required by your API
    };

    debugPrint('DELETE Request URL: $url'); // Debug log

    final response = await http.delete(
      Uri.parse(url),
      headers: headers
    ).timeout(
      const Duration(seconds: 30),
      onTimeout: () => throw TimeoutException('Request timeout', Duration(seconds: 30)),
    );

    debugPrint('DELETE Response Status: ${response.statusCode}'); // Debug log
    debugPrint('DELETE Response Body: ${response.body}'); // Debug log

    responseJson = _handleResponse(response);

  } on SocketException {
    throw Exception('No Internet Connection');
  } on TimeoutException {
    throw Exception('Request Timeout');
  } on FormatException {
    throw Exception('Invalid Response Format');
  } catch (e) {
    debugPrint('DELETE API Error: $e');
    rethrow;
  }

  return responseJson;
}

/// Handle HTTP response for all methods
dynamic _handleResponse(http.Response response) {
  switch (response.statusCode) {
    case 200:
    case 201:
    case 204: // No Content - common for successful DELETE operations
      if (response.body.isEmpty) {
        return {'success': true}; // Return success for empty responses
      }
      return json.decode(response.body);

    case 400:
      throw Exception('Bad Request: ${response.body}');

    case 401:
      throw Exception('Unauthorized: Invalid token or session expired');

    case 403:
      throw Exception('Forbidden: You don\'t have permission to perform this action');

    case 404:
      throw Exception('Not Found: The requested resource was not found');

    case 422:
      throw Exception('Validation Error: ${response.body}');

    case 500:
      throw Exception('Internal Server Error: Please try again later');

    default:
      throw Exception('HTTP ${response.statusCode}: ${response.reasonPhrase}');
  }
}

}
