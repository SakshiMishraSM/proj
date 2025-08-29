class AppUrl {
  // static const String baseUrl = 'http://ec2-13-203-180-35.ap-south-1.compute.amazonaws.com:7000/api';
  // static const String baseUrl = 'https://sczzft6w-8000.inc1.devtunnels.ms/api';

  // static const String baseUrl = 'http://nyota-backend-env.eba-z6aivmhx.ap-south-1.elasticbeanstalk.com/api';
  // static const String baseUrl = 'http://nyota-backend-env.eba-z6aivmhx.ap-south-1.elasticbeanstalk.com/api';

  static const String baseUrl='http://my-nyota.ap-south-1.elasticbeanstalk.com/api';

  // static const String baseUrl = 'http://ec2-54-159-59-255.compute-1.amazonaws.com:8000/api';


  // Authentication API's
  static const String SendOtpUrl = '$baseUrl/auth/verify-phone';
  static const String VerifyOtpUrl = '$baseUrl/auth/verify-otp';
  static const String profileUrl = '$baseUrl/auth/profile/';
  static const String verifyEmailUrl = '$baseUrl/auth/verify-email';

  //Social logins
  static const String googleLoginUrl = '$baseUrl/auth/login/google';
  static const String facebookLoginUrl = '$baseUrl/auth/login/facebook';
  static const String linkedinLoginUrl = '$baseUrl/auth/login/linkedin';
  static const String appleLoginUrl = '$baseUrl/auth/login/apple';

  // HomeScreen API's
  static const String categoryUrl = '$baseUrl/masters/category';
  static const String serviceUrl = '$baseUrl/masters/service';
  static const String removeBackground =
      '$baseUrl/masters/remove-background';
  static const String homeSectionUrl = '$baseUrl/template/home';
  static const String viewAllUrl = '$baseUrl/template/';
  static const String lastEditUrl = '$baseUrl/design/?ordering=-updated_at&page_size=1';
  static const String favouriteUrl = '$baseUrl/template/favourite';

  static const String filter = '$baseUrl/template';
  
  // Notifications API
  static const String notificationsUrl = '$baseUrl/notifications/';
  
  // Collage API endpoints
  static const String collageUrl = '$baseUrl/collage/';
  static const String collageTemplatesUrl = '$baseUrl/collage/templates/';
  static const String collagePreferencesUrl = '$baseUrl/collage/preferences/';
  static const String collageStatsUrl = '$baseUrl/collage/stats/';
  static const String collageSystemStatsUrl = '$baseUrl/collage/system/stats/';
}