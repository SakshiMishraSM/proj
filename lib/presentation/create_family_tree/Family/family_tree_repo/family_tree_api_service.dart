import 'dart:convert';
import 'dart:io';
import 'package:flutter/foundation.dart';
import 'package:get/get.dart';
import 'package:http/http.dart' as http;
import 'package:nyota_user/core/app_constant.dart';
import 'package:nyota_user/core/errors/failures.dart';
import 'package:nyota_user/core/utils/pref_utils.dart';
import 'package:nyota_user/data/apiClient/base_api.dart';
import 'package:nyota_user/presentation/create_family_tree/Family/family_tree/personModel.dart';
import 'package:nyota_user/presentation/create_family_tree/Family/family_tree_repo/api_configs.dart';
import 'package:nyota_user/presentation/create_family_tree/Family/family_tree_repo/family_tree_utils.dart';

class FamilyTreeApiService {
  final NetworkApiServices _apiServices = NetworkApiServices();
//
//   Future<Map<String, dynamic>?> createPerson(
//     Map<String, dynamic> personData,
//     File? profileImage,
//   ) async {
//     try {
//       // Create a new map to store the processed data
//       Map<String, dynamic> requestData = {};
//
//       // Process each field in personData
//       personData.forEach((key, value) {
//         if (value != null && value.toString().isNotEmpty) {
//           // Ensure phone is always a string
//           if (key == 'phone') {
//             requestData[key] = value.toString();
//           } else {
//             requestData[key] = value.toString();
//           }
//         }
//       });
//
//       // Handle profile images
//       if (profileImage != null) {
//         final fileExists = await profileImage.exists();
//         final fileSize = fileExists ? await profileImage.length() : 0;
//
//         debugPrint(
//             'Profile image status: exists=$fileExists, size=$fileSize bytes');
//
//         if (fileExists && fileSize > 0) {
//           requestData['profile_pics'] = profileImage;
//         } else {
//           debugPrint('Skipping invalid profile image');
//         }
//       }
//
//       // Ensure phone is properly formatted and included
//       if (personData.containsKey('phone') &&
//           personData['phone'].toString().isNotEmpty) {
//         String phone = personData['phone'].toString();
//         // Remove any non-digit characters except +
//         phone = phone.replaceAll(RegExp(r'[^\d+]'), '');
//         if (phone.isNotEmpty) {
//           requestData['phone'] = phone; // This will be a string
//           debugPrint(
//               'Phone number being sent: $phone (type: ${phone.runtimeType})');
//         }
//       }
//
//       // Debug print the complete request data
//       debugPrint('Complete request data being sent to API: $requestData');
//       debugPrint(
//           'Phone in request data: ${requestData['phone']} (type: ${requestData['phone']?.runtimeType})');
//       debugPrint('Endpoint: ${ApiConfig.createPerson()}');
//
//       final response = await _apiServices.postApiMultipart(
//         ApiConfig.createPerson(),
//         requestData,
//         '', // Add auth token if needed
//       );
//
//       if (response != null) {
//         debugPrint('API Response: $response');
//         // Check if phone was saved in response
//         if (response.containsKey('phone')) {
//           debugPrint(
//               'Phone in response: ${response['phone']} (type: ${response['phone'].runtimeType})');
//         } else {
//           debugPrint('Phone not found in response');
//         }
//
//         // Check if profile images were saved
//         if (response.containsKey('profile_pics_urls')) {
//           debugPrint('Profile images URLs: ${response['profile_pics_urls']}');
//         }
//         if (response.containsKey('image_urls')) {
//           debugPrint('Additional images URLs: ${response['image_urls']}');
//         }
//       }
//
//       if (response != null && response.containsKey('uuid')) {
//         // Parse and ensure uuid is an integer
//         final rawUuid = response['uuid'];
//         response['uuid'] =
//             rawUuid is int ? rawUuid : int.tryParse(rawUuid.toString()) ?? 0;
//
//         // Check and log profile image URL if available
//         if (response.containsKey('profile_pics_urls') &&
//             response['profile_pics_urls'] is List) {
//           final urls = response['profile_pics_urls'] as List;
//           if (urls.isNotEmpty) {
//             debugPrint('Profile image saved successfully, URL: ${urls.first}');
//           }
//         } else {
//           debugPrint('No profile image URL in response');
//         }
//       }
//
//       debugPrint('Create person response: $response');
//       return response;
//     } catch (e) {
//       debugPrint('Error creating person: $e');
//       FamilyTreeUtils.showErrorSnackbar(
//           'Error', 'Failed to create person: ${e.toString()}');
//       return null;
//     }
//   }

