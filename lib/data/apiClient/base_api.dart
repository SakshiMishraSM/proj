import 'dart:async';
import 'dart:convert';
import 'dart:io';
import 'package:flutter/foundation.dart';
import 'package:http/http.dart' as http;
import '../../core/errors/failures.dart';
import '../../core/utils/logger_service.dart';

abstract class BaseApiServices {
  Future<dynamic> getApi(String url, String token);
  Future<dynamic> postApi(dynamic data, String url, String token);
  Future<dynamic> postApiEncoded(dynamic data, String url, String token);
  Future<dynamic> postApiMultipart(
      String url, Map<String, dynamic> data, String token);
}

class NetworkApiServices extends BaseApiServices {
  final int defaultTimeout = 30;
  final int maxRetries = 3;
  final LoggerService logger = LoggerService();

  // Helper method to handle API responses
  dynamic _handleResponse(http.Response response) {
    final requestMethod = response.request?.method ?? 'UNKNOWN';
    final requestUrl = response.request?.url.toString() ?? 'UNKNOWN';

    if (response.statusCode == 200 || response.statusCode == 201) {
      var responseJson = json.decode(response.body);

      // Log successful response
      logger.logResponse(
          requestMethod, requestUrl, response.statusCode, responseJson);

      if (kDebugMode) {
        print("Raw API Response: $responseJson");
      }
      return responseJson;
    } else {
      // Log error response
      logger.logResponse(
          requestMethod, requestUrl, response.statusCode, response.body);

      throw ApiFailure(
        message: 'Request failed with status: ${response.statusCode}',
        statusCode: response.statusCode,
        error: response.body,
      );
    }
  }

  // Helper method to handle exceptions and convert to appropriate failures
  Never _handleException(dynamic e) {
    logger.logError('API Request', e);

    if (kDebugMode) {
      print('API Error: $e');
    }

    if (e is Failure) {
      throw e; // If it's already a Failure, rethrow it
    }

    if (e is SocketException) {
      throw NetworkFailure(
        message: 'No Internet connection',
        error: e,
      );
    } else if (e is TimeoutException) {
      throw NetworkFailure(
        message: 'Request timed out',
        error: e,
      );
    } else if (e is FormatException) {
      throw ApiFailure(
        message: 'Invalid response format',
        error: e,
      );
    } else if (e is HttpException) {
      throw ServerFailure(
        message: e.message,
        error: e,
      );
    } else {
      throw ServerFailure(
        message: 'Unexpected error occurred',
        error: e,
      );
    }
  }

  @override
  Future<dynamic> getApi(String url, String token) async {
    if (kDebugMode) {
      print('GET Request URL: $url');
    }

    final Map<String, String> headers = {
      "Content-Type": "application/json",
      "Accept": "application/json",
      "Authorization": "Bearer $token",
    };

    logger.logRequest('GET', url, headers: headers);

    try {
      final response = await http
          .get(
            Uri.parse(url),
            headers: headers,
          )
          .timeout(const Duration(seconds: 10));

      return _handleResponse(response);
    } catch (e) {
      _handleException(e);
    }
  }

  @override
  Future<dynamic> postApi(dynamic data, String url, String token) async {
    if (kDebugMode) {
      print('POST Request URL: $url');
      print('POST Request Data: ${jsonEncode(data)}');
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

      return _handleResponse(response);
    } catch (e) {
      _handleException(e);
    }
  }

  @override
  Future<dynamic> postApiEncoded(dynamic data, String url, String token) async {
    if (kDebugMode) {
      print('POST Encoded Request URL: $url');
      print('POST Encoded Request Data: $data');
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

      return _handleResponse(response);
    } catch (e) {
      _handleException(e);
    }
  }

