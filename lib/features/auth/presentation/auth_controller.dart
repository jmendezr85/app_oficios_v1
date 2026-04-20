import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:app_oficios/features/auth/data/auth_repository.dart';

final authControllerProvider =
    StateNotifierProvider<AuthController, bool>((ref) {
  return AuthController(ref.watch(authRepositoryProvider));
});

class AuthController extends StateNotifier<bool> {
  final AuthRepository _repository;

  AuthController(this._repository) : super(false);

  // Registro
  Future<void> signUp({
    required String email,
    required String password,
    required String name,
    required String type,
  }) async {
    state = true;
    try {
      await _repository.signUp(
          email: email, password: password, fullName: name, userType: type);
    } finally {
      state = false;
    }
  }

  // NUEVO: Método para iniciar sesión (Login)
  Future<void> signIn({
    required String email,
    required String password,
  }) async {
    state = true;
    try {
      await _repository.signIn(email: email, password: password);
    } finally {
      state = false;
    }
  }

  // Cerrar sesión
  Future<void> signOut() async {
    state = true;
    try {
      await _repository.signOut();
    } finally {
      state = false;
    }
  }
}
