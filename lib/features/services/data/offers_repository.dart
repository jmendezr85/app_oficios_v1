import 'package:supabase_flutter/supabase_flutter.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:app_oficios/features/services/data/models/offer_model.dart';

final offersRepositoryProvider = Provider((ref) => OffersRepository());

class OffersRepository {
  final _supabase = Supabase.instance.client;

  /// Obtiene los trabajos disponibles para que los profesionales los vean
  Stream<List<Map<String, dynamic>>> getAvailableJobs() {
    return _supabase
        .from('jobs')
        .stream(primaryKey: ['id'])
        .eq('status', 'open')
        .order('created_at');
  }

  /// Permite a un profesional enviar una oferta para un trabajo
  Future<void> sendOffer({
    required String jobId,
    required double amount,
    required String message,
  }) async {
    final userId = _supabase.auth.currentUser?.id;

    await _supabase.from('offers').insert({
      'job_id': jobId,
      'professional_id': userId,
      'amount': amount,
      'message': message,
      'status': 'pending',
    });
  }

  /// Verifica si el profesional actual ya envió una oferta previa
  Future<bool> checkIfExists(String jobId) async {
    final userId = _supabase.auth.currentUser?.id;
    if (userId == null) return false;

    final response = await _supabase
        .from('offers')
        .select()
        .eq('job_id', jobId)
        .eq('professional_id', userId)
        .maybeSingle();

    return response != null;
  }

  /// Obtiene el flujo de ofertas para un trabajo específico
  Stream<List<OfferModel>> getOffersForJob(String jobId, {String? status}) {
    final stream = _supabase
        .from('offers')
        .stream(primaryKey: ['id'])
        .eq('job_id', jobId)
        .order('created_at');

    return stream.map((listaDeOfertas) {
      final modelos =
          listaDeOfertas.map((json) => OfferModel.fromJson(json)).toList();

      if (status != null) {
        return modelos.where((oferta) => oferta.status == status).toList();
      }
      return modelos;
    });
  }

  /// [NUEVA VERSIÓN] Acepta una oferta usando la función RPC de la base de datos.
  /// Esto asegura que el cambio de estado del trabajo y el rechazo de otras
  /// ofertas ocurra de forma atómica (todo al mismo tiempo).
  Future<void> acceptOffer(String offerId, String jobId) async {
    try {
      // Llamamos a la función SQL que creamos en el editor de Supabase
      await _supabase.rpc('accept_job_offer', params: {
        'p_offer_id': offerId,
        'p_job_id': jobId,
      });
    } catch (e) {
      // Capturamos cualquier error de red o base de datos
      throw Exception('No se pudo procesar la aceptación: $e');
    }
  }
}
