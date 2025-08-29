import '../errors/failures.dart';
import '../errors/exceptions.dart';
import '../utils/logger_service.dart';

/// Unified API response handler that provides consistent error handling
/// and response processing across the application
class ApiResponseHandler {
  static final ApiResponseHandler _instance = ApiResponseHandler._internal();
  factory ApiResponseHandler() => _instance;
  ApiResponseHandler._internal();

  final LoggerService _logger = LoggerService();

  /// Process API response and handle different result types
  /// Returns the data on success or throws appropriate Failure on error
  T handleResponse<T>({
    required dynamic response,
    required T Function(dynamic) onSuccess,
    String? context,
  }) {
    try {
      _logger.d('Processing API response for: ${context ?? 'Unknown'}');
      return onSuccess(response);
    } catch (e) {
      _logger.e('Error processing response for: ${context ?? 'Unknown'}', e);
      throw _mapExceptionToFailure(e);
    }
  }

  /// Handle async API calls with proper exception mapping
  Future<T> handleApiCall<T>({
    required Future<dynamic> Function() apiCall,
    required T Function(dynamic) onSuccess,
    String? context,
  }) async {
    try {
      _logger.d('Making API call for: ${context ?? 'Unknown'}');
      final response = await apiCall();
      return handleResponse<T>(
        response: response,
        onSuccess: onSuccess,
        context: context,
      );
    } on Failure {
      rethrow; // Re-throw Failure objects as-is
    } catch (e) {
      _logger.e('API call failed for: ${context ?? 'Unknown'}', e);
      throw _mapExceptionToFailure(e);
    }
  }

  /// Map exceptions to appropriate Failure types
  Failure _mapExceptionToFailure(dynamic exception) {
    if (exception is Failure) {
      return exception;
    }

    if (exception is InternetException) {
      return NetworkFailure(
        message: 'No internet connection. Please check your network.',
        error: exception,
      );
    } else if (exception is RequestTimeoutException) {
      return NetworkFailure(
        message: 'Request timed out. Please try again.',
        error: exception,
      );
    } else if (exception is ServerInterErrorException) {
      return ServerFailure(
        message: 'Server is currently down. Please try again later.',
        error: exception,
      );
    } else if (exception is InvalidRequestException) {
      return ApiFailure(
        message: 'Invalid request. Please check your input.',
        error: exception,
      );
    } else if (exception is FetchDataException) {
      return ApiFailure(
        message: 'Unable to fetch data from server.',
        error: exception,
      );
    }

    // Handle common exceptions
    if (exception.toString().contains('Authentication') || 
        exception.toString().contains('401')) {
      return AuthFailure(
        message: 'Authentication failed. Please login again.',
        error: exception,
      );
    }

    return ServerFailure(
      message: 'An unexpected error occurred. Please try again.',
      error: exception,
    );
  }

  /// Get user-friendly error message from Failure
  String getErrorMessage(Failure failure) {
    return switch (failure) {
      NetworkFailure() => failure.message,
      ServerFailure() => failure.message,
      AuthFailure() => failure.message,
      ApiFailure() => failure.message,
      ValidationFailure() => failure.message,
      CacheFailure() => failure.message,
      _ => 'An unexpected error occurred. Please try again.'
    };
  }

  /// Check if the error is authentication related
  bool isAuthError(Failure failure) {
    return failure is AuthFailure || 
           failure.message.toLowerCase().contains('authentication') ||
           failure.message.toLowerCase().contains('login');
  }

  /// Check if the error is network related
  bool isNetworkError(Failure failure) {
    return failure is NetworkFailure ||
           failure.message.toLowerCase().contains('network') ||
           failure.message.toLowerCase().contains('internet') ||
           failure.message.toLowerCase().contains('connection');
  }

  /// Check if the error is server related
  bool isServerError(Failure failure) {
    return failure is ServerFailure ||
           failure.message.toLowerCase().contains('server') ||
           failure.message.toLowerCase().contains('500');
  }
}

/// Extension to make it easier to use ApiResponseHandler
extension ApiResponseHandlerExtension on Future<dynamic> {
  Future<T> handleApiResponse<T>({
    required T Function(dynamic) onSuccess,
    String? context,
  }) {
    return ApiResponseHandler().handleApiCall<T>(
      apiCall: () => this,
      onSuccess: onSuccess,
      context: context,
    );
  }
}