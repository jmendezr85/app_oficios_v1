import 'package:supabase_flutter/supabase_flutter.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:app_oficios/features/services/domain/category_model.dart';

final servicesRepositoryProvider = Provider((ref) => ServicesRepository());

class ServicesRepository {
  final _supabase = Supabase.instance.client;

  Future<List<CategoryModel>> getCategories() async {
    final response = await _supabase.from('categories').select();
    return (response as List)
        .map((json) => CategoryModel.fromJson(json))
        .toList();
  }

  // NUEVO: Crear un trabajo
  Future<void> createJob({
    required String categoryId,
    required String title,
    required String description,
    required double budget,
  }) async {
    final userId = _supabase.auth.currentUser!.id;
    await _supabase.from('jobs').insert({
      'client_id': userId,
      'category_id': categoryId,
      'title': title,
      'description': description,
      'budget_estimate': budget,
      'status': 'open',
    });
  }
}

final categoriesProvider = FutureProvider<List<CategoryModel>>((ref) async {
  return ref.watch(servicesRepositoryProvider).getCategories();
});
