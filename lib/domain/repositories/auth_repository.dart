import '../../core/utils/typedefs.dart';
import '../entities/user_entity.dart';

/// Abstract auth repository contract
abstract class AuthRepository {
  /// Sign in with Google OAuth
  ResultFuture<UserEntity> signInWithGoogle();

  /// Get the currently authenticated user
  ResultFuture<UserEntity?> getCurrentUser();

  /// Sign out
  ResultFuture<void> signOut();

  /// Check if user is authenticated
  bool get isAuthenticated;
}