  Future<Map<String, dynamic>?> createPerson(
    Map<String, dynamic> personData,
    File? profileImage,
  ) async {
    try {
      // Get authentication token
      final token = await PrefUtils.getString(AppConstants.accessToken, '');
      debugPrint(
          'Retrieved token from storage: ${token.isNotEmpty ? 'Token exists' : 'Token is empty'}');

      if (token.isEmpty) {
        debugPrint('Authentication token is empty, throwing AuthFailure');
        throw const AuthFailure(
          message: 'Authentication token not found, please login again',
        );
      }

      // Get user ID
      final userId = await PrefUtils.getString(AppConstants.id, '');
      debugPrint(
          'Retrieved user ID from storage: ${userId.isNotEmpty ? 'ID exists' : 'ID is empty'}');

      if (userId.isEmpty) {
        debugPrint('User ID is empty, throwing AuthFailure');
        throw const AuthFailure(
          message: 'User ID not found, please login again',
        );
      }

      // Create a new map to store the processed data
      Map<String, dynamic> requestData = {
        'parent_uuid':
            int.parse(userId), // Set parent_uuid to current user's ID
        'tree_id': 1, // Default to family tree (1)
      };

      debugPrint('Base request data: $requestData');

      // Process each field in personData
      personData.forEach((key, value) {
        if (value != null && value.toString().isNotEmpty) {
          // Ensure phone is always a string
          if (key == 'phone') {
            requestData[key] = value.toString();
          } else {
            requestData[key] = value.toString();
          }
        }
      });

      debugPrint('Processed person data: $requestData');

      // Handle profile images
      if (profileImage != null) {
        final fileExists = await profileImage.exists();
        final fileSize = fileExists ? await profileImage.length() : 0;

        debugPrint(
            'Profile image status: exists=$fileExists, size=$fileSize bytes, path=${profileImage.path}');

        if (fileExists && fileSize > 0) {
          requestData['profile_pics'] = profileImage;
          debugPrint('Added profile image to request');
        } else {
          debugPrint('Skipping invalid profile image');
        }
      }

      // Handle additional photos
      if (personData.containsKey('photos') && personData['photos'] is List) {
        final photos = personData['photos'] as List;
        for (int i = 0; i < photos.length; i++) {
          final photo = photos[i];
          if (photo is File) {
            final fileExists = await photo.exists();
            final fileSize = fileExists ? await photo.length() : 0;

            if (fileExists && fileSize > 0) {
              requestData['images'] = [photo.path];
              debugPrint('Added additional photo $i to request');
            }
          }
        }
      }

      // Ensure phone is properly formatted and included
      if (personData.containsKey('phone') &&
          personData['phone'].toString().isNotEmpty) {
        requestData['phone'] = personData['phone'].toString();
        debugPrint('Phone number in request: ${requestData['phone']}');
      }

      // Log the complete request data before sending
      debugPrint('Complete request data: $requestData');
      debugPrint('API endpoint: ${ApiConfig.createPerson()}');
      debugPrint('Auth token being used: Bearer $token');

      // Create multipart request
      final request =
          http.MultipartRequest('POST', Uri.parse(ApiConfig.createPerson()));

      // Add headers
      request.headers['Authorization'] = 'Bearer $token';
      request.headers['Accept'] = 'application/json';

      // Add fields
      requestData.forEach((key, value) async {
        if (value is File) {
          request.files.add(await http.MultipartFile.fromPath(key, value.path));
        } else {
          request.fields[key] = value.toString();
        }
      });

      // Send request
      final streamedResponse = await request.send();
      final response = await http.Response.fromStream(streamedResponse);

      if (response.statusCode == 200 || response.statusCode == 201) {
        final responseData = jsonDecode(response.body);
        debugPrint('API Response received: $responseData');

        if (responseData.containsKey('uuid')) {
          // Parse and ensure uuid is an integer
          final rawUuid = responseData['uuid'];
          responseData['uuid'] =
              rawUuid is int ? rawUuid : int.tryParse(rawUuid.toString()) ?? 0;
          debugPrint('Processed UUID: ${responseData['uuid']}');

          // Check and log profile image URL if available
          if (responseData.containsKey('profile_pics_urls') &&
              responseData['profile_pics_urls'] is List) {
            final urls = responseData['profile_pics_urls'] as List;
            if (urls.isNotEmpty) {
              debugPrint(
                  'Profile image saved successfully, URL: ${urls.first}');
            }
          } else {
            debugPrint('No profile image URL in response');
          }

          // Check and log additional image URLs if available
          if (responseData.containsKey('image_urls') &&
              responseData['image_urls'] is List) {
            final urls = responseData['image_urls'] as List;
            if (urls.isNotEmpty) {
              debugPrint('${urls.length} additional images saved successfully');
              for (int i = 0; i < urls.length; i++) {
                debugPrint('Additional image $i URL: ${urls[i]}');
              }
            }
          } else {
            debugPrint('No additional image URLs in response');
          }
        } else {
          debugPrint('No UUID in response');
        }

        return responseData;
      } else {
        debugPrint('Error creating person: ${response.statusCode}');
        debugPrint('Response body: ${response.body}');
        throw ApiFailure(
          message: 'Failed to create person',
          statusCode: response.statusCode,
          error: response.body,
        );
      }
    } catch (e) {
      debugPrint('Error creating person: $e');
      debugPrint('Error type: ${e.runtimeType}');
      debugPrint('Error message: ${e.toString()}');
      FamilyTreeUtils.showErrorSnackbar(
          'Error', 'Failed to create person: ${e.toString()}');
      return null;
    }
  }

