import 'package:supabase_flutter/supabase_flutter.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:app_oficios/features/auth/data/models/profile_model.dart';
import 'dart:io';
import 'package:flutter/foundation.dart'; // <--- Añade esto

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
// Busca esta parte en tu auth_repository.dart
  Future<ProfileModel?> getMyProfile() async {
    final user = _supabase.auth.currentUser;
    if (user == null) return null;

    try {
      final data =
          await _supabase.from('profiles').select().eq('id', user.id).single();
      return ProfileModel.fromJson(data);
    } catch (e) {
      return null;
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

  Future<String?> uploadAvatar(File imageFile) async {
    try {
      final userId = _supabase.auth.currentUser!.id;
      final fileName = 'avatar_$userId.jpg';
      final filePath = 'avatars/$fileName';

      await _supabase.storage.from('avatars').upload(
            filePath,
            imageFile,
            fileOptions: const FileOptions(upsert: true),
          );

      final String publicUrl =
          _supabase.storage.from('avatars').getPublicUrl(filePath);

      await _supabase
          .from('profiles')
          .update({'avatar_url': publicUrl}).eq('id', userId);

      return publicUrl;
    } catch (e) {
      // ✅ SOLUCIÓN: Cambiamos 'print' por 'debugPrint'
      debugPrint("Error al subir foto: $e");
      return null;
    }
  }
}

final profileProvider =
    FutureProvider((ref) => ref.watch(authRepositoryProvider).getMyProfile());
