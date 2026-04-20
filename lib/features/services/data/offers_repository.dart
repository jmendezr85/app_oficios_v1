import 'package:supabase_flutter/supabase_flutter.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
// 1. IMPORTAMOS NUESTRO NUEVO MODELO
import 'package:app_oficios/features/services/data/models/offer_model.dart';

final offersRepositoryProvider = Provider((ref) => OffersRepository());

class OffersRepository {
  final _supabase = Supabase.instance.client;

  Stream<List<Map<String, dynamic>>> getAvailableJobs() {
    return _supabase
        .from('jobs')
        .stream(primaryKey: ['id'])
        .eq('status', 'open')
        .order('created_at');
  }

  Future<void> sendOffer(
      {required String jobId,
      required double amount,
      required String message}) async {
    final userId = _supabase.auth.currentUser?.id;
    await _supabase.from('offers').insert({
      'job_id': jobId,
      'professional_id': userId,
      'amount': amount,
      'message': message,
      'status': 'pending',
    });
  }

  /// Verifica si el profesional ya envió una oferta para este trabajo
  Future<bool> checkIfExists(String jobId) async {
    final userId = _supabase.auth.currentUser?.id;
    final response = await _supabase
        .from('offers')
        .select()
        .eq('job_id', jobId)
        .eq('professional_id', userId ?? '')
        .maybeSingle();

    return response != null; // Si no es nulo, ya existe la oferta
  }

  // 2. AHORA DEVOLVEMOS UN Stream<List<OfferModel>>
  Stream<List<OfferModel>> getOffersForJob(String jobId, {String? status}) {
    final stream = _supabase
        .from('offers')
        .stream(primaryKey: ['id'])
        .eq('job_id', jobId)
        .order('created_at');

    if (status != null) {
      // Filtramos y convertimos a OfferModel
      return stream.map((listaDeOfertas) => listaDeOfertas
          .map((json) => OfferModel.fromJson(json))
          .where((oferta) => oferta.status == status)
          .toList());
    }

    // Solo convertimos a OfferModel
    return stream.map((listaDeOfertas) =>
        listaDeOfertas.map((json) => OfferModel.fromJson(json)).toList());
  }

  Future<void> acceptOffer(String offerId, String jobId) async {
    await _supabase
        .from('offers')
        .update({'status': 'accepted'}).eq('id', offerId);
    await _supabase
        .from('jobs')
        .update({'status': 'in_progress'}).eq('id', jobId);
  }
}
