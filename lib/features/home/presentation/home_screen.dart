import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:app_oficios/core/theme/app_theme.dart';
import 'package:app_oficios/core/utils/ui_utils.dart';
import 'package:app_oficios/features/services/presentation/create_job_screen.dart';
import 'package:app_oficios/features/services/presentation/view_offers_screen.dart';
import 'package:app_oficios/features/services/data/jobs_repository.dart';
import 'package:app_oficios/features/notifications/data/notifications_repository.dart';

class HomeScreen extends ConsumerWidget {
  const HomeScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    return Scaffold(
      appBar: AppBar(
        title: const Text("Solicitar Servicio"),
        backgroundColor: AppTheme.primaryYellow,
        foregroundColor: Colors.black,
        elevation: 0,
        actions: [
          // ESCUCHADOR DE NOTIFICACIONES EN TIEMPO REAL
          StreamBuilder<List<Map<String, dynamic>>>(
            stream:
                ref.watch(notificationsRepositoryProvider).getNotifications(),
            builder: (context, snapshot) {
              final notifications = snapshot.data ?? [];
              final unreadCount =
                  notifications.where((n) => n['is_read'] == false).length;

              return Stack(
                alignment: Alignment.center,
                children: [
                  IconButton(
                    icon: const Icon(Icons.notifications_none_outlined),
                    onPressed: () {
                      _showNotificationsPanel(context, notifications, ref);
                    },
                  ),
                  if (unreadCount > 0)
                    Positioned(
                      right: 8,
                      top: 8,
                      child: Container(
                        padding: const EdgeInsets.all(4),
                        decoration: const BoxDecoration(
                            color: Colors.red, shape: BoxShape.circle),
                        constraints:
                            const BoxConstraints(minWidth: 16, minHeight: 16),
                        child: Text(
                          '$unreadCount',
                          style: const TextStyle(
                              color: Colors.white,
                              fontSize: 10,
                              fontWeight: FontWeight.bold),
                          textAlign: TextAlign.center,
                        ),
                      ),
                    ),
                ],
              );
            },
          ),
          const SizedBox(width: 8),
        ],
      ),
      body: SingleChildScrollView(
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            // Encabezado de bienvenida
            Container(
              width: double.infinity,
              padding: const EdgeInsets.all(24),
              decoration: const BoxDecoration(
                color: AppTheme.primaryYellow,
                borderRadius: BorderRadius.only(
                  bottomLeft: Radius.circular(30),
                  bottomRight: Radius.circular(30),
                ),
              ),
              child: const Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    "¡Hola!",
                    style: TextStyle(fontSize: 24, fontWeight: FontWeight.bold),
                  ),
                  SizedBox(height: 8),
                  Text(
                    "¿Qué problema técnico tienes hoy?",
                    style: TextStyle(fontSize: 16),
                  ),
                ],
              ),
            ),

            const Padding(
              padding: EdgeInsets.all(20.0),
              child: Text(
                "Categorías de servicios",
                style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold),
              ),
            ),

            // Cuadrícula de Servicios
            Padding(
              padding: const EdgeInsets.symmetric(horizontal: 20),
              child: GridView.count(
                shrinkWrap: true,
                physics: const NeverScrollableScrollPhysics(),
                crossAxisCount: 2,
                crossAxisSpacing: 16,
                mainAxisSpacing: 16,
                childAspectRatio: 1.2,
                children: [
                  _buildCategoryCard(
                      context, "Plomería", Icons.water_drop, Colors.blue),
                  _buildCategoryCard(
                      context, "Electricidad", Icons.bolt, Colors.orange),
                  _buildCategoryCard(context, "Limpieza",
                      Icons.cleaning_services, Colors.green),
                  _buildCategoryCard(
                      context, "Pintura", Icons.format_paint, Colors.red),
                  _buildCategoryCard(
                      context, "Carpintería", Icons.handyman, Colors.brown),
                  _buildCategoryCard(
                      context, "Otras reparaciones", Icons.build, Colors.grey),
                ],
              ),
            ),
            const SizedBox(height: 30),
          ],
        ),
      ),
    );
  }

  Widget _buildCategoryCard(
      BuildContext context, String title, IconData icon, Color color) {
    return InkWell(
      onTap: () {
        Navigator.push(
          context,
          MaterialPageRoute(builder: (context) => const CreateJobScreen()),
        );
      },
      child: Container(
        decoration: BoxDecoration(
          color: Colors.white,
          borderRadius: BorderRadius.circular(20),
          boxShadow: [
            BoxShadow(
              color: Colors.black.withValues(alpha: 0.05),
              blurRadius: 10,
              offset: const Offset(0, 5),
            ),
          ],
        ),
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Icon(icon, size: 40, color: color),
            const SizedBox(height: 12),
            Text(
              title,
              textAlign: TextAlign.center,
              style: const TextStyle(fontWeight: FontWeight.bold, fontSize: 14),
            ),
          ],
        ),
      ),
    );
  }

  // PANEL DE NOTIFICACIONES (MODAL)
  void _showNotificationsPanel(BuildContext context,
      List<Map<String, dynamic>> notifications, WidgetRef ref) {
    showModalBottomSheet(
      context: context,
      shape: const RoundedRectangleBorder(
          borderRadius: BorderRadius.vertical(top: Radius.circular(20))),
      builder: (context) => Column(
        children: [
          Padding(
            padding: const EdgeInsets.all(20),
            child: Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                const Text("Notificaciones",
                    style:
                        TextStyle(fontSize: 18, fontWeight: FontWeight.bold)),
                if (notifications.isNotEmpty)
                  TextButton(
                    onPressed: () =>
                        ref.read(notificationsRepositoryProvider).clearAll(),
                    child: const Text("Borrar todas",
                        style: TextStyle(color: Colors.red)),
                  ),
              ],
            ),
          ),
          if (notifications.isEmpty)
            const Expanded(
                child: Center(
                    child: Text("No tienes notificaciones todavía.",
                        style: TextStyle(color: Colors.grey)))),
          Expanded(
            child: ListView.builder(
              itemCount: notifications.length,
              itemBuilder: (context, index) {
                final n = notifications[index];
                final bool isRead = n['is_read'] ?? false;
                final String? jobId = n['job_id'];

                return ListTile(
                  leading: CircleAvatar(
                    backgroundColor: isRead
                        ? Colors.grey.shade200
                        : AppTheme.primaryYellow.withValues(alpha: 0.2),
                    child: Icon(Icons.notifications_active_outlined,
                        color: isRead ? Colors.grey : Colors.black),
                  ),
                  title: Text(n['title'] ?? 'Aviso',
                      style: TextStyle(
                          fontWeight:
                              isRead ? FontWeight.normal : FontWeight.bold)),
                  subtitle: Text(n['message'] ?? ''),
                  trailing: !isRead
                      ? const Icon(Icons.circle,
                          color: AppTheme.primaryYellow, size: 12)
                      : null,
                  onTap: () async {
                    // 1. Marcar como leída
                    await ref
                        .read(notificationsRepositoryProvider)
                        .markAsRead(n['id']);

                    // 2. Si no hay jobId, cerramos y avisamos (Notificaciones viejas)
                    if (jobId == null || jobId.isEmpty) {
                      if (context.mounted) {
                        Navigator.pop(context);
                        UIUtils.showSnackBar(context,
                            "Esta notificación no tiene enlace directo.");
                      }
                      return;
                    }

                    // 3. Si hay jobId, buscamos el trabajo
                    final job = await ref
                        .read(jobsRepositoryProvider)
                        .getJobById(jobId);

                    if (context.mounted) {
                      Navigator.pop(context); // Cerramos el panel siempre

                      if (job != null) {
                        // 4. Navegamos a las ofertas del trabajo
                        Navigator.push(
                          context,
                          MaterialPageRoute(
                            builder: (context) => ViewOffersScreen(job: job),
                          ),
                        );
                      } else {
                        UIUtils.showSnackBar(
                            context, "No se encontró el trabajo solicitado.");
                      }
                    }
                  },
                );
              },
            ),
          ),
        ],
      ),
    );
  }
}