  Future<Map<String, dynamic>?> addRelationship(
    int existingPersonId,
    int newPersonId,
    String newPersonName,
    String newPersonGender,
    String relationshipType, {
    String? email,
    String? phone,
    String? dateOfBirth,
    String? dateOfMarriage,
    String? dateOfDeathAnniversary,
    String? note,
    List<String>? profilePics,
    List<String>? images,
  }) async {
    try {
      // Get authentication token
      final token = await PrefUtils.getString(AppConstants.accessToken, '');
      if (token.isEmpty) {
        throw const AuthFailure(
          message: 'Authentication token not found, please login again',
        );
      }

      // Get user ID for tree_id
      final userId = await PrefUtils.getString(AppConstants.id, '');
      if (userId.isEmpty) {
        throw const AuthFailure(
          message: 'User ID not found, please login again',
        );
      }

      // Prepare the request data according to API specification
      final Map<String, dynamic> relationshipData = {
        "existing_person_id": existingPersonId.toString(),
        "new_person": {
          "uuid": newPersonId.toString(),
          "tree_id": int.parse(userId), // Using user ID as tree_id
          "name": newPersonName,
          "gender": newPersonGender,
          if (email != null) "email": email,
          if (phone != null) "phone": phone,
          if (dateOfBirth != null) "date_of_birth": dateOfBirth,
        },
        if (profilePics != null && profilePics.isNotEmpty)
          "profile_pics": profilePics,
        if (images != null && images.isNotEmpty) "images": images,
        if (dateOfMarriage != null) "date_of_marriage": dateOfMarriage,
        if (dateOfDeathAnniversary != null)
          "date_of_death_anniversary": dateOfDeathAnniversary,
        if (note != null) "note": note,
        "relationship": {
          "relationship_type": relationshipType,
        }
      };

      if (kDebugMode) {
        debugPrint("Sending relationship data: ${jsonEncode(relationshipData)}");
        debugPrint("Endpoint: ${ApiConfig.addPersonRelations()}");
        debugPrint("Using token: Bearer $token");
      }

      // Make the API request with proper headers
      final response = await http.post(
        Uri.parse(ApiConfig.addPersonRelations()),
        headers: {
          'Authorization': 'Bearer $token',
          'Accept': 'application/json',
          'Content-Type': 'application/json',
        },
        body: jsonEncode(relationshipData),
      );

      if (response.statusCode == 200 || response.statusCode == 201) {
        final responseData = jsonDecode(response.body);
        if (kDebugMode) {
          debugPrint("Relationship added successfully: $responseData");
        }

        // Create bidirectional relation for relevant relationship types
        if (relationshipType.contains('_to')) {
          // For parent_to, create child_of relationship back
          final reverseType = relationshipType.contains('father_to')
              ? 'son_of'
              : relationshipType.contains('mother_to')
                  ? 'daughter_of'
                  : 'child_of';

          // Create reverse relationship
          final reverseResponse = await http.post(
            Uri.parse(ApiConfig.addPersonRelations()),
            headers: {
              'Authorization': 'Bearer $token',
              'Accept': 'application/json',
              'Content-Type': 'application/json',
            },
            body: jsonEncode({
              "existing_person_id": newPersonId.toString(),
              "new_person": {
                "uuid": existingPersonId.toString(),
                "tree_id": int.parse(userId),
                "name": existingPersonId.toString(), // Will be ignored by API
                "gender": "male", // Will be ignored by API
              },
              "relationship": {
                "relationship_type": reverseType,
              }
            }),
          );

          if (reverseResponse.statusCode != 200 &&
              reverseResponse.statusCode != 201) {
            debugPrint(
                'Failed to create reverse relationship: ${reverseResponse.body}');
          }
        }

        return responseData;
      } else {
        debugPrint('Error adding relationship: ${response.statusCode}');
        debugPrint('Response body: ${response.body}');
        throw ApiFailure(
          message: "Failed to add relationship",
          statusCode: response.statusCode,
          error: response.body,
        );
      }
    } catch (e) {
      debugPrint('Error adding relationship: $e');
      debugPrint('Error type: ${e.runtimeType}');
      debugPrint('Error message: ${e.toString()}');

      if (!Get.isSnackbarOpen) {
        FamilyTreeUtils.showErrorSnackbar(
            'Error', 'Failed to add relationship: ${e.toString()}');
      }

      return null;
    }
  }

