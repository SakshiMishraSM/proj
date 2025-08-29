import 'dart:async';
import 'dart:convert';
import 'dart:io';
import 'package:flutter/foundation.dart';
import 'package:flutter/material.dart';
import 'package:http/http.dart' as http;
import '../../core/errors/failures.dart';
import '../../core/errors/exceptions.dart';
import '../../core/network/network_info.dart';
import '../../core/utils/logger_service.dart';
import '../../core/utils/session_handler.dart';
import '../../core/utils/json_parser_utils.dart';
import 'package:get/get.dart';

abstract class BaseApiServices {
  Future<dynamic> getApi(String url, {String? token});  // Make token optional
  Future<dynamic> postApi(dynamic data, String url, String token);
  Future<dynamic> postApiEncoded(dynamic data, String url, String token);
  Future<dynamic> postApiMultipart(
      String url, Map<String, dynamic> data, String token);
}

class NetworkApiServices extends BaseApiServices {
  final int defaultTimeout = 30;
  final int maxRetries = 3;
  final LoggerService logger = LoggerService();
  
  // Get NetworkInfo instance from GetX
  NetworkInfoI get _networkInfo => Get.find<NetworkInfo>();

  // Helper method to check network connectivity before API calls
  Future<void> _checkNetworkConnectivity() async {
    final isConnected = await _networkInfo.isConnected();
    if (!isConnected) {
      logger.logError('Network', 'No internet connection available');
      throw InternetException('No internet connection available');
    }
  }

  // Helper method to handle API responses with async JSON parsing to prevent main thread blocking
  Future<dynamic> _handleResponse(http.Response response, BuildContext? context) async {
    final requestMethod = response.request?.method ?? 'UNKNOWN';
    final requestUrl = response.request?.url.toString() ?? 'UNKNOWN';

    if (response.statusCode == 200 || response.statusCode == 201) {
      // Parse JSON in background isolate to prevent main thread blocking
      var responseJson = await JsonParserUtils.parseJsonAsync(response.body);

      // Log successful response
      logger.logResponse(
          requestMethod, requestUrl, response.statusCode, responseJson);

      if (kDebugMode) {
        debugPrint("Raw API Response: $responseJson");
      }
      return responseJson;
    } else if (response.statusCode == 401) {
      // Log unauthorized response
      logger.logResponse(
          requestMethod, requestUrl, response.statusCode, response.body);

      // Show session expiration dialog if context is available
      if (context != null) {
        SessionHandler.handleSessionExpired(context);
      }

      // Throw authentication failure directly as it needs special handling
      throw AuthFailure(
        message: 'Authentication failed. Please login again.',
        code: '401',
        error: response.body,
      );
    } else {
      // Log error response
      logger.logResponse(
          requestMethod, requestUrl, response.statusCode, response.body);

      // Throw appropriate exception based on status code
      if (response.statusCode >= 500) {
        throw ServerInterErrorException('Server error: ${response.statusCode}');
      } else if (response.statusCode >= 400) {
        throw InvalidRequestException('Client error: ${response.statusCode}');
      } else {
        throw FetchDataException('Request failed: ${response.statusCode}');
      }
    }
  }

  // Helper method to handle exceptions and convert to appropriate failures
  Never _handleException(dynamic e) {
    logger.logError('API Request', e);

    if (kDebugMode) {
      debugPrint('API Error: $e');
    }

    if (e is Failure) {
      throw e; // If it's already a Failure, rethrow it
    }

    // Handle custom exceptions first
    if (e is InternetException) {
      throw NetworkFailure(
        message: 'No Internet connection. Please check your network.',
        error: e,
      );
    } else if (e is RequestTimeoutException) {
      throw NetworkFailure(
        message: 'Request timed out. Please try again.',
        error: e,
      );
    } else if (e is ServerInterErrorException) {
      throw ServerFailure(
        message: 'Server is currently down. Please try again later.',
        error: e,
      );
    } else if (e is InvalidRequestException) {
      throw ApiFailure(
        message: 'Invalid request. Please check your input.',
        error: e,
      );
    } else if (e is FetchDataException) {
      throw ApiFailure(
        message: 'Unable to fetch data from server.',
        error: e,
      );
    }

    // Handle built-in exceptions
    if (e is SocketException) {
      throw InternetException('No Internet connection');
    } else if (e is TimeoutException) {
      throw RequestTimeoutException('Request timed out');
    } else if (e is FormatException) {
      throw ApiFailure(
        message: 'Invalid response format',
        error: e,
      );
    } else if (e is HttpException) {
      throw ServerInterErrorException(e.message);
    } else {
      throw ServerFailure(
        message: 'An unexpected error occurred. Please try again.',
        error: e,
      );
    }
  }

