import 'dart:convert';
import 'package:flutter/foundation.dart';

/// Utility class for parsing JSON in background isolates to prevent main thread blocking
class JsonParserUtils {
  /// Parse JSON string in a background isolate to avoid blocking the main thread
  /// This is especially important for large JSON responses that can cause frame drops
  static Future<dynamic> parseJsonAsync(String jsonString) async {
    if (jsonString.isEmpty) {
      return null;
    }

    // For small JSON strings (< 1KB), parse on main thread to avoid isolate overhead
    if (jsonString.length < 1024) {
      return json.decode(jsonString);
    }

    // For larger JSON strings, use isolate to prevent main thread blocking
    return await compute(_parseJsonInIsolate, jsonString);
  }

  /// Parse JSON map in a background isolate
  static Future<Map<String, dynamic>> parseJsonMapAsync(String jsonString) async {
    final result = await parseJsonAsync(jsonString);
    if (result is Map<String, dynamic>) {
      return result;
    }
    throw FormatException('JSON is not a valid Map<String, dynamic>');
  }

  /// Parse JSON list in a background isolate
  static Future<List<dynamic>> parseJsonListAsync(String jsonString) async {
    final result = await parseJsonAsync(jsonString);
    if (result is List<dynamic>) {
      return result;
    }
    throw FormatException('JSON is not a valid List<dynamic>');
  }

  /// Encode object to JSON string in a background isolate
  static Future<String> encodeJsonAsync(dynamic object) async {
    // For simple objects, encode on main thread
    if (object == null || 
        object is String || 
        object is num || 
        object is bool) {
      return json.encode(object);
    }

    // For complex objects, use isolate
    return await compute(_encodeJsonInIsolate, object);
  }

  /// Private isolate function for JSON parsing
  static dynamic _parseJsonInIsolate(String jsonString) {
    return json.decode(jsonString);
  }

  /// Private isolate function for JSON encoding
  static String _encodeJsonInIsolate(dynamic object) {
    return json.encode(object);
  }
}