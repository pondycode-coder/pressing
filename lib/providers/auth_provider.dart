import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../core/database/database_service.dart';

enum AuthRole { cashier, admin }

class AuthState {
  final AuthRole role;
  final bool isAuthenticated;

  const AuthState({this.role = AuthRole.cashier, this.isAuthenticated = false});

  bool get isAdmin => role == AuthRole.admin && isAuthenticated;
}

class AuthNotifier extends StateNotifier<AuthState> {
  AuthNotifier() : super(const AuthState());

  Future<bool> login(String pin) async {
    final stored = await DatabaseService.getSetting('admin_pin');
    if (pin == stored) {
      state = AuthState(role: AuthRole.admin, isAuthenticated: true);
      return true;
    }
    return false;
  }

  void logout() {
    state = const AuthState();
  }

  Future<void> changePin(String newPin) async {
    await DatabaseService.setSetting('admin_pin', newPin);
  }
}

final authProvider =
    StateNotifierProvider<AuthNotifier, AuthState>((ref) => AuthNotifier());