  Future<Map<String, dynamic>?> updatePerson(
    int personId,
    Map<String, dynamic> requestData,
  ) async {
    try {
      // Get authentication token
      final token = await PrefUtils.getString(AppConstants.accessToken, '');
      if (token.isEmpty) {
        throw const AuthFailure(
          message: 'Authentication token not found, please login again',
        );
      }

      // Get user ID
      final userId = await PrefUtils.getString(AppConstants.id, '');
      if (userId.isEmpty) {
        throw const AuthFailure(
          message: 'User ID not found, please login again',
        );
      }

      // Always include parent_uuid and tree_id
      requestData['parent_uuid'] = int.parse(userId);
      requestData['tree_id'] = 1;

      // Format phone number if present
      if (requestData.containsKey('phone')) {
        String phone = requestData['phone'].toString();
        // Remove any non-digit characters except +
        phone = phone.replaceAll(RegExp(r'[^\d+]'), '');
        requestData['phone'] = phone;
      }

      // Prepare multipart request
      final uri = Uri.parse(ApiConfig.updatePerson(personId));
      final request = http.MultipartRequest('PATCH', uri);
      request.headers['Authorization'] = 'Bearer $token';
      request.headers['Accept'] = 'application/json';

      // Add fields (non-file)
      requestData.forEach((key, value) {
        if (value == null) return;
        if (value is File) return; // Files handled below
        if (value is List && value.isNotEmpty && value[0] is! File) {
          // For lists of URLs (e.g., images to keep)
          request.fields[key] = jsonEncode(value);
        } else if (value is! List) {
          request.fields[key] = value.toString();
        }
      });

      // Handle new image files (if any)
      if (requestData.containsKey('new_images') &&
          requestData['new_images'] is List) {
        final newImages = requestData['new_images'] as List;
        for (var img in newImages) {
          if (img is File) {
            request.files
                .add(await http.MultipartFile.fromPath('images', img.path));
          }
        }
      }

      // Handle profile image file (if any)
      if (requestData.containsKey('profile_pics') &&
          requestData['profile_pics'] is File) {
        final profileImage = requestData['profile_pics'] as File;
        if (await profileImage.exists()) {
          request.files.add(await http.MultipartFile.fromPath(
              'profile_pics', profileImage.path));
        }
      }

      // Send the request
      final streamResponse = await request.send();
      final response = await http.Response.fromStream(streamResponse);

      if (response.statusCode == 200 || response.statusCode == 201) {
        final responseData = json.decode(response.body);
        debugPrint('Person update successful: $responseData');
        return responseData;
      } else {
        debugPrint('Person update failed: ${response.statusCode}');
        debugPrint('Response body: ${response.body}');
        return null;
      }
    } catch (e) {
      debugPrint('Error updating person: $e');
      FamilyTreeUtils.showErrorSnackbar(
          'Error', 'Failed to update person: ${e.toString()}');
      return null;
    }
  }

