import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:app_oficios/core/theme/app_theme.dart';
import 'package:app_oficios/features/auth/data/auth_repository.dart';
import 'package:app_oficios/features/auth/data/models/profile_model.dart';
import 'package:app_oficios/features/auth/presentation/edit_profile_screen.dart'; // IMPORTANTE

class ProfileScreen extends ConsumerStatefulWidget {
  const ProfileScreen({super.key});

  @override
  ConsumerState<ProfileScreen> createState() => _ProfileScreenState();
}

class _ProfileScreenState extends ConsumerState<ProfileScreen> {
  void _confirmSignOut() {
    showDialog(
      context: context,
      builder: (dialogContext) => AlertDialog(
        title: const Text("Cerrar Sesión"),
        content:
            const Text("¿Estás seguro de que deseas salir de la aplicación?"),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(dialogContext),
            child: const Text("CANCELAR", style: TextStyle(color: Colors.grey)),
          ),
          ElevatedButton(
            onPressed: () async {
              await ref.read(authRepositoryProvider).signOut();
              if (dialogContext.mounted) {
                Navigator.pop(dialogContext);
              }
            },
            style: ElevatedButton.styleFrom(backgroundColor: Colors.red),
            child:
                const Text("SÍ, SALIR", style: TextStyle(color: Colors.white)),
          ),
        ],
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final authRepo = ref.watch(authRepositoryProvider);

    return Scaffold(
      backgroundColor: const Color(0xFFF5F5F5),
      appBar: AppBar(
        title: const Text("Mi Cuenta"),
        backgroundColor: AppTheme.primaryYellow,
        foregroundColor: Colors.black,
        elevation: 0,
      ),
      body: FutureBuilder<ProfileModel?>(
        future: authRepo.getMyProfile(),
        builder: (context, snapshot) {
          if (snapshot.connectionState == ConnectionState.waiting) {
            return const Center(child: CircularProgressIndicator());
          }

          final profile = snapshot.data;

          return SingleChildScrollView(
            child: Column(
              children: [
                _buildHeader(profile),
                const SizedBox(height: 20),
                _buildSectionTitle("MI ACTIVIDAD"),
                _buildOption(Icons.history, "Historial de servicios", () {}),
                _buildOption(Icons.star_outline, "Mis calificaciones", () {}),
                const SizedBox(height: 20),
                _buildSectionTitle("AJUSTES Y AYUDA"),

                // --- AQUÍ ESTABA EL ERROR: OPCIÓN EDITAR PERFIL ---
                _buildOption(Icons.person_outline, "Editar perfil", () async {
                  if (profile != null) {
                    final result = await Navigator.push(
                      context,
                      MaterialPageRoute(
                        builder: (context) =>
                            EditProfileScreen(profile: profile),
                      ),
                    );

                    // Si se editó con éxito, refrescamos los datos
                    if (result == true) {
                      setState(() {});
                    }
                  }
                }),

                _buildOption(Icons.notifications_none, "Notificaciones", () {}),
                _buildOption(Icons.help_outline, "Soporte técnico", () {}),
                _buildOption(Icons.info_outline, "Sobre la aplicación", () {}),
                const SizedBox(height: 30),
                _buildLogoutButton(),
                const SizedBox(height: 30),
                const Text("Versión 1.0.0",
                    style: TextStyle(color: Colors.grey, fontSize: 12)),
                const SizedBox(height: 20),
              ],
            ),
          );
        },
      ),
    );
  }

  Widget _buildHeader(ProfileModel? profile) {
    return Container(
      width: double.infinity,
      padding: const EdgeInsets.all(24),
      decoration: const BoxDecoration(
        color: AppTheme.primaryYellow,
        borderRadius: BorderRadius.only(
          bottomLeft: Radius.circular(30),
          bottomRight: Radius.circular(30),
        ),
      ),
      child: Column(
        children: [
          const CircleAvatar(
            radius: 45,
            backgroundColor: Colors.white,
            child: Icon(Icons.person, size: 50, color: Colors.black),
          ),
          const SizedBox(height: 16),
          Text(
            profile?.fullName ?? "Usuario",
            style: const TextStyle(fontSize: 22, fontWeight: FontWeight.bold),
          ),
          Text(
            profile?.phone ?? "Sin teléfono registrado",
            style: const TextStyle(color: Colors.black54),
          ),
        ],
      ),
    );
  }

  Widget _buildSectionTitle(String title) {
    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 10),
      child: Align(
        alignment: Alignment.centerLeft,
        child: Text(
          title,
          style: const TextStyle(
              fontSize: 13, fontWeight: FontWeight.bold, color: Colors.grey),
        ),
      ),
    );
  }

  Widget _buildOption(IconData icon, String title, VoidCallback onTap) {
    return Container(
      margin: const EdgeInsets.symmetric(horizontal: 20, vertical: 4),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(12),
      ),
      child: ListTile(
        leading: Icon(icon, color: Colors.black87),
        title: Text(title, style: const TextStyle(fontSize: 15)),
        trailing: const Icon(Icons.chevron_right, size: 20),
        onTap: onTap,
      ),
    );
  }

  Widget _buildLogoutButton() {
    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: 20),
      child: SizedBox(
        width: double.infinity,
        child: TextButton.icon(
          onPressed: _confirmSignOut,
          icon: const Icon(Icons.logout, color: Colors.red),
          label: const Text("CERRAR SESIÓN",
              style: TextStyle(color: Colors.red, fontWeight: FontWeight.bold)),
          style: TextButton.styleFrom(
            padding: const EdgeInsets.symmetric(vertical: 15),
            backgroundColor: Colors.red.withValues(alpha: 0.05),
            shape:
                RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
          ),
        ),
      ),
    );
  }
}
