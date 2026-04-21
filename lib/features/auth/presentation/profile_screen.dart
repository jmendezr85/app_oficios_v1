import 'dart:io';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:image_picker/image_picker.dart';
import 'package:supabase_flutter/supabase_flutter.dart';

// Importaciones de tu proyecto
import 'package:app_oficios/core/theme/app_theme.dart';
import 'package:app_oficios/core/utils/ui_utils.dart';
import 'package:app_oficios/features/auth/data/auth_repository.dart';
import 'package:app_oficios/features/auth/data/models/profile_model.dart';
import 'package:app_oficios/features/auth/presentation/edit_profile_screen.dart';

class ProfileScreen extends ConsumerStatefulWidget {
  const ProfileScreen({super.key});

  @override
  ConsumerState<ProfileScreen> createState() => _ProfileScreenState();
}

class _ProfileScreenState extends ConsumerState<ProfileScreen> {
  /// Lógica para cambiar entre Modo Cliente y Modo Profesional
  Future<void> _toggleProfessionalMode(String currentType) async {
    final newType = currentType == 'pro' ? 'client' : 'pro';

    try {
      await Supabase.instance.client
          .from('profiles')
          .update({'user_type': newType}).eq(
              'id', Supabase.instance.client.auth.currentUser!.id);

      // Refrescamos el provider para que toda la app (incluida MainScreen) se actualice
      ref.invalidate(profileProvider);

      if (mounted) {
        UIUtils.showSnackBar(context,
            "Modo ${newType == 'pro' ? 'Profesional' : 'Cliente'} activado",
            isError: false);
      }
    } catch (e) {
      if (mounted) {
        UIUtils.showSnackBar(context, "Error al cambiar de modo: $e");
      }
    }
  }

  /// Lógica para seleccionar una imagen de la galería y subirla a Supabase Storage
  Future<void> _pickAndUploadImage() async {
    final picker = ImagePicker();
    // Bajamos la calidad al 50% para que la subida sea rápida
    final XFile? image =
        await picker.pickImage(source: ImageSource.gallery, imageQuality: 50);

    if (image != null) {
      if (!mounted) return;
      UIUtils.showSnackBar(context, "Actualizando foto de perfil...",
          isError: false);

      try {
        final url = await ref
            .read(authRepositoryProvider)
            .uploadAvatar(File(image.path));

        if (url != null) {
          ref.invalidate(profileProvider); // Forzamos la recarga de la UI
        }
      } catch (e) {
        if (mounted) UIUtils.showSnackBar(context, "Error al subir la imagen");
      }
    }
  }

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
    // Escuchamos el perfil de forma reactiva
    final profileAsync = ref.watch(profileProvider);

    return Scaffold(
      backgroundColor: const Color(0xFFF5F5F5),
      appBar: AppBar(
        title: const Text("Mi Cuenta",
            style: TextStyle(fontWeight: FontWeight.bold)),
        backgroundColor: AppTheme.primaryYellow,
        foregroundColor: Colors.black,
        elevation: 0,
      ),
      body: profileAsync.when(
        loading: () =>
            const Center(child: CircularProgressIndicator(color: Colors.black)),
        error: (err, stack) =>
            Center(child: Text("Error al cargar perfil: $err")),
        data: (profile) => SingleChildScrollView(
          child: Column(
            children: [
              _buildHeader(profile),
              const SizedBox(height: 20),
              _buildSectionTitle("CONFIGURACIÓN DE ROL"),
              Container(
                margin: const EdgeInsets.symmetric(horizontal: 20, vertical: 4),
                decoration: BoxDecoration(
                  color: Colors.white,
                  borderRadius: BorderRadius.circular(15),
                  border: profile?.userType == 'pro'
                      ? Border.all(color: AppTheme.primaryYellow, width: 2)
                      : null,
                ),
                child: SwitchListTile(
                  secondary: Icon(
                    profile?.userType == 'pro'
                        ? Icons.verified_user
                        : Icons.person_outline,
                    color: profile?.userType == 'pro'
                        ? Colors.orange
                        : Colors.grey,
                  ),
                  title: const Text("Modo Profesional",
                      style: TextStyle(fontWeight: FontWeight.bold)),
                  subtitle: Text(profile?.userType == 'pro'
                      ? "Puedes recibir solicitudes y enviar ofertas"
                      : "Activa para trabajar en la plataforma"),
                  value: profile?.userType == 'pro',
                  activeThumbColor:
                      AppTheme.primaryYellow, // Corregido: parámetro de 2026
                  onChanged: (val) =>
                      _toggleProfessionalMode(profile?.userType ?? 'client'),
                ),
              ),
              const SizedBox(height: 20),
              _buildSectionTitle("MI ACTIVIDAD"),
              _buildOption(Icons.history, "Historial de servicios", () {}),
              _buildOption(Icons.star_outline, "Mis calificaciones", () {}),
              const SizedBox(height: 20),
              _buildSectionTitle("AJUSTES DE CUENTA"),
              _buildOption(Icons.person_outline, "Editar datos personales",
                  () async {
                if (profile != null) {
                  await Navigator.push(
                    context,
                    MaterialPageRoute(
                        builder: (context) =>
                            EditProfileScreen(profile: profile)),
                  );
                  ref.invalidate(profileProvider);
                }
              }),
              _buildOption(Icons.notifications_none, "Notificaciones", () {}),
              const SizedBox(height: 30),
              _buildLogoutButton(),
              const SizedBox(height: 20),
              const Text("Versión 1.0.0",
                  style: TextStyle(color: Colors.grey, fontSize: 12)),
              const SizedBox(height: 20),
            ],
          ),
        ),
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
          Stack(
            children: [
              CircleAvatar(
                radius: 50,
                backgroundColor: Colors.white,
                // Si existe avatarUrl, mostramos la imagen de Supabase
                backgroundImage: (profile?.avatarUrl != null &&
                        profile!.avatarUrl!.isNotEmpty)
                    ? NetworkImage(profile.avatarUrl!)
                    : null,
                child: (profile?.avatarUrl == null ||
                        profile!.avatarUrl!.isEmpty)
                    ? const Icon(Icons.person, size: 50, color: Colors.black)
                    : null,
              ),
              Positioned(
                bottom: 0,
                right: 0,
                child: GestureDetector(
                  onTap: _pickAndUploadImage,
                  child: Container(
                    padding: const EdgeInsets.all(8),
                    decoration: const BoxDecoration(
                      color: Colors.black,
                      shape: BoxShape.circle,
                    ),
                    child: const Icon(Icons.camera_alt,
                        color: Colors.white, size: 18),
                  ),
                ),
              ),
            ],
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
      padding: const EdgeInsets.symmetric(horizontal: 24, vertical: 8),
      child: Align(
        alignment: Alignment.centerLeft,
        child: Text(title,
            style: const TextStyle(
                fontSize: 12, fontWeight: FontWeight.bold, color: Colors.grey)),
      ),
    );
  }

  Widget _buildOption(IconData icon, String title, VoidCallback onTap) {
    return Container(
      margin: const EdgeInsets.symmetric(horizontal: 20, vertical: 4),
      decoration: BoxDecoration(
          color: Colors.white, borderRadius: BorderRadius.circular(12)),
      child: ListTile(
        leading: Icon(icon, color: Colors.black87, size: 22),
        title: Text(title, style: const TextStyle(fontSize: 15)),
        trailing: const Icon(Icons.chevron_right, size: 18),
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
          icon: const Icon(Icons.logout, color: Colors.red, size: 20),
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
