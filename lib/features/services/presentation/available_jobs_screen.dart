import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:supabase_flutter/supabase_flutter.dart';
import 'package:app_oficios/core/theme/app_theme.dart';
import 'package:app_oficios/features/services/data/jobs_repository.dart';
import 'package:app_oficios/features/services/data/models/job_model.dart';
import 'package:app_oficios/features/services/presentation/send_offer_screen.dart';

class AvailableJobsScreen extends ConsumerStatefulWidget {
  const AvailableJobsScreen({super.key});

  @override
  ConsumerState<AvailableJobsScreen> createState() =>
      _AvailableJobsScreenState();
}

class _AvailableJobsScreenState extends ConsumerState<AvailableJobsScreen> {
  // Estado para el filtro de categorías
  String _selectedCategory = 'Todas';

  final List<String> _categories = [
    'Todas',
    'Plomería',
    'Electricidad',
    'Limpieza',
    'Pintura',
    'Carpintería'
  ];

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: const Color(0xFFF5F5F5), // Fondo gris suave
      appBar: AppBar(
        title: const Text(
          "Trabajos Disponibles",
          style: TextStyle(fontWeight: FontWeight.w900, fontSize: 22),
        ),
        backgroundColor: AppTheme.primaryYellow,
        foregroundColor: Colors.black,
        elevation: 0,
        actions: [
          IconButton(
            icon: const Icon(Icons.logout_rounded),
            onPressed: () => Supabase.instance.client.auth.signOut(),
          )
        ],
      ),
      body: Column(
        children: [
          // SECCIÓN DE FILTROS (Cabecera amarilla redondeada)
          Container(
            width: double.infinity,
            decoration: const BoxDecoration(
              color: AppTheme.primaryYellow,
              borderRadius: BorderRadius.only(
                bottomLeft: Radius.circular(25),
                bottomRight: Radius.circular(25),
              ),
            ),
            padding: const EdgeInsets.only(bottom: 20, top: 5),
            child: SingleChildScrollView(
              scrollDirection: Axis.horizontal,
              padding: const EdgeInsets.symmetric(horizontal: 16),
              child: Row(
                children: _categories.map((cat) {
                  final isSelected = _selectedCategory == cat;
                  return Padding(
                    padding: const EdgeInsets.only(right: 10),
                    child: ChoiceChip(
                      label: Text(cat),
                      selected: isSelected,
                      onSelected: (selected) {
                        setState(() {
                          _selectedCategory = cat;
                        });
                      },
                      selectedColor: Colors.black,
                      backgroundColor: Colors.white.withValues(alpha: 0.3),
                      labelStyle: TextStyle(
                        color: isSelected ? Colors.white : Colors.black,
                        fontWeight: FontWeight.bold,
                      ),
                      shape: RoundedRectangleBorder(
                        borderRadius: BorderRadius.circular(12),
                      ),
                      side: BorderSide.none,
                      showCheckmark: false,
                    ),
                  );
                }).toList(),
              ),
            ),
          ),

          // LISTADO DE TRABAJOS
          Expanded(
            child: StreamBuilder<List<JobModel>>(
              stream: ref.watch(jobsRepositoryProvider).getAvailableJobs(),
              builder: (context, snapshot) {
                if (snapshot.connectionState == ConnectionState.waiting) {
                  return const Center(
                    child: CircularProgressIndicator(color: Colors.black),
                  );
                }

                if (snapshot.hasError) {
                  return Center(child: Text("Error: ${snapshot.error}"));
                }

                final myId = Supabase.instance.client.auth.currentUser?.id;
                var jobs =
                    snapshot.data?.where((j) => j.clientId != myId).toList() ??
                        [];

                // Filtrado por categoría
                if (_selectedCategory != 'Todas') {
                  jobs = jobs
                      .where((j) => j.category == _selectedCategory)
                      .toList();
                }

                if (jobs.isEmpty) {
                  return _buildEmptyState();
                }

                return ListView.builder(
                  padding: const EdgeInsets.fromLTRB(16, 20, 16, 16),
                  itemCount: jobs.length,
                  itemBuilder: (context, index) {
                    return _buildJobCard(context, jobs[index]);
                  },
                );
              },
            ),
          ),
        ],
      ),
    );
  }

  // WIDGET DE TARJETA REDISEÑADA
  Widget _buildJobCard(BuildContext context, JobModel job) {
    return Container(
      margin: const EdgeInsets.only(bottom: 18),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(20),
        boxShadow: [
          BoxShadow(
            color: Colors.black.withValues(alpha: 0.08),
            blurRadius: 15,
            offset: const Offset(0, 8),
          ),
        ],
      ),
      child: Material(
        color: Colors.transparent,
        child: InkWell(
          borderRadius: BorderRadius.circular(20),
          onTap: () {
            Navigator.push(
              context,
              MaterialPageRoute(
                builder: (context) => SendOfferScreen(job: job.toJson()),
              ),
            );
          },
          child: Padding(
            padding: const EdgeInsets.all(20),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Row(
                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                  children: [
                    Container(
                      padding: const EdgeInsets.symmetric(
                          horizontal: 12, vertical: 6),
                      decoration: BoxDecoration(
                        color: AppTheme.primaryYellow.withValues(alpha: 0.2),
                        borderRadius: BorderRadius.circular(10),
                      ),
                      child: Row(
                        children: [
                          Icon(_getCategoryIcon(job.category), size: 16),
                          const SizedBox(width: 6),
                          Text(
                            job.category.toUpperCase(),
                            style: const TextStyle(
                              fontSize: 10,
                              fontWeight: FontWeight.bold,
                            ),
                          ),
                        ],
                      ),
                    ),
                    const Icon(Icons.arrow_forward_ios,
                        size: 14, color: Colors.grey),
                  ],
                ),
                const SizedBox(height: 15),
                Text(
                  job.title,
                  style: const TextStyle(
                      fontSize: 18, fontWeight: FontWeight.bold),
                ),
                const SizedBox(height: 8),
                Text(
                  job.description,
                  maxLines: 2,
                  style: TextStyle(
                    color: Colors.grey[600],
                    fontSize: 14,
                    height: 1.4,
                  ),
                  overflow: TextOverflow.ellipsis,
                ),
                const Divider(height: 30),
                Row(
                  children: [
                    const Icon(Icons.attach_money,
                        color: Colors.green, size: 20),
                    const Text(
                      "Presupuesto: ",
                      style: TextStyle(fontWeight: FontWeight.bold),
                    ),
                    const Text(
                      "A convenir",
                      style: TextStyle(
                        color: Colors.green,
                        fontWeight: FontWeight.bold,
                      ),
                    ),
                    const Spacer(),
                    Text(
                      "Nuevo",
                      style: TextStyle(color: Colors.grey[400], fontSize: 12),
                    ),
                  ],
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }

  Widget _buildEmptyState() {
    return Center(
      child: Column(
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          Icon(Icons.work_off_outlined, size: 100, color: Colors.grey[300]),
          const SizedBox(height: 20),
          Text(
            "No hay trabajos disponibles",
            style: TextStyle(
              color: Colors.grey[400],
              fontSize: 18,
              fontWeight: FontWeight.w500,
            ),
          ),
        ],
      ),
    );
  }

  IconData _getCategoryIcon(String category) {
    switch (category.toLowerCase()) {
      case 'plomería':
        return Icons.water_drop;
      case 'electricidad':
        return Icons.bolt;
      case 'limpieza':
        return Icons.cleaning_services;
      case 'pintura':
        return Icons.format_paint;
      case 'carpintería':
        return Icons.handyman;
      default:
        return Icons.build;
    }
  }
}
