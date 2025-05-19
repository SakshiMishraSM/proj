class AppUrl {
  // static const String baseUrl = 'http://ec2-13-203-180-35.ap-south-1.compute.amazonaws.com:7000/api';

  static const String baseUrl = 'http://nyota-backend-env.eba-z6aivmhx.ap-south-1.elasticbeanstalk.com/api';
  // Authentication API's
  static const String SendOtpUrl = '$baseUrl/auth/verify-phone';
  static const String VerifyOtpUrl = '$baseUrl/auth/verify-otp';
  static const String profileUrl = '$baseUrl/auth/profile/';
  static const String verifyEmailUrl = '$baseUrl/auth/verify-email';

  //Social logins
  static const String googleLoginUrl = '$baseUrl/auth/login/google';
  static const String facebookLoginUrl = '$baseUrl/auth/login/facebook';
  static const String linkedinLoginUrl = '$baseUrl/auth/login/linkedin';

  // HomeScreen API's
  static const String categoryUrl = '$baseUrl/masters/category';
  static const String serviceUrl = '$baseUrl/masters/service';
  static const String removeBackground= 'http://nyota-backend-env.eba-z6aivmhx.ap-south-1.elasticbeanstalk.com/api/masters/remove-background';
  static const String homeSectionUrl = '$baseUrl/template/home';
  static const String viewAllUrl = '$baseUrl/template/';

  static const String filter= '$baseUrl/template';

  // static const String trendingPosterUrl = '$baseUrl/masters/trending-poster';
  // static const String trendingVideoUrl = '$baseUrl/masters/trending-video';
  // static const String trendingInvitationUrl =
  //     '$baseUrl/masters/trending-invitation';
  // static const String houseWarmingUrl = '$baseUrl/masters/house-warming';
  // static const String aniversaryUrl = '$baseUrl/masters/aniversary';
  // static const String birthdayInvitationUrl =
  //     '$baseUrl/masters/birthday-invitation';
}