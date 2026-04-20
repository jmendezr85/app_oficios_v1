import 'package:supabase_flutter/supabase_flutter.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:app_oficios/features/auth/data/models/profile_model.dart';

// Provider para que el resto de la app acceda al repositorio
final authRepositoryProvider = Provider((ref) => AuthRepository());

class AuthRepository {
  // Obtenemos la instancia del cliente de Supabase
  final SupabaseClient _supabase = Supabase.instance.client;

  /// Registro de nuevos usuarios
  /// Además de crear la cuenta, guarda nombre y tipo en el metadata de auth
  Future<AuthResponse> signUp({
    required String email,
    required String password,
    required String fullName,
    required String userType,
  }) async {
    return await _supabase.auth.signUp(
      email: email,
      password: password,
      data: {
        'full_name': fullName,
        'user_type': userType,
      },
    );
  }

  /// Inicio de sesión para usuarios ya existentes
  Future<AuthResponse> signIn({
    required String email,
    required String password,
  }) async {
    return await _supabase.auth.signInWithPassword(
      email: email,
      password: password,
    );
  }

  /// OBTIENE LOS DATOS DEL PERFIL DESDE LA TABLA 'profiles'
  /// Este es el método que usa tu nueva ProfileScreen
  Future<ProfileModel?> getMyProfile() async {
    final user = _supabase.auth.currentUser;

    if (user == null) {
      return null;
    }

    try {
      final data =
          await _supabase.from('profiles').select().eq('id', user.id).single();

      return ProfileModel.fromJson(data);
    } catch (e) {
      // Si hay un error (ej. no encuentra el perfil), devolvemos un modelo básico con el email
      return ProfileModel(
        id: user.id,
        fullName: user.userMetadata?['full_name'] ?? 'Usuario',
        role: user.userMetadata?['user_type'] ?? 'client',
      );
    }
  }

  /// Actualiza los datos del perfil en la base de datos
  Future<void> updateProfile({
    required String fullName,
    required String phone,
  }) async {
    final userId = _supabase.auth.currentUser?.id;
    if (userId == null) {
      throw 'No se encontró una sesión activa';
    }

    await _supabase.from('profiles').update({
      'full_name': fullName,
      'phone': phone,
    }).eq('id', userId);
  }

  /// Stream para escuchar cambios en el estado de autenticación (login/logout)
  Stream<AuthState> get authStateChanges => _supabase.auth.onAuthStateChange;

  /// Cerrar sesión
  Future<void> signOut() async {
    await _supabase.auth.signOut();
  }

  /// Obtener la sesión actual si existe
  Session? get currentSession => _supabase.auth.currentSession;

  /// Obtener el usuario actual si existe
  User? get currentUser => _supabase.auth.currentUser;
}