  Future<Map<String, dynamic>?> deletePerson(int personUuid) async {
    try {
      // Get authentication token
      final token = await PrefUtils.getString(AppConstants.accessToken, '');
      if (token.isEmpty) {
        throw const AuthFailure(
          message: 'Authentication token not found, please login again',
        );
      }

      // Optionally get CSRF token if your app stores it
      final csrfToken = await PrefUtils.getString('csrftoken', '');

      final url =
          '${ApiConfig.baseUrl}/family_tree/person-delete/$personUuid/';
      final headers = {
        'Authorization': 'Bearer $token',
        'accept': '*/*',
        if (csrfToken.isNotEmpty) 'X-CSRFTOKEN': csrfToken,
      };

      final response = await http
          .delete(
            Uri.parse(url),
            headers: headers,
          )
          .timeout(const Duration(seconds: 30));

      if (response.statusCode == 200 || response.statusCode == 204) {
        try {
          if (response.body.isNotEmpty) {
            return jsonDecode(response.body);
          } else {
            return {'success': true, 'message': 'Person deleted successfully'};
          }
        } catch (e) {
          return {'success': true, 'message': 'Person deleted successfully'};
        }
      } else {
        throw ApiFailure(
          message:
              'Delete request failed with status: \\${response.statusCode}',
          statusCode: response.statusCode,
          error: response.body,
        );
      }
    } catch (e) {
      debugPrint('Error deleting person: $e');
      FamilyTreeUtils.showErrorSnackbar(
          'Error', 'Failed to delete person: \\${e.toString()}');
      return null;
    }
  }

  Future<List<Person>> getAllPersons() async {
    try {
      // Get authentication token
      final token = await PrefUtils.getString(AppConstants.accessToken, '');
      if (token.isEmpty) {
        throw const AuthFailure(
          message: 'Authentication token not found, please login again',
        );
      }

      if (kDebugMode) {
        debugPrint('Fetching all persons');
        debugPrint('Endpoint: ${ApiConfig.getPersonDetails()}');
        debugPrint('Using token: Bearer $token');
      }

      // Make HTTP request with proper headers
      final response = await http.get(
        Uri.parse('${ApiConfig.baseUrl}/family_tree/person-details/'),
        headers: {
          'Authorization': 'Bearer $token',
          'Accept': 'application/json',
          'Content-Type': 'application/json',
        },
      );

      if (response.statusCode == 200) {
        final List<dynamic> personData = json.decode(response.body);
        debugPrint('Fetched ${personData.length} persons from API');
        return personData.map((data) => Person.fromJson(data)).toList();
      } else {
        debugPrint('Error fetching persons: ${response.statusCode}');
        debugPrint('Response body: ${response.body}');
        throw Exception('Failed to fetch persons: ${response.statusCode}');
      }
    } catch (e) {
      debugPrint('Error fetching persons: $e');
      debugPrint('Error type: ${e.runtimeType}');
      debugPrint('Error message: ${e.toString()}');
      FamilyTreeUtils.showErrorSnackbar(
          'Error', 'Failed to fetch persons: ${e.toString()}');
      return [];
    }
  }

