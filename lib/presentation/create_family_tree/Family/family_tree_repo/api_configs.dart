class ApiConfig {
  // Base URL for all API requests
  static const String baseUrl =
       'http://ec2-13-203-180-35.ap-south-1.compute.amazonaws.com:7000';
  // 'https://g1x76gnb-8000.inc1.devtunnels.ms';

  // Family tree specific base path
  static const String familyTreeBase = '$baseUrl/api/family_tree';

  // Image base URL for profile pictures and other media
  static const String imageBaseUrl = baseUrl;

  // Specific endpoints
  static String createPerson() => '$familyTreeBase/create-person/';
  static String updatePerson(int uuid) =>
      '$familyTreeBase/update-person-details/$uuid/';
  static String addRelationship() => '$familyTreeBase/add-relationship/';
  static String getPersonDetails() => '$familyTreeBase/person-details/';
  static String getPersonDetailsById(int uuid) =>
      '$familyTreeBase/person-details/$uuid/';
  static String addPersonRelations() => '$familyTreeBase/add-person-relations/';
  static String deletePerson(int uuid) =>
      '$familyTreeBase/api/person-delete/$uuid/';

  // Health check endpoint
  static String healthCheck() => '$baseUrl/health';
}
