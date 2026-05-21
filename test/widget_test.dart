import 'package:flutter_test/flutter_test.dart';
import 'package:umattend_flutter/presentation/providers/auth_provider.dart';

void main() {
  group('AuthState', () {
    test('initial state is correct', () {
      const state = AuthState();
      expect(state.status, AuthStatus.initial);
      expect(state.user, isNull);
      expect(state.error, isNull);
      expect(state.isAuthenticated, isFalse);
      expect(state.isLoading, isFalse);
    });

    test('copyWith preserves values', () {
      const state = AuthState(status: AuthStatus.authenticated);
      final updated = state.copyWith(error: 'test error');
      expect(updated.status, AuthStatus.authenticated);
      expect(updated.error, 'test error');
    });

    test('isAuthenticated returns true when authenticated', () {
      const state = AuthState(status: AuthStatus.authenticated);
      expect(state.isAuthenticated, isTrue);
    });

    test('isLoading returns true when loading', () {
      const state = AuthState(status: AuthStatus.loading);
      expect(state.isLoading, isTrue);
    });
  });
}