  @override
  Future<dynamic> getApi(String url, {String? token, BuildContext? context}) async {
    // Check network connectivity before making the request
    await _checkNetworkConnectivity();
    
    if (kDebugMode) {
      debugPrint('GET Request URL: $url');
    }
    debugPrint("token $token");

    final Map<String, String> headers = {
      "Content-Type": "application/json",
      "Accept": "application/json",
    };

    // Add Authorization header only if token is provided
    if (token != null && token.isNotEmpty && token != "") {
      headers["Authorization"] = "Bearer $token";
    }

    logger.logRequest('GET', url, headers: headers);

    try {
      final response = await http
          .get(
        Uri.parse(url),
        headers: headers,
      )
          .timeout(const Duration(seconds: 10));

      return await _handleResponse(response, context);
    } catch (e) {
      _handleException(e);
    }
  }

  @override
  Future<dynamic> postApi(dynamic data, String url, String token,
      {BuildContext? context}) async {
    // Check network connectivity before making the request
    await _checkNetworkConnectivity();
    
    if (kDebugMode) {
      debugPrint('POST Request URL: $url');
      debugPrint('POST Request Data: ${jsonEncode(data)}');
    }

    final Map<String, String> headers = {
      "Content-Type": "application/json",
      "Accept": "application/json",
      "Authorization": "Bearer $token",
    };

    final jsonData = jsonEncode(data);
    logger.logRequest('POST', url, headers: headers, body: jsonData);

    try {
      final response = await http
          .post(
            Uri.parse(url),
            headers: headers,
            body: jsonData,
          )
          .timeout(const Duration(seconds: 10));

      return await _handleResponse(response, context);
    } catch (e) {
      _handleException(e);
    }
  }

  @override
  Future<dynamic> postApiEncoded(dynamic data, String url, String token,
      {BuildContext? context}) async {
    // Check network connectivity before making the request
    await _checkNetworkConnectivity();
    
    if (kDebugMode) {
      debugPrint('POST Encoded Request URL: $url');
      debugPrint('POST Encoded Request Data: $data');
    }

    final Map<String, String> headers = {
      "Content-Type": "application/x-www-form-urlencoded",
      "Accept": "application/json",
      "Authorization": "Bearer $token",
    };

    logger.logRequest('POST Encoded', url, headers: headers, body: data);

    try {
      final response = await http
          .post(
            Uri.parse(url),
            headers: headers,
            body: data,
          )
          .timeout(const Duration(seconds: 10));

      return await _handleResponse(response, context);
    } catch (e) {
      _handleException(e);
    }
  }

  @override
  Future<dynamic> postApiMultipart(
      String url, Map<String, dynamic> data, String token,
      {BuildContext? context}) async {
    // Check network connectivity before making the request
    await _checkNetworkConnectivity();
    
    logger.logRequest('POST Multipart', url, body: 'Multipart form data');

    try {
      var request = http.MultipartRequest('POST', Uri.parse(url));

      request.headers.addAll({
        'Authorization': 'Bearer $token',
        'Accept': 'application/json',
      });

      // Add fields and files to request
      await Future.forEach(data.entries,
          (MapEntry<String, dynamic> entry) async {
        if (entry.value is File) {
          var file = entry.value as File;
          if (await file.exists()) {
            request.files
                .add(await http.MultipartFile.fromPath(entry.key, file.path));
            logger.d('Added file to request: ${entry.key} -> ${file.path}');
          } else {
            logger.w('Warning: File does not exist: ${file.path}');
          }
        } else if (entry.value is List<File>) {
          for (var file in entry.value) {
            if (await file.exists()) {
              request.files.add(await http.MultipartFile.fromPath(
                  '${entry.key}[]', file.path));
              logger.d(
                  'Added file array to request: ${entry.key}[] -> ${file.path}');
            } else {
              logger.w('Warning: File does not exist: ${file.path}');
            }
          }
        } else {
          request.fields[entry.key] = entry.value.toString();
          logger.d('Added field to request: ${entry.key} -> ${entry.value}');
        }
      });

      var streamedResponse = await request.send();
      var response = await http.Response.fromStream(streamedResponse);

      return await _handleResponse(response, context);
    } catch (e) {
      _handleException(e);
    }
  }

