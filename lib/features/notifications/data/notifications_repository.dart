import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:supabase_flutter/supabase_flutter.dart';

// Proveedores globales
final notificationsRepositoryProvider =
    Provider((ref) => NotificationsRepository());

final notificationsStreamProvider = StreamProvider.autoDispose((ref) {
  final repository = ref.watch(notificationsRepositoryProvider);
  return repository
      .getNotifications(); // Usamos el nombre que pide tu HomeScreen
});

class NotificationsRepository {
  final _supabase = Supabase.instance.client;

  /// 1. El Stream que usan tus pantallas (HomeScreen y NotificationsScreen)
  Stream<List<Map<String, dynamic>>> getNotifications() {
    final userId = _supabase.auth.currentUser?.id;
    return _supabase
        .from('notifications')
        .stream(primaryKey: ['id'])
        .eq('user_id', userId ?? '')
        .order('created_at', ascending: false);
  }

  /// 2. Método para marcar una notificación como leída (Lo pide tu HomeScreen)
  Future<void> markAsRead(String notificationId) async {
    try {
      await _supabase
          .from('notifications')
          .update({'is_read': true}).eq('id', notificationId);
    } catch (e) {
      debugPrint("Error al marcar como leída: $e");
    }
  }

  /// 3. Método para borrar todas (Nombre usado en HomeScreen: clearAll)
  Future<void> clearAll() async {
    final userId = _supabase.auth.currentUser?.id;
    try {
      await _supabase
          .from('notifications')
          .delete()
          .eq('user_id', userId ?? '');
    } catch (e) {
      debugPrint("Error al limpiar notificaciones: $e");
    }
  }

  /// 4. Alias para compatibilidad con el código nuevo (deleteAllNotifications)
  Future<void> deleteAllNotifications() async {
    return clearAll(); // Simplemente llama a clearAll
  }
}
