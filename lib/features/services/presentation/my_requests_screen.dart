import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:app_oficios/core/theme/app_theme.dart';
import 'package:app_oficios/core/utils/ui_utils.dart';
import 'package:app_oficios/features/services/data/jobs_repository.dart';
import 'package:app_oficios/features/services/data/models/job_model.dart';
import 'package:app_oficios/features/services/presentation/view_offers_screen.dart';

class MyRequestsScreen extends ConsumerWidget {
  const MyRequestsScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    return DefaultTabController(
      length: 2,
      child: Scaffold(
        appBar: AppBar(
          title: const Text("Mis Trabajos"),
          backgroundColor: AppTheme.primaryYellow,
          foregroundColor: Colors.black,
          elevation: 0,
          bottom: const TabBar(
            indicatorColor: Colors.black,
            labelColor: Colors.black,
            unselectedLabelColor: Colors.black54,
            // CORRECCIÓN: Agregamos const aquí para limpiar las 4 alertas
            tabs: [
              Tab(text: "ACTIVOS", icon: Icon(Icons.engineering)),
              Tab(text: "HISTORIAL", icon: Icon(Icons.history)),
            ],
          ),
        ),
        body: const TabBarView(
          children: [
            _JobsList(statusFilter: ['open', 'in_progress']),
            _JobsList(statusFilter: ['completed']),
          ],
        ),
      ),
    );
  }
}

class _JobsList extends ConsumerWidget {
  final List<String> statusFilter;
  const _JobsList({required this.statusFilter});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    return StreamBuilder<List<JobModel>>(
      stream: ref.watch(jobsRepositoryProvider).getMyJobs(),
      builder: (context, snapshot) {
        if (snapshot.connectionState == ConnectionState.waiting) {
          return const Center(child: CircularProgressIndicator());
        }

        final allJobs = snapshot.data ?? [];
        final jobs =
            allJobs.where((j) => statusFilter.contains(j.status)).toList();

        if (jobs.isEmpty) {
          return Center(
            child: Column(
              mainAxisAlignment: MainAxisAlignment.center,
              children: [
                Icon(Icons.assignment_outlined,
                    size: 60, color: Colors.grey.withValues(alpha: 0.3)),
                const SizedBox(height: 16),
                const Text("No hay nada por aquí todavía.",
                    style: TextStyle(color: Colors.grey)),
              ],
            ),
          );
        }

        return ListView.builder(
          padding: const EdgeInsets.all(16),
          itemCount: jobs.length,
          itemBuilder: (context, index) {
            final job = jobs[index];
            final isInProgress = job.status == 'in_progress';
            final isCompleted = job.status == 'completed';

            return Card(
              margin: const EdgeInsets.only(bottom: 16),
              shape: RoundedRectangleBorder(
                  borderRadius: BorderRadius.circular(15)),
              child: Column(
                children: [
                  ListTile(
                    title: Text(job.title,
                        style: const TextStyle(fontWeight: FontWeight.bold)),
                    subtitle: Text("Categoría: ${job.category}"),
                    trailing: _buildStatusBadge(job.status),
                    onTap: isCompleted
                        ? null
                        : () {
                            Navigator.push(
                              context,
                              MaterialPageRoute(
                                  builder: (context) =>
                                      ViewOffersScreen(job: job)),
                            );
                          },
                  ),
                  if (isInProgress)
                    Padding(
                      padding: const EdgeInsets.all(12.0),
                      child: SizedBox(
                        width: double.infinity,
                        child: ElevatedButton(
                          onPressed: () =>
                              _showRatingDialog(context, ref, job.id),
                          style: ElevatedButton.styleFrom(
                            backgroundColor: Colors.green,
                            foregroundColor: Colors.white,
                            shape: RoundedRectangleBorder(
                                borderRadius: BorderRadius.circular(10)),
                          ),
                          child: const Text("MARCAR COMO FINALIZADO"),
                        ),
                      ),
                    ),
                  if (isCompleted)
                    const Padding(
                      padding: EdgeInsets.only(bottom: 12),
                      child: Text("✨ ¡Servicio completado!",
                          style: TextStyle(
                              color: Colors.green,
                              fontSize: 12,
                              fontWeight: FontWeight.bold)),
                    ),
                ],
              ),
            );
          },
        );
      },
    );
  }

  Widget _buildStatusBadge(String status) {
    Color color = Colors.orange;
    String text = "Buscando";

    if (status == 'in_progress') {
      color = Colors.blue;
      text = "En curso";
    } else if (status == 'completed') {
      color = Colors.green;
      text = "Terminado";
    }

    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 4),
      decoration: BoxDecoration(
        color: color.withValues(alpha: 0.1),
        borderRadius: BorderRadius.circular(10),
        border: Border.all(color: color),
      ),
      child: Text(text,
          style: TextStyle(
              color: color, fontSize: 11, fontWeight: FontWeight.bold)),
    );
  }

  void _showRatingDialog(BuildContext context, WidgetRef ref, String jobId) {
    final commentController = TextEditingController();
    int localRating = 5;

    showDialog(
      context: context,
      barrierDismissible: false,
      builder: (context) => StatefulBuilder(
        builder: (context, setState) => AlertDialog(
          shape:
              RoundedRectangleBorder(borderRadius: BorderRadius.circular(20)),
          title: const Text("Califica el servicio"),
          content: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              const Text("¿Cómo fue tu experiencia con el profesional?"),
              const SizedBox(height: 16),
              Row(
                mainAxisAlignment: MainAxisAlignment.center,
                children: List.generate(5, (index) {
                  return IconButton(
                    icon: Icon(
                      index < localRating ? Icons.star : Icons.star_border,
                      color: Colors.amber,
                      size: 32,
                    ),
                    onPressed: () => setState(() => localRating = index + 1),
                  );
                }),
              ),
              const SizedBox(height: 16),
              TextField(
                controller: commentController,
                decoration: const InputDecoration(
                  hintText: "Escribe un comentario opcional...",
                  border: OutlineInputBorder(),
                ),
                maxLines: 2,
              ),
            ],
          ),
          actions: [
            TextButton(
                onPressed: () => Navigator.pop(context),
                child: const Text("CANCELAR",
                    style: TextStyle(color: Colors.grey))),
            ElevatedButton(
              onPressed: () async {
                try {
                  await ref.read(jobsRepositoryProvider).completeJob(
                        jobId: jobId,
                        rating: localRating,
                        review: commentController.text,
                      );
                  if (context.mounted) {
                    Navigator.pop(context);
                    UIUtils.showSnackBar(
                        context, "¡Gracias por tu calificación!",
                        isError: false);
                  }
                } catch (e) {
                  if (context.mounted) {
                    UIUtils.showSnackBar(context, "Error: $e");
                  }
                }
              },
              style: ElevatedButton.styleFrom(
                backgroundColor: Colors.black,
                foregroundColor: Colors.white,
                shape: RoundedRectangleBorder(
                    borderRadius: BorderRadius.circular(10)),
              ),
              child: const Text("FINALIZAR"),
            ),
          ],
        ),
      ),
    );
  }
}
