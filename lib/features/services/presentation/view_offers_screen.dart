import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:app_oficios/core/theme/app_theme.dart';
import 'package:app_oficios/core/utils/ui_utils.dart';
import 'package:app_oficios/features/services/data/offers_repository.dart';
import 'package:app_oficios/features/services/data/models/offer_model.dart';
import 'package:app_oficios/features/services/data/models/job_model.dart';
import 'package:url_launcher/url_launcher.dart';
import 'package:supabase_flutter/supabase_flutter.dart';

class ViewOffersScreen extends ConsumerWidget {
  final JobModel job;
  const ViewOffersScreen({super.key, required this.job});

  Future<String> _getProfessionalName(String id) async {
    try {
      final data = await Supabase.instance.client
          .from('profiles')
          .select('full_name')
          .eq('id', id)
          .single();
      return data['full_name'] ?? 'Profesional anónimo';
    } catch (e) {
      return 'Error al cargar nombre';
    }
  }

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    return Scaffold(
      appBar: AppBar(
        title: Text("Ofertas: ${job.title}"),
        backgroundColor: AppTheme.primaryYellow,
        foregroundColor: Colors.black,
      ),
      body: StreamBuilder<List<OfferModel>>(
        stream: ref.watch(offersRepositoryProvider).getOffersForJob(job.id),
        builder: (context, snapshot) {
          if (snapshot.connectionState == ConnectionState.waiting) {
            return const Center(child: CircularProgressIndicator());
          }

          final offers = snapshot.data ?? [];

          if (offers.isEmpty) {
            return const Center(
              child: Column(
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  Icon(
                    Icons.mail_outline,
                    size: 70,
                    color: Color(0xFFE0E0E0), // Gris claro constante
                  ),
                  SizedBox(height: 16),
                  Text("Aún no hay ofertas para este trabajo."),
                ],
              ),
            );
          }

          return ListView.builder(
            padding: const EdgeInsets.all(16),
            itemCount: offers.length,
            itemBuilder: (context, index) {
              final offer = offers[index];
              final isAccepted = offer.status == 'accepted';

              return Card(
                elevation: 4,
                margin: const EdgeInsets.only(bottom: 20),
                shape: RoundedRectangleBorder(
                  borderRadius: BorderRadius.circular(15),
                ),
                child: Padding(
                  padding: const EdgeInsets.all(20.0),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      FutureBuilder<String>(
                        future: _getProfessionalName(offer.professionalId),
                        builder: (context, nameSnapshot) {
                          return Row(
                            children: [
                              const CircleAvatar(
                                backgroundColor: AppTheme.primaryYellow,
                                child: Icon(Icons.person, color: Colors.black),
                              ),
                              const SizedBox(width: 12),
                              Expanded(
                                child: Text(
                                  nameSnapshot.data ?? "Cargando...",
                                  style: const TextStyle(
                                    fontWeight: FontWeight.bold,
                                    fontSize: 16,
                                  ),
                                ),
                              ),
                              Text(
                                "\$${offer.amount.toStringAsFixed(0)}",
                                style: const TextStyle(
                                  fontSize: 20,
                                  fontWeight: FontWeight.bold,
                                  color: Colors.green,
                                ),
                              ),
                            ],
                          );
                        },
                      ),
                      const Divider(height: 30),
                      const Text(
                        "MENSAJE:",
                        style: TextStyle(
                          fontSize: 12,
                          fontWeight: FontWeight.bold,
                          color: Colors.grey,
                        ),
                      ),
                      const SizedBox(height: 5),
                      Text(
                        offer.message,
                        style: const TextStyle(fontSize: 15),
                      ),
                      const SizedBox(height: 25),
                      SizedBox(
                        width: double.infinity,
                        child: isAccepted
                            ? _buildContactActions(context, offer)
                            : (job.status == 'in_progress'
                                ? const Center(
                                    child: Text(
                                      "Ya hay un profesional asignado",
                                      style: TextStyle(color: Colors.grey),
                                    ),
                                  )
                                : _buildAcceptButton(context, ref, offer)),
                      )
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

  Widget _buildAcceptButton(
      BuildContext context, WidgetRef ref, OfferModel offer) {
    return ElevatedButton(
      onPressed: () async {
        try {
          await ref
              .read(offersRepositoryProvider)
              .acceptOffer(offer.id, job.id);
          if (context.mounted) {
            UIUtils.showSnackBar(
              context,
              "¡Oferta aceptada!",
              isError: false,
            );
            Navigator.pop(context);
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
        padding: const EdgeInsets.symmetric(vertical: 15),
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(10)),
      ),
      child: const Text(
        "ACEPTAR OFERTA",
        style: TextStyle(fontWeight: FontWeight.bold),
      ),
    );
  }

  Widget _buildContactActions(BuildContext context, OfferModel offer) {
    return Column(
      children: [
        ElevatedButton.icon(
          onPressed: () async {
            try {
              final profile = await Supabase.instance.client
                  .from('profiles')
                  .select('phone')
                  .eq('id', offer.professionalId)
                  .single();

              final phone = profile['phone']?.toString().replaceAll(' ', '');
              if (phone == null || phone.isEmpty) {
                throw "Sin teléfono registrado";
              }

              final url = Uri.parse('https://wa.me/$phone');
              if (await canLaunchUrl(url)) {
                await launchUrl(url, mode: LaunchMode.externalApplication);
              } else {
                throw "No se pudo abrir WhatsApp";
              }
            } catch (e) {
              if (context.mounted) {
                UIUtils.showSnackBar(context, e.toString());
              }
            }
          },
          icon: const Icon(Icons.chat),
          label: const Text("Chatear por WhatsApp"),
          style: ElevatedButton.styleFrom(
            backgroundColor: const Color(0xFF25D366),
            foregroundColor: Colors.white,
            padding: const EdgeInsets.symmetric(vertical: 15),
            shape:
                RoundedRectangleBorder(borderRadius: BorderRadius.circular(10)),
          ),
        )
      ],
    );
  }
}
