import 'package:equatable/equatable.dart';

/// Base failure class for typed error handling
sealed class Failure extends Equatable {
  final String message;
  final int? statusCode;

  const Failure({required this.message, this.statusCode});

  @override
  List<Object?> get props => [message, statusCode];
}

/// Server/API errors
class ServerFailure extends Failure {
  const ServerFailure({required super.message, super.statusCode});
}

/// Network connectivity errors
class NetworkFailure extends Failure {
  const NetworkFailure({
    super.message = 'No internet connection. Please check your network.',
  });
}

/// Authentication errors
class AuthFailure extends Failure {
  const AuthFailure({required super.message});
}

/// Local cache/storage errors
class CacheFailure extends Failure {
  const CacheFailure({
    super.message = 'Failed to access local storage.',
  });
}

/// Validation errors
class ValidationFailure extends Failure {
  const ValidationFailure({required super.message});
}

/// Unknown/unexpected errors
class UnknownFailure extends Failure {
  const UnknownFailure({
    super.message = 'An unexpected error occurred. Please try again.',
  });
}
