import 'package:fpdart/fpdart.dart';
import '../error/failures.dart';

/// Standard result type: Either a Failure or a success value T
typedef ResultFuture<T> = Future<Either<Failure, T>>;

/// Synchronous result type
typedef ResultSync<T> = Either<Failure, T>;

/// Shorthand for JSON maps
typedef DataMap = Map<String, dynamic>;
