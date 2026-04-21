import 'package:supabase_flutter/supabase_flutter.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:app_oficios/features/services/data/models/job_model.dart';
import 'package:flutter/foundation.dart';

final jobsRepositoryProvider = Provider((ref) => JobsRepository());

class JobsRepository {
  final _supabase = Supabase.instance.client;

  /// Obtiene los trabajos creados por el usuario actual (Stream para tiempo real)
  Stream<List<JobModel>> getMyJobs() {
    final userId = _supabase.auth.currentUser?.id;
    return _supabase
        .from('jobs')
        .stream(primaryKey: ['id'])
        .eq('client_id', userId ?? '')
        .order('created_at', ascending: false)
        .map((data) => data.map((json) => JobModel.fromJson(json)).toList());
  }

  /// Crea un nuevo trabajo
  Future<void> createJob(JobModel job) async {
    await _supabase.from('jobs').insert(job.toJson());
  }

  /// FINALIZA un trabajo y guarda la calificación
  Future<void> completeJob({
    required String jobId,
    required int rating,
    required String review,
  }) async {
    await _supabase.from('jobs').update({
      'status': 'completed',
      'rating': rating,
      'review_comment': review,
    }).eq('id', jobId);
  }

  /// Obtiene un trabajo específico por ID
  Future<JobModel?> getJobById(String jobId) async {
    try {
      final data =
          await _supabase.from('jobs').select().eq('id', jobId).single();
      return JobModel.fromJson(data);
    } catch (e) {
      debugPrint("Error en getJobById: $e");
      return null;
    }
  }

  /// ESTA ES LA FUNCIÓN QUE ESTABA DUPLICADA (Solo dejamos una)
  Stream<List<JobModel>> getAvailableJobs() {
    // Nota: Los streams de Supabase no soportan 'neq' directamente.
    // Traemos los abiertos y el filtro de "que no sean míos" lo hacemos en la pantalla (UI).
    return _supabase
        .from('jobs')
        .stream(primaryKey: ['id'])
        .eq('status', 'open')
        .order('created_at', ascending: false)
        .map((data) => data.map((json) => JobModel.fromJson(json)).toList());
  }
  // En lib/features/services/data/jobs_repository.dart

  Stream<List<JobModel>> getMyActiveLabors() {
    final userId = _supabase.auth.currentUser?.id;

    // Usamos el filtro directamente después del stream
    return _supabase
        .from('jobs')
        .stream(primaryKey: ['id'])
        .eq('professional_id', userId ?? '')
        // Eliminamos el segundo .eq consecutivo si da problemas y lo filtramos en el map
        .map((data) => data
            .map((json) => JobModel.fromJson(json))
            .where(
                (job) => job.status == 'in_progress') // Filtro seguro de estado
            .toList());
  }
}
