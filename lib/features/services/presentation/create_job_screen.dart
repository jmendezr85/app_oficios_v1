import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:supabase_flutter/supabase_flutter.dart';
import 'package:app_oficios/core/theme/app_theme.dart';
import 'package:app_oficios/core/utils/ui_utils.dart';
import 'package:app_oficios/features/services/data/jobs_repository.dart';
import 'package:app_oficios/features/services/data/models/job_model.dart'; // IMPORTANTE

class CreateJobScreen extends ConsumerStatefulWidget {
  const CreateJobScreen({super.key});

  @override
  ConsumerState<CreateJobScreen> createState() => _CreateJobScreenState();
}

class _CreateJobScreenState extends ConsumerState<CreateJobScreen> {
  final _formKey = GlobalKey<FormState>();
  final _titleController = TextEditingController();
  final _descriptionController = TextEditingController();
  String _selectedCategory = 'Plomería';
  bool _isLoading = false;

  final List<String> _categories = [
    'Plomería',
    'Electricidad',
    'Limpieza',
    'Pintura',
    'Carpintería',
    'Otras reparaciones'
  ];

  Future<void> _submitJob() async {
    if (!_formKey.currentState!.validate()) return;

    setState(() => _isLoading = true);

    try {
      final userId = Supabase.instance.client.auth.currentUser?.id;

      if (userId == null) throw 'No se encontró sesión de usuario';

      // --- CORRECCIÓN AQUÍ: Creamos el objeto JobModel primero ---
      final newJob = JobModel(
        id: '', // Supabase generará el UUID automáticamente
        clientId: userId,
        title: _titleController.text.trim(),
        description: _descriptionController.text.trim(),
        category: _selectedCategory,
        status: 'open',
        createdAt: DateTime.now(),
      );

      // Ahora enviamos el objeto completo al repositorio
      await ref.read(jobsRepositoryProvider).createJob(newJob);

      if (mounted) {
        UIUtils.showSnackBar(context, "¡Trabajo publicado con éxito!",
            isError: false);
        Navigator.pop(context);
      }
    } catch (e) {
      if (mounted) {
        UIUtils.showSnackBar(context, "Error al publicar: $e");
      }
    } finally {
      if (mounted) {
        setState(() => _isLoading = false);
      }
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text("Nueva Solicitud"),
        backgroundColor: AppTheme.primaryYellow,
        foregroundColor: Colors.black,
      ),
      body: Padding(
        padding: const EdgeInsets.all(20.0),
        child: Form(
          key: _formKey,
          child: SingleChildScrollView(
            child: Column(
              children: [
// ... dentro del build de CreateJobScreen
                DropdownButtonFormField<String>(
                  initialValue:
                      _selectedCategory, // CAMBIO AQUÍ: de 'value' a 'initialValue'
                  decoration: const InputDecoration(
                    labelText: "Categoría",
                    border: OutlineInputBorder(),
                  ),
                  items: _categories
                      .map((c) => DropdownMenuItem(
                            value:
                                c, // OJO: El 'value' dentro de DropdownMenuItem SÍ se queda igual
                            child: Text(c),
                          ))
                      .toList(),
                  onChanged: (val) {
                    setState(() {
                      _selectedCategory = val!;
                    });
                  },
                ),
                const SizedBox(height: 20),
                TextFormField(
                  controller: _titleController,
                  decoration: const InputDecoration(
                    labelText: "Título del problema",
                    hintText: "Ej: Gotera en el lavaplatos",
                  ),
                  validator: (val) => val!.isEmpty ? "Ingresa un título" : null,
                ),
                const SizedBox(height: 20),
                TextFormField(
                  controller: _descriptionController,
                  maxLines: 4,
                  decoration: const InputDecoration(
                    labelText: "Descripción detallada",
                    hintText: "Explica qué necesitas exactamente...",
                  ),
                  validator: (val) =>
                      val!.isEmpty ? "Ingresa una descripción" : null,
                ),
                const SizedBox(height: 40),
                SizedBox(
                  width: double.infinity,
                  height: 50,
                  child: ElevatedButton(
                    onPressed: _isLoading ? null : _submitJob,
                    style: ElevatedButton.styleFrom(
                      backgroundColor: Colors.black,
                      foregroundColor: Colors.white,
                    ),
                    child: _isLoading
                        ? const CircularProgressIndicator(color: Colors.white)
                        : const Text("PUBLICAR SOLICITUD"),
                  ),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}
