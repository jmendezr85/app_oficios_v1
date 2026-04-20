import 'package:flutter/material.dart';
import 'package:supabase_flutter/supabase_flutter.dart';
import 'package:app_oficios/core/theme/app_theme.dart';

class MyJobsScreen extends StatelessWidget {
  const MyJobsScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final userId = Supabase.instance.client.auth.currentUser?.id;

    return Scaffold(
      appBar: AppBar(title: const Text("Mis Solicitudes")),
      body: StreamBuilder(
        // Escuchamos en tiempo real los trabajos de este cliente
        stream: Supabase.instance.client
            .from('jobs')
            .stream(primaryKey: ['id']).eq('client_id', userId ?? ''),
        builder: (context, snapshot) {
          if (!snapshot.hasData) {
            return const Center(child: CircularProgressIndicator());
          }

          final jobs = snapshot.data!;

          if (jobs.isEmpty) {
            return const Center(
                child: Text("Aún no tienes solicitudes publicadas."));
          }

          return ListView.builder(
            itemCount: jobs.length,
            itemBuilder: (context, index) {
              final job = jobs[index];
              return Card(
                margin: const EdgeInsets.all(10),
                child: ListTile(
                  leading: const CircleAvatar(
                      backgroundColor: AppTheme.primaryYellow,
                      child: Icon(Icons.work, color: Colors.black)),
                  title: Text(job['title'],
                      style: const TextStyle(fontWeight: FontWeight.bold)),
                  subtitle: Text(job['description']),
                  trailing: Container(
                    padding:
                        const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
                    decoration: BoxDecoration(
                      color: job['status'] == 'open'
                          ? Colors.green.withValues(alpha: 0.1)
                          : Colors.blue.withValues(alpha: 0.1),
                      borderRadius: BorderRadius.circular(8),
                    ),
                    child: Text(
                      job['status'].toString().toUpperCase(),
                      style: const TextStyle(
                          fontSize: 10, fontWeight: FontWeight.bold),
                    ),
                  ),
                ),
              );
            },
          );
        },
      ),
    );
  }
}