  // In base_api.dart or wherever your NetworkApiServices class is defined

  Future<dynamic> putApi(dynamic data, String url, String token,
      {BuildContext? context}) async {
    // Check network connectivity before making the request
    await _checkNetworkConnectivity();
    
    if (kDebugMode) {
      debugPrint('PUT Request URL: $url');
      debugPrint('PUT Request Data: ${jsonEncode(data)}');
    }

    int retryCount = 0;
    Duration retryDelay = const Duration(seconds: 2);

    while (true) {
      try {
        final response = await http
            .put(
              Uri.parse(url),
              headers: {
                "Content-Type": "application/json",
                "Accept": "application/json",
                "Authorization": (token.isNotEmpty && token != "") ? "Bearer $token" : "",
              },
              body: jsonEncode(data),
            )
            .timeout(Duration(seconds: defaultTimeout));

        return await _handleResponse(response, context);
      } catch (e) {
        retryCount++;
        if (retryCount <= maxRetries &&
            (e is TimeoutException || e is SocketException)) {
          if (kDebugMode) {
            debugPrint(
                'Retrying PUT request ($retryCount/$maxRetries) after $retryDelay: $url');
          }
          await Future.delayed(retryDelay);
          retryDelay *= 2; // Exponential backoff
          continue;
        }
        _handleException(e);
      }
    }
  }

  Future<dynamic> patchApi(dynamic data, String url, String token,
      {BuildContext? context}) async {
    if (kDebugMode) {
      debugPrint('PATCH Request URL: $url');
      debugPrint('PATCH Request Data: ${jsonEncode(data)}');
    }

    int retryCount = 0;
    Duration retryDelay = const Duration(seconds: 2);

    while (true) {
      try {
        final response = await http
            .patch(
              Uri.parse(url),
              headers: {
                "Content-Type": "application/json",
                "Accept": "application/json",
                "Authorization": (token.isNotEmpty && token != "") ? "Bearer $token" : "",
              },
              body: jsonEncode(data),
            )
            .timeout(Duration(seconds: defaultTimeout));

        return await _handleResponse(response, context);
      } catch (e) {
        retryCount++;
        if (retryCount <= maxRetries &&
            (e is TimeoutException || e is SocketException)) {
          if (kDebugMode) {
            debugPrint(
                'Retrying PATCH request ($retryCount/$maxRetries) after $retryDelay: $url');
          }
          await Future.delayed(retryDelay);
          retryDelay *= 2; // Exponential backoff
          continue;
        }
        _handleException(e);
      }
    }
  }