  @override
  Future<dynamic> postApiMultipart(
      String url, Map<String, dynamic> data, String token) async {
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

      return _handleResponse(response);
    } catch (e) {
      _handleException(e);
    }
  }

  // In base_api.dart or wherever your NetworkApiServices class is defined

  Future<dynamic> putApi(dynamic data, String url, String token) async {
    if (kDebugMode) {
      print('PUT Request URL: $url');
      print('PUT Request Data: ${jsonEncode(data)}');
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
                "Authorization": token.isNotEmpty ? "Bearer $token" : "",
              },
              body: jsonEncode(data),
            )
            .timeout(Duration(seconds: defaultTimeout));

        return _handleResponse(response);
      } catch (e) {
        retryCount++;
        if (retryCount <= maxRetries &&
            (e is TimeoutException || e is SocketException)) {
          if (kDebugMode) {
            print(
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

  Future<dynamic> patchApi(dynamic data, String url, String token) async {
    if (kDebugMode) {
      print('PATCH Request URL: $url');
      print('PATCH Request Data: ${jsonEncode(data)}');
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
                "Authorization": token.isNotEmpty ? "Bearer $token" : "",
              },
              body: jsonEncode(data),
            )
            .timeout(Duration(seconds: defaultTimeout));

        return _handleResponse(response);
      } catch (e) {
        retryCount++;
        if (retryCount <= maxRetries &&
            (e is TimeoutException || e is SocketException)) {
          if (kDebugMode) {
            print(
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
      String url, Map<String, dynamic> data, String token) async {
    if (kDebugMode) {
      print('PUT Multipart Request URL: $url');
      final printableData = Map<String, dynamic>.from(data);
      printableData.forEach((key, value) {
        if (value is File) {
          printableData[key] = 'File: ${value.path}';
        }
      });
      print('PUT Multipart Data: $printableData');
    }

    int retryCount = 0;
    Duration retryDelay = const Duration(seconds: 2);

    while (true) {
      try {
        var request = http.MultipartRequest('PUT', Uri.parse(url));

        // Add headers
        request.headers.addAll({
          'Accept': 'application/json',
          'Authorization': token.isNotEmpty ? "Bearer $token" : "",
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
                print('Warning: File does not exist: ${file.path}');
              }
            }
          } else if (entry.value is List<File>) {
            for (var file in entry.value) {
              if (await file.exists()) {
                request.files.add(await http.MultipartFile.fromPath(
                    '${entry.key}[]', file.path));
              } else {
                if (kDebugMode) {
                  print('Warning: File does not exist: ${file.path}');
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

        return _handleResponse(response);
      } catch (e) {
        retryCount++;
        if (retryCount <= maxRetries &&
            (e is TimeoutException || e is SocketException)) {
          if (kDebugMode) {
            print(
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

  Future<dynamic> patchApiMultipart(
      String url, Map<String, dynamic> data, String token) async {
    if (kDebugMode) {
      print('PATCH Multipart Request URL: $url');
      final printableData = Map<String, dynamic>.from(data);
      printableData.forEach((key, value) {
        if (value is File) {
          printableData[key] = 'File: ${value.path}';
        }
      });
      print('PATCH Multipart Data: $printableData');
    }

    int retryCount = 0;
    Duration retryDelay = const Duration(seconds: 2);

    while (true) {
      try {
        var request = http.MultipartRequest('PATCH', Uri.parse(url));

        // Add headers
        request.headers.addAll({
          'Accept': 'application/json',
          'Authorization': token.isNotEmpty ? "Bearer $token" : "",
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
                print('Warning: File does not exist: ${file.path}');
              }
            }
          } else if (entry.value is List<File>) {
            for (var file in entry.value) {
              if (await file.exists()) {
                request.files.add(await http.MultipartFile.fromPath(
                    '${entry.key}[]', file.path));
              } else {
                if (kDebugMode) {
                  print('Warning: File does not exist: ${file.path}');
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

        return _handleResponse(response);
      } catch (e) {
        retryCount++;
        if (retryCount <= maxRetries &&
            (e is TimeoutException || e is SocketException)) {
          if (kDebugMode) {
            print(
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

// import 'dart:async';
// import 'dart:convert';
// import 'dart:io';
// import 'package:flutter/foundation.dart';
// import 'package:http/http.dart' as http;
// import '../../core/errors/failures.dart';
//
// abstract class BaseApiServices {
//   Future<dynamic> getApi(String url, String token);
//   Future<dynamic> postApi(dynamic data, String url, String token);
//   Future<dynamic> postApiEncoded(dynamic data, String url, String token);
//   Future<dynamic> postApiMultipart(
//       String url, Map<String, dynamic> data, String token);
// }
//
// class NetworkApiServices {
//   final int defaultTimeout = 30;
//   final int maxRetries = 3;
//
//   // Helper method to handle API responses
//   dynamic _handleResponse(http.Response response) {
//     if (response.statusCode == 200 || response.statusCode == 201) {
//       var responseJson = json.decode(response.body);
//       if (kDebugMode) {
//         print("Raw API Response: $responseJson");
//       }
//       return responseJson;
//     } else {
//       throw ApiFailure(
//         message: 'Request failed with status: ${response.statusCode}',
//         statusCode: response.statusCode,
//         error: response.body,
//       );
//     }
//   }
//
//   // Helper method to handle exceptions and convert to appropriate failures
//   Never _handleException(dynamic e, String url) {
//     if (kDebugMode) {
//       print('API Error for $url: $e');
//     }
//
//     if (e is Failure) {
//       throw e; // If it's already a Failure, rethrow it
//     }
//
//     if (e is SocketException) {
//       throw NetworkFailure(
//         message: 'No Internet connection or server unreachable: ${e.message}',
//         error: e,
//       );
//     } else if (e is TimeoutException) {
//       throw NetworkFailure(
//         message: 'Request timed out after $defaultTimeout seconds',
//         error: e,
//       );
//     } else if (e is FormatException) {
//       throw ApiFailure(
//         message: 'Invalid response format: ${e.message}',
//         error: e,
//       );
//     } else if (e is HttpException) {
//       throw ServerFailure(
//         message: e.message,
//         error: e,
//       );
//     } else {
//       throw ServerFailure(
//         message: 'Unexpected error occurred: $e',
//         error: e,
//       );
//     }
//   }
//
//   Future<dynamic> getApi(String url, String token) async {
//     if (kDebugMode) {
//       print('GET Request URL: $url');
//     }
//
//     int retryCount = 0;
//     Duration retryDelay = const Duration(seconds: 2);
//
//     while (true) {
//       try {
//         final response = await http.get(
//           Uri.parse(url),
//           headers: {
//             "Content-Type": "application/json",
//             "Accept": "application/json",
//             "Authorization": token.isNotEmpty ? "Bearer $token" : "",
//           },
//         ).timeout(Duration(seconds: defaultTimeout));
//
//         return _handleResponse(response);
//       } catch (e) {
//         retryCount++;
//         if (retryCount <= maxRetries && (e is TimeoutException || e is SocketException)) {
//           if (kDebugMode) {
//             print('Retrying GET request ($retryCount/$maxRetries) after $retryDelay: $url');
//           }
//           await Future.delayed(retryDelay);
//           retryDelay *= 2; // Exponential backoff
//           continue;
//         }
//         _handleException(e, url);
//       }
//     }
//   }
//
//   Future<dynamic> postApi(dynamic data, String url, String token) async {
//     if (kDebugMode) {
//       print('POST Request URL: $url');
//       print('POST Request Data: ${jsonEncode(data)}');
//     }
//
//     int retryCount = 0;
//     Duration retryDelay = const Duration(seconds: 2);
//
//     while (true) {
//       try {
//         final response = await http.post(
//           Uri.parse(url),
//           headers: {
//             "Content-Type": "application/json",
//             "Accept": "application/json",
//             "Authorization": token.isNotEmpty ? "Bearer $token" : "",
//           },
//           body: jsonEncode(data),
//         ).timeout(Duration(seconds: defaultTimeout));
//
//         return _handleResponse(response);
//       } catch (e) {
//         retryCount++;
//         if (retryCount <= maxRetries && (e is TimeoutException || e is SocketException)) {
//           if (kDebugMode) {
//             print('Retrying POST request ($retryCount/$maxRetries) after $retryDelay: $url');
//           }
//           await Future.delayed(retryDelay);
//           retryDelay *= 2; // Exponential backoff
//           continue;
//         }
//         _handleException(e, url);
//       }
//     }
//   }
//
//   Future<dynamic> postApiMultipart(
//       String url, Map<String, dynamic> data, String token) async {
//     if (kDebugMode) {
//       print('POST Multipart Request URL: $url');
//       final printableData = Map<String, dynamic>.from(data);
//       printableData.forEach((key, value) {
//         if (value is File) {
//           printableData[key] = 'File: ${value.path}';
//         }
//       });
//       print('POST Multipart Data: $printableData');
//     }
//
//     int retryCount = 0;
//     Duration retryDelay = const Duration(seconds: 2);
//
//     while (true) {
//       try {
//         var request = http.MultipartRequest('POST', Uri.parse(url));
//
//         // Add headers
//         request.headers.addAll({
//           'Accept': 'application/json',
//           'Authorization': token.isNotEmpty ? "Bearer $token" : "",
//         });
//
//         // Add fields and files to request
//         await Future.forEach(data.entries, (MapEntry<String, dynamic> entry) async {
//           if (entry.value is File) {
//             var file = entry.value as File;
//             if (await file.exists()) {
//               request.files.add(await http.MultipartFile.fromPath(entry.key, file.path));
//             } else {
//               if (kDebugMode) {
//                 print('Warning: File does not exist: ${file.path}');
//               }
//             }
//           } else if (entry.value is List<File>) {
//             for (var file in entry.value) {
//               if (await file.exists()) {
//                 request.files.add(await http.MultipartFile.fromPath('${entry.key}[]', file.path));
//               } else {
//                 if (kDebugMode) {
//                   print('Warning: File does not exist: ${file.path}');
//                 }
//               }
//             }
//           } else {
//             request.fields[entry.key] = entry.value.toString();
//           }
//         });
//
//         // Send the request
//         var streamedResponse = await request.send().timeout(Duration(seconds: defaultTimeout));
//         var response = await http.Response.fromStream(streamedResponse);
//
//         return _handleResponse(response);
//       } catch (e) {
//         retryCount++;
//         if (retryCount <= maxRetries && (e is TimeoutException || e is SocketException)) {
//           if (kDebugMode) {
//             print('Retrying multipart request ($retryCount/$maxRetries) after $retryDelay: $url');
//           }
//           await Future.delayed(retryDelay);
//           retryDelay *= 2; // Exponential backoff
//           continue;
//         }
//         _handleException(e, url);
//       }
//     }
//   }
//
//
// }
