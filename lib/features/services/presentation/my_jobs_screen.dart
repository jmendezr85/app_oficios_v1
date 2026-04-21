import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:supabase_flutter/supabase_flutter.dart';
import 'package:app_oficios/core/theme/app_theme.dart';
import 'package:app_oficios/core/utils/ui_utils.dart';
import 'package:url_launcher/url_launcher.dart';

class MyJobsScreen extends ConsumerWidget {
  const MyJobsScreen({super.key});

  Future<void> _finishJob(BuildContext context, String jobId) async {
    try {
      await Supabase.instance.client
          .from('jobs')
          .update({'status': 'completed'}).eq('id', jobId);

      if (context.mounted) {
        UIUtils.showSnackBar(context, "¡Trabajo finalizado!", isError: false);
      }
    } catch (e) {
      if (context.mounted) {
        UIUtils.showSnackBar(context, "Error: $e");
      }
    }
  }

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final userId = Supabase.instance.client.auth.currentUser?.id;

    return Scaffold(
      backgroundColor: const Color(0xFFF8F9FA),
      appBar: AppBar(
        title: const Text("Mis Labores Activas",
            style: TextStyle(color: Colors.black, fontWeight: FontWeight.bold)),
        backgroundColor: AppTheme.primaryYellow,
        elevation: 0,
      ),
      // IMPORTANTE: Definimos el tipo <List<Map<String, dynamic>>>
      body: StreamBuilder<List<Map<String, dynamic>>>(
        stream: Supabase.instance.client
            .from('jobs')
            .stream(primaryKey: ['id']).eq('professional_id', userId ?? ''),
        builder: (context, snapshot) {
          if (snapshot.connectionState == ConnectionState.waiting) {
            return const Center(
                child:
                    CircularProgressIndicator(color: AppTheme.primaryYellow));
          }

          // Ahora snapshot.data se reconoce como una lista
          final allJobs = snapshot.data ?? [];
          // Filtramos los que están en progreso manualmente para evitar errores de SupabaseStreamBuilder
          final jobs =
              allJobs.where((j) => j['status'] == 'in_progress').toList();

          if (jobs.isEmpty) {
            return Center(
              child: Column(
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  Icon(Icons.assignment_turned_in_outlined,
                      size: 80, color: Colors.grey.withValues(alpha: 0.3)),
                  const SizedBox(height: 16),
                  const Text("No tienes labores pendientes.",
                      style: TextStyle(color: Colors.grey, fontSize: 16)),
                ],
              ),
            );
          }

          return ListView.builder(
            padding: const EdgeInsets.all(16),
            itemCount: jobs.length,
            itemBuilder: (context, index) {
              final job = jobs[index];
              return Card(
                elevation: 0,
                shape: RoundedRectangleBorder(
                  borderRadius: BorderRadius.circular(20),
                  side: BorderSide(color: Colors.grey.withValues(alpha: 0.1)),
                ),
                margin: const EdgeInsets.only(bottom: 16),
                child: Padding(
                  padding: const EdgeInsets.all(16),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Row(
                        children: [
                          Container(
                            padding: const EdgeInsets.all(10),
                            decoration: BoxDecoration(
                              color:
                                  AppTheme.primaryYellow.withValues(alpha: 0.2),
                              shape: BoxShape.circle,
                            ),
                            child: const Icon(Icons.handyman,
                                color: Colors.black, size: 20),
                          ),
                          const SizedBox(width: 12),
                          Expanded(
                            child: Column(
                              crossAxisAlignment: CrossAxisAlignment.start,
                              children: [
                                Text(job['title'] ?? 'Sin título',
                                    style: const TextStyle(
                                        fontWeight: FontWeight.bold,
                                        fontSize: 16)),
                                const Text("En ejecución",
                                    style: TextStyle(
                                        fontSize: 12, color: Colors.blue)),
                              ],
                            ),
                          ),
                        ],
                      ),
                      const SizedBox(height: 15),
                      Text(job['description'] ?? '',
                          maxLines: 2,
                          overflow: TextOverflow.ellipsis,
                          style: TextStyle(color: Colors.grey[700])),
                      const Divider(height: 30),
                      Row(
                        children: [
                          Expanded(
                            child: OutlinedButton.icon(
                              onPressed: () {
                                _contactClient(context, job['client_id']);
                              },
                              icon: const Icon(Icons.chat_bubble_outline,
                                  size: 18),
                              label: const Text("CONTACTAR"),
                              style: OutlinedButton.styleFrom(
                                foregroundColor: Colors.black,
                                shape: RoundedRectangleBorder(
                                    borderRadius: BorderRadius.circular(10)),
                              ),
                            ),
                          ),
                          const SizedBox(width: 12),
                          Expanded(
                            child: ElevatedButton(
                              onPressed: () => _finishJob(context, job['id']),
                              style: ElevatedButton.styleFrom(
                                backgroundColor: Colors.black,
                                foregroundColor: Colors.white,
                                shape: RoundedRectangleBorder(
                                    borderRadius: BorderRadius.circular(10)),
                              ),
                              child: const Text("FINALIZAR"),
                            ),
                          ),
                        ],
                      ),
                    ],
                  ),
                ),
              );
            },
          );
        },
      ),
    );
  }

  Future<void> _contactClient(BuildContext context, String clientId) async {
    try {
      final profile = await Supabase.instance.client
          .from('profiles')
          .select('phone')
          .eq('id', clientId)
          .single();

      final phone = profile['phone']?.toString().replaceAll(RegExp(r'\D'), '');
      if (phone == null || phone.isEmpty) {
        throw "El cliente no tiene teléfono.";
      }

      final url = Uri.parse("https://wa.me/$phone");
      if (await canLaunchUrl(url)) {
        await launchUrl(url, mode: LaunchMode.externalApplication);
      }
    } catch (e) {
      if (context.mounted) {
        UIUtils.showSnackBar(context, e.toString());
      }
    }
  }
}
