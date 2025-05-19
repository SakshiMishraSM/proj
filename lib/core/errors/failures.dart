import 'package:equatable/equatable.dart';
import 'exceptions.dart';

/// Base class for all failures in the application
abstract class Failure extends Equatable {
  final String message;
  final String? code;
  final dynamic error;

  const Failure({
    required this.message,
    this.code,
    this.error,
  });

  @override
  List<Object?> get props => [message, code, error];
}

/// Server related failures
class ServerFailure extends Failure {
  const ServerFailure({
    required super.message,
    super.code,
    super.error,
  });
}

/// Cache related failures
class CacheFailure extends Failure {
  const CacheFailure({
    required super.message,
    super.code,
    super.error,
  });
}

/// Network related failures
class NetworkFailure extends Failure {
  const NetworkFailure({
    required super.message,
    super.code,
    super.error,
  });
}

/// Authentication related failures
class AuthFailure extends Failure {
  const AuthFailure({
    required super.message,
    super.code,
    super.error,
  });
}

/// Validation related failures
class ValidationFailure extends Failure {
  final Map<String, String>? fieldErrors;

  const ValidationFailure({
    required super.message,
    this.fieldErrors,
    super.code,
    super.error,
  });

  @override
  List<Object?> get props => [...super.props, fieldErrors];
}

/// API related failures
class ApiFailure extends Failure {
  final int? statusCode;

  const ApiFailure({
    required super.message,
    this.statusCode,
    super.code,
    super.error,
  });

  @override
  List<Object?> get props => [...super.props, statusCode];
}

/// Utility class to handle failures and convert them to user-friendly messages
class FailureHandler {
  static String getMessage(Failure failure) {
    return switch (failure) {
      ServerFailure() => failure.message,
      CacheFailure() => 'Cache Error: ${failure.message}',
      NetworkFailure() => 'Network Error: ${failure.message}',
      AuthFailure() => 'Authentication Error: ${failure.message}',
      ValidationFailure() => 'Validation Error: ${failure.message}',
      ApiFailure() => 'API Error: ${failure.message}',
      _ => 'An unexpected error occurred'
    };
  }

  /// Convert exceptions to appropriate failure types
  static Failure handleException(dynamic exception) {
    if (exception is InternetException) {
      return NetworkFailure(
        message: 'No internet connection',
        error: exception,
      );
    } else if (exception is RequestTimeoutException) {
      return NetworkFailure(
        message: 'Request timed out',
        error: exception,
      );
    } else if (exception is ServerInterErrorException) {
      return ServerFailure(
        message: 'Internal server error',
        error: exception,
      );
    } else if (exception is InvalidRequestException) {
      return ApiFailure(
        message: 'Invalid request',
        error: exception,
      );
    } else {
      return ServerFailure(
        message: 'An unexpected error occurred',
        error: exception,
      );
    }
  }
}