  Future<dynamic> putApiMultipart(
      String url, Map<String, dynamic> data, String token,
      {BuildContext? context}) async {
    if (kDebugMode) {
      debugPrint('PUT Multipart Request URL: $url');
      final printableData = Map<String, dynamic>.from(data);
      printableData.forEach((key, value) {
        if (value is File) {
          printableData[key] = 'File: ${value.path}';
        }
      });
      debugPrint('PUT Multipart Data: $printableData');
    }

    int retryCount = 0;
    Duration retryDelay = const Duration(seconds: 2);

    while (true) {
      try {
        var request = http.MultipartRequest('PUT', Uri.parse(url));

        // Add headers
        request.headers.addAll({
          'Accept': 'application/json',
          'Authorization': (token.isNotEmpty && token != "") ? "Bearer $token" : "",
        });

        // Add fields and files to request
        await Future.forEach(data.entries,
            (MapEntry<String, dynamic> entry) async {
          if (entry.value is File) {
            var file = entry.value as File;
            if (await file.exists()) {
              request.files
                  .add(await http.MultipartFile.fromPath(entry.key, file.path));
            } else {
              if (kDebugMode) {
                debugPrint('Warning: File does not exist: ${file.path}');
              }
            }
          } else if (entry.value is List<File>) {
            for (var file in entry.value) {
              if (await file.exists()) {
                request.files.add(await http.MultipartFile.fromPath(
                    '${entry.key}[]', file.path));
              } else {
                if (kDebugMode) {
                  debugPrint('Warning: File does not exist: ${file.path}');
                }
              }
            }
          } else {
            request.fields[entry.key] = entry.value.toString();
          }
        });

        // Send the request
        var streamedResponse =
            await request.send().timeout(Duration(seconds: defaultTimeout));
        var response = await http.Response.fromStream(streamedResponse);

        return await _handleResponse(response, context);
      } catch (e) {
        retryCount++;
        if (retryCount <= maxRetries &&
            (e is TimeoutException || e is SocketException)) {
          if (kDebugMode) {
            debugPrint(
                'Retrying multipart request ($retryCount/$maxRetries) after $retryDelay: $url');
          }
          await Future.delayed(retryDelay);
          retryDelay *= 2; // Exponential backoff
          continue;
        }
        _handleException(e);
      }
    }
  }


  // Add this helper method to your AllQrCodesLogic class
  Future<dynamic> deleteApi(String url, String token) async {
    try {
      final headers = {
        'accept': '*/*',
        'Authorization': 'Bearer $token',
        'Content-Type': 'application/json',
      };

      final response = await http.delete(
        Uri.parse(url),
        headers: headers,
      );

      if (response.statusCode == 200 || response.statusCode == 204) {
        // Successful deletion
        return {'status': 'success'};
      } else {
        throw Exception('Failed to delete - Status code: ${response.statusCode}');
      }
    } catch (e) {
      throw Exception('Delete API error: $e');
    }
  }


  Future<dynamic> patchApiMultipart(
      String url, Map<String, dynamic> data, String token,
      {BuildContext? context}) async {
    if (kDebugMode) {
      debugPrint('PATCH Multipart Request URL: $url');
      final printableData = Map<String, dynamic>.from(data);
      printableData.forEach((key, value) {
        if (value is File) {
          printableData[key] = 'File: ${value.path}';
        }
      });
      debugPrint('PATCH Multipart Data: $printableData');
    }

    int retryCount = 0;
    Duration retryDelay = const Duration(seconds: 2);

    while (true) {
      try {
        var request = http.MultipartRequest('PATCH', Uri.parse(url));

        // Add headers
        request.headers.addAll({
          'Accept': 'application/json',
          'Authorization': (token.isNotEmpty && token != "") ? "Bearer $token" : "",
        });

        // Add fields and files to request
        await Future.forEach(data.entries,
            (MapEntry<String, dynamic> entry) async {
          if (entry.value is File) {
            var file = entry.value as File;
            if (await file.exists()) {
              request.files
                  .add(await http.MultipartFile.fromPath(entry.key, file.path));
            } else {
              if (kDebugMode) {
                debugPrint('Warning: File does not exist: ${file.path}');
              }
            }
          } else if (entry.value is List<File>) {
            for (var file in entry.value) {
              if (await file.exists()) {
                request.files.add(await http.MultipartFile.fromPath(
                    '${entry.key}[]', file.path));
              } else {
                if (kDebugMode) {
                  debugPrint('Warning: File does not exist: ${file.path}');
                }
              }
            }
          } else {
            request.fields[entry.key] = entry.value.toString();
          }
        });

        // Send the request
        var streamedResponse =
            await request.send().timeout(Duration(seconds: defaultTimeout));
        var response = await http.Response.fromStream(streamedResponse);

        return await _handleResponse(response, context);
      } catch (e) {
        retryCount++;
        if (retryCount <= maxRetries &&
            (e is TimeoutException || e is SocketException)) {
          if (kDebugMode) {
            debugPrint(
                'Retrying multipart request ($retryCount/$maxRetries) after $retryDelay: $url');
          }
          await Future.delayed(retryDelay);
          retryDelay *= 2; // Exponential backoff
          continue;
        }
        _handleException(e);
      }
    }
  }
}
