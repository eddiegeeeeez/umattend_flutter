import 'package:flutter/foundation.dart';
import 'package:supabase_flutter/supabase_flutter.dart' hide AuthException;

import '../../../core/constants/app_constants.dart';
import '../../../core/error/exceptions.dart' show AuthException;
import '../../../core/utils/logger.dart';
import '../../models/user_model.dart';

/// Remote data source for authentication operations via Supabase
class AuthRemoteDataSource {
  final SupabaseClient _client;

  AuthRemoteDataSource(this._client);

  /// Sign in with Google OAuth via Supabase
  /// Restricted to @umindanao.edu.ph accounts only
  Future<UserModel> signInWithGoogle() async {
    try {
      final response = await _client.auth.signInWithOAuth(
        OAuthProvider.google,
        redirectTo: kIsWeb 
            ? '${Uri.base.scheme}://${Uri.base.host}:${Uri.base.port}'
            : 'io.supabase.umattend://login-callback/',
        queryParams: {
          // Restricts Google consent screen to only show UM accounts
          'hd': AppConstants.allowedDomain,
        },
      );

      if (!response) {
        throw const AuthException(message: 'Google sign-in was cancelled');
      }

      // After OAuth redirect, get the current user
      final user = _client.auth.currentUser;
      if (user == null) {
        throw const AuthException(message: 'Failed to get user after sign-in');
      }

      // Validate email domain — reject non-UM accounts
      final email = user.email ?? '';
      if (!_isAllowedDomain(email)) {
        log.w('Rejected sign-in from unauthorized domain: $email');
        // Sign out the unauthorized user immediately
        await _client.auth.signOut();
        throw const AuthException(
          message: 'Only @umindanao.edu.ph accounts are allowed. '
              'Please sign in with your university email.',
        );
      }

      return _getOrCreateProfile(user);
    } on AuthException {
      rethrow;
    } catch (e) {
      log.e('Google Sign-In error: $e');
      throw AuthException(message: 'Sign-in failed: ${e.toString()}');
    }
  }

  /// Get the currently authenticated user's profile
  Future<UserModel?> getCurrentUser() async {
    try {
      final user = _client.auth.currentUser;
      if (user == null) return null;

      // Validate domain on session restore too
      final email = user.email ?? '';
      if (!_isAllowedDomain(email)) {
        log.w('Session rejected for unauthorized domain: $email');
        await _client.auth.signOut();
        return null;
      }

      final data = await _client
          .from(AppConstants.profilesTable)
          .select()
          .eq('id', user.id)
          .maybeSingle();

      if (data == null) return null;
      return UserModel.fromJson(data);
    } catch (e) {
      log.e('Get current user error: $e');
      return null;
    }
  }

  /// Sign out
  Future<void> signOut() async {
    try {
      await _client.auth.signOut();
    } catch (e) {
      throw AuthException(message: 'Sign-out failed: ${e.toString()}');
    }
  }

  /// Listen to auth state changes
  Stream<AuthState> get authStateChanges => _client.auth.onAuthStateChange;

  /// Check if email belongs to the allowed domain
  bool _isAllowedDomain(String email) {
    if (email.isEmpty) return false;
    return email.toLowerCase().endsWith('@${AppConstants.allowedDomain}');
  }

  /// Get or create user profile in the profiles table
  Future<UserModel> _getOrCreateProfile(User user) async {
    try {
      // Try to get existing profile
      final existing = await _client
          .from(AppConstants.profilesTable)
          .select()
          .eq('id', user.id)
          .maybeSingle();

      if (existing != null) {
        return UserModel.fromJson(existing);
      }

      // Create new profile
      final newProfile = UserModel.fromSupabaseUser(
        id: user.id,
        email: user.email ?? '',
        name: user.userMetadata?['full_name'] as String? ??
            user.userMetadata?['name'] as String?,
        avatarUrl: user.userMetadata?['avatar_url'] as String?,
      );

      await _client.from(AppConstants.profilesTable).upsert(newProfile.toJson());
      return newProfile;
    } catch (e) {
      log.w('Profile fetch/create failed, returning basic user: $e');
      return UserModel.fromSupabaseUser(
        id: user.id,
        email: user.email ?? '',
        name: user.userMetadata?['full_name'] as String?,
        avatarUrl: user.userMetadata?['avatar_url'] as String?,
      );
    }
  }
}
