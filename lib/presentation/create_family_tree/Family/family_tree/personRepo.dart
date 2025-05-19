import 'package:flutter/foundation.dart';
import 'package:nyota_user/data/apiClient/base_api.dart';
import 'package:nyota_user/presentation/create_family_tree/Family/family_tree/personModel.dart';
import 'package:nyota_user/presentation/create_family_tree/Family/family_tree_repo/api_configs.dart';

class PersonRepository {
  final NetworkApiServices _apiServices = NetworkApiServices();

  // Fetch all persons with detailed logging
  Future<List<Person>> fetchAllPersons() async {
    try {
      if (kDebugMode) {
        print('API Request: Fetching all persons from ${ApiConfig.getPersonDetails()}');
      }

      final response = await _apiServices.getApi(
        ApiConfig.getPersonDetails(),
        '', // Empty token or your auth token
      );

      if (response != null) {
        if (kDebugMode) {
          print('API Response: Successfully received data');
        }

        final List<dynamic> personData = response;

        if (kDebugMode) {
          print('API Response: Found ${personData.length} persons');
        }

        // Convert the response to Person objects
        final persons = personData.map((data) => Person.fromJson(data)).toList();

        // Log sample data for verification
        if (persons.isNotEmpty && kDebugMode) {
          print('Sample Person Data:');
          print('  First person name: ${persons[0].name}');
          print('  First person gender: ${persons[0].gender}');
          if (persons[0].dateOfBirth != null) {
            print('  First person birth date: ${persons[0].dateOfBirth}');
          }
        }

        return persons;
      }

      if (kDebugMode) {
        print('API Error: Response was null');
      }
      return [];
    } catch (e) {
      if (kDebugMode) {
        print('API Exception: Error fetching persons: $e');
      }
      throw Exception('Failed to fetch persons: $e');
    }
  }
}