  Future<Person?> getPersonById(int personId) async {
    try {
      // Get authentication token
      final token = await PrefUtils.getString(AppConstants.accessToken, '');
      if (token.isEmpty) {
        throw const AuthFailure(
          message: 'Authentication token not found, please login again',
        );
      }

      if (kDebugMode) {
        debugPrint('Fetching person $personId');
        debugPrint('Endpoint: ${ApiConfig.getPersonDetailsById(personId)}');
      }

      final response = await _apiServices.getApi(
        ApiConfig.getPersonDetailsById(personId),
       token: token, // Add auth token with Bearer prefix
      );

      if (response != null) {
        return Person.fromJson(response);
      }
      return null;
    } catch (e) {
      debugPrint('Error fetching person: $e');
      FamilyTreeUtils.showErrorSnackbar(
          'Error', 'Failed to fetch person: ${e.toString()}');
      return null;
    }
  }

  Future<Map<String, dynamic>?> uploadFamilyTreeImage(File imageFile) async {
    try {
      // Get authentication token
      final token = await PrefUtils.getString(AppConstants.accessToken, '');
      if (token.isEmpty) {
        throw const AuthFailure(
          message: 'Authentication token not found, please login again',
        );
      }

      // Get user ID
      final userId = await PrefUtils.getString(AppConstants.id, '');
      if (userId.isEmpty) {
        throw const AuthFailure(
          message: 'User ID not found, please login again',
        );
      }

      // Create multipart request
      final request = http.MultipartRequest(
        'POST',
        Uri.parse(
            '${ApiConfig.baseUrl}/family_tree/family-tree/upload-image/'),
      );

      // Add headers
      request.headers['Authorization'] = 'Bearer $token';
      request.headers['Accept'] = 'application/json';

      // Add file
      request.files.add(await http.MultipartFile.fromPath(
        'image',
        imageFile.path,
      ));

      // Add user ID
      request.fields['user_id'] = userId;

      // Send request
      final streamedResponse = await request.send();
      final response = await http.Response.fromStream(streamedResponse);

      if (response.statusCode == 200 || response.statusCode == 201) {
        final responseData = jsonDecode(response.body);
        debugPrint('Family tree image uploaded successfully: $responseData');
        return responseData;
      } else {
        debugPrint('Error uploading family tree image: ${response.statusCode}');
        debugPrint('Response body: ${response.body}');
        throw ApiFailure(
          message: 'Failed to upload family tree image',
          statusCode: response.statusCode,
          error: response.body,
        );
      }
    } catch (e) {
      debugPrint('Error uploading family tree image: $e');
      debugPrint('Error type: ${e.runtimeType}');
      debugPrint('Error message: ${e.toString()}');
      FamilyTreeUtils.showErrorSnackbar(
          'Error', 'Failed to upload family tree image: ${e.toString()}');
      return null;
    }
  }

  Future<Person?> getPersonDetails(int personId) async {
    try {
      final token = await PrefUtils.getString(AppConstants.accessToken, '');
      if (token.isEmpty) {
        throw const AuthFailure(
          message: 'Authentication token not found, please login again',
        );
      }
      final response = await http.get(
        Uri.parse(
            '${ApiConfig.baseUrl}/family_tree/person-details/$personId/'),
        headers: {
          'Authorization': 'Bearer $token',
          'accept': 'application/json',
        },
      );
      if (response.statusCode == 200) {
        final data = json.decode(response.body);
        // Parse images field
        final images = (data['images'] as List<dynamic>?)
                ?.map((e) => e.toString())
                .toList() ??
            [];
        // Pass images to Person model
        return Person.fromJson({...data, 'images': images});
      } else {
        debugPrint('Error fetching person details: \\${response.statusCode}');
        debugPrint('Response body: \\${response.body}');
        return null;
      }
    } catch (e) {
      debugPrint('Exception in getPersonDetails: $e');
      return null;
    }
  }
}
