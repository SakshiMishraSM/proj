import 'dart:async';
import 'dart:convert';
import 'dart:io';
import 'package:http/http.dart' as http;
import 'package:flutter/foundation.dart';
import 'package:nyota_user/core/app_constant.dart';
import 'package:nyota_user/core/utils/pref_utils.dart';
import 'package:nyota_user/data/apiClient/app_url.dart';
import 'package:nyota_user/core/errors/failures.dart';

/// Service for handling profile-related API calls
class ProfileApiService {

  /// Fetches user profile data from the API
  static Future<Map<String, dynamic>> fetchProfile() async {
    try {
      if (kDebugMode) {
        print('📥 Fetching profile data');
      }

      // Get auth token from shared preferences
      final token = PrefUtils.getString(AppConstants.accessToken, '');

      if (token.isEmpty) {
        throw const AuthFailure(
          message: 'Authentication token not found, please login again',
        );
      }

      // Prepare headers
      final headers = {
        'accept': 'application/json',
        'Authorization': 'Bearer $token',
      };

      // Make GET request with timeout
      final response = await http.get(
        Uri.parse(AppUrl.profileUrl),
        headers: headers,
      ).timeout(
        const Duration(seconds: 15),
        onTimeout: () {
          throw TimeoutException('Request timed out');
        },
      );

      if (kDebugMode) {
        print('📥 Profile fetch response code: ${response.statusCode}');
      }

      // Parse response
      final responseData = json.decode(response.body);

      // Check if request was successful
      if (response.statusCode == 200) {
        if (kDebugMode) {
          print('✅ Profile fetched successfully ${responseData}');
        }

        // API returns an array with user data at index 0
        if (responseData is List && responseData.isNotEmpty) {
          return responseData[0];
        }

        return responseData;
      } else {
        if (kDebugMode) {
          print('❌ Profile fetch failed: ${response.body}');
        }

        // Extract error message from response if available
        final errorMessage = responseData['message'] ??
            responseData['error'] ??
            'Failed to fetch profile';

        throw ApiFailure(
          message: errorMessage,
          statusCode: response.statusCode,
          error: response.body,
        );
      }
    } on SocketException {
      throw const NetworkFailure(
        message: 'No internet connection. Please check your network and try again.',
      );
    } on TimeoutException {
      throw const NetworkFailure(
        message: 'Request timed out. Please try again later.',
      );
    } on FormatException {
      throw const ApiFailure(
        message: 'Invalid response format from server.',
      );
    } catch (e) {
      if (e is Failure) {
        rethrow;
      }

      throw ServerFailure(
        message: 'Something went wrong: ${e.toString()}',
        error: e,
      );
    }
  }

  /// Updates user profile with provided details
  static Future<Map<String, dynamic>> updateProfile({
    required String firstName,
    required String lastName,
    required String address,
    required String city,
    required String state,
    required String zipCode,
    required String birthDate,
    required String anniversaryDate,
    File? profilePic,
  }) async {
    try {
      if (kDebugMode) {
        print('📤 Updating profile for: $firstName $lastName');
      }

      // Create a multipart request
      var request = http.MultipartRequest(
          'POST',
          Uri.parse(AppUrl.profileUrl)
      );

      // Get auth token from shared preferences
      final token = PrefUtils.getString(AppConstants.accessToken, '');

      if (token.isEmpty) {
        throw const AuthFailure(
          message: 'Authentication token not found, please login again',
        );
      }

      // Add headers
      request.headers.addAll({
        'accept': 'application/json',
        'Authorization': 'Bearer $token',
      });

      // Add text fields
      request.fields['first_name'] = firstName;
      request.fields['last_name'] = lastName;
      // request.fields['email'] = ""; // Sending empty email as per requirement
      request.fields['address'] = address;
      request.fields['city'] = city;
      request.fields['state'] = state;
      request.fields['zip_code'] = zipCode;
      request.fields['birth_date'] = birthDate;
      request.fields['anniversary_date'] = anniversaryDate;
      // request.fields['otp'] = ''; // Required field but not used

      // Add profile picture if available
      if (profilePic != null && await profilePic.exists()) {
        var profilePicStream = http.ByteStream(profilePic.openRead());
        var profilePicLength = await profilePic.length();

        // if (kDebugMode) {
          print('📷 Adding profile picture: ${profilePic.path}');
          print('📏 File size: ${(profilePicLength / 1024).toStringAsFixed(2)} KB');
        // }

        var multipartFile = http.MultipartFile(
          'profile_pic',
          profilePicStream,
          profilePicLength,
          filename: profilePic.path.split('/').last,
        );

        request.files.add(multipartFile);
      } else if (profilePic != null) {
        if (kDebugMode) {
          print('⚠️ Profile image file does not exist: ${profilePic.path}');
        }
      }

      if (kDebugMode) {
        print('📤 Request fields: ${request.fields}');
      }

      // Send the request with timeout
      var streamedResponse = await request.send().timeout(
        const Duration(seconds: 30),
        onTimeout: () {
          throw TimeoutException('Request timed out');
        },
      );


      var response = await http.Response.fromStream(streamedResponse);

      // if (kDebugMode) {
        print('📥 Profile update response code: ${response.statusCode}');
      // }
      print(response.body);

      // Parse response
      final responseData = json.decode(response.body);

      // Check if request was successful
      if (response.statusCode == 200 || response.statusCode == 201) {
        if (kDebugMode) {
          print('✅ Profile updated successfully');
        }
        return responseData;
      } else {
        if (kDebugMode) {
          print('❌ Profile update failed: ${response.body}');
        }

        // Extract error message from response if available
        final errorMessage = responseData['message'] ??
            responseData['error'] ??
            'Failed to update profile';

        throw ApiFailure(
          message: errorMessage,
          statusCode: response.statusCode,
          error: response.body,
        );
      }
    } on SocketException {
      throw const NetworkFailure(
        message: 'No internet connection. Please check your network and try again.',
      );
    } on TimeoutException {
      throw const NetworkFailure(
        message: 'Request timed out. Please try again later.',
      );
    } on FormatException {
      throw const ApiFailure(
        message: 'Invalid response format from server.',
      );
    } catch (e) {
      if (e is Failure) {
        rethrow;
      }
      throw ServerFailure(
        message: 'Something went wrong: ${e.toString()}',
        error: e,
      );
    }
  }
}