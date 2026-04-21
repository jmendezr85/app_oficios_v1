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

  // Mejoramos esto: Agregamos caché simple para no pedir el mismo nombre varias veces
  static final Map<String, String> _nameCache = {};

  Future<String> _getProfessionalName(String id) async {
    if (_nameCache.containsKey(id)) return _nameCache[id]!;

    try {
      final data = await Supabase.instance.client
          .from('profiles')
          .select('full_name')
          .eq('id', id)
          .single();
      final name = data['full_name'] ?? 'Profesional';
      _nameCache[id] = name;
      return name;
    } catch (e) {
      return 'Profesional';
    }
  }

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    return Scaffold(
      backgroundColor: const Color(0xFFF8F9FA),
      appBar: AppBar(
        title: Text("Ofertas para: ${job.title}",
            style: const TextStyle(fontSize: 18, fontWeight: FontWeight.bold)),
        backgroundColor: Colors.white,
        foregroundColor: Colors.black,
        elevation: 0,
      ),
      body: Column(
        children: [
          // Resumen rápido del trabajo en la parte superior
          Container(
            width: double.infinity,
            padding: const EdgeInsets.all(16),
            color: AppTheme.primaryYellow.withValues(alpha: 0.1),
            child: Text(
              "Estado actual: ${job.status.toUpperCase()}",
              textAlign: TextAlign.center,
              style: const TextStyle(fontWeight: FontWeight.bold, fontSize: 13),
            ),
          ),
          Expanded(
            child: StreamBuilder<List<OfferModel>>(
              stream:
                  ref.watch(offersRepositoryProvider).getOffersForJob(job.id),
              builder: (context, snapshot) {
                if (snapshot.connectionState == ConnectionState.waiting) {
                  return const Center(
                      child: CircularProgressIndicator(
                          color: AppTheme.primaryYellow));
                }

                final offers = snapshot.data ?? [];

                if (offers.isEmpty) {
                  return Center(
                    child: Column(
                      mainAxisAlignment: MainAxisAlignment.center,
                      children: [
                        Icon(Icons.hourglass_empty,
                            size: 80,
                            color: Colors.grey.withValues(alpha: 0.3)),
                        const SizedBox(height: 16),
                        const Text("Esperando propuestas...",
                            style: TextStyle(color: Colors.grey, fontSize: 16)),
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

                    return Container(
                      margin: const EdgeInsets.only(bottom: 16),
                      decoration: BoxDecoration(
                        color: Colors.white,
                        borderRadius: BorderRadius.circular(20),
                        boxShadow: [
                          BoxShadow(
                            color: Colors.black.withValues(alpha: 0.05),
                            blurRadius: 10,
                            offset: const Offset(0, 4),
                          )
                        ],
                        border: isAccepted
                            ? Border.all(color: Colors.green, width: 2)
                            : null,
                      ),
                      child: ClipRRect(
                        borderRadius: BorderRadius.circular(20),
                        child: Column(
                          children: [
                            if (isAccepted)
                              Container(
                                width: double.infinity,
                                color: Colors.green,
                                padding:
                                    const EdgeInsets.symmetric(vertical: 4),
                                child: const Text("PROFESIONAL SELECCIONADO",
                                    textAlign: TextAlign.center,
                                    style: TextStyle(
                                        color: Colors.white,
                                        fontSize: 10,
                                        fontWeight: FontWeight.bold)),
                              ),
                            Padding(
                              padding: const EdgeInsets.all(20),
                              child: Column(
                                crossAxisAlignment: CrossAxisAlignment.start,
                                children: [
                                  Row(
                                    children: [
                                      CircleAvatar(
                                        radius: 25,
                                        backgroundColor: AppTheme.primaryYellow
                                            .withValues(alpha: 0.2),
                                        child: const Icon(Icons.person,
                                            color: Colors.black),
                                      ),
                                      const SizedBox(width: 15),
                                      Expanded(
                                        child: Column(
                                          crossAxisAlignment:
                                              CrossAxisAlignment.start,
                                          children: [
                                            FutureBuilder<String>(
                                              future: _getProfessionalName(
                                                  offer.professionalId),
                                              builder: (context, res) => Text(
                                                res.data ?? "Cargando...",
                                                style: const TextStyle(
                                                    fontWeight: FontWeight.bold,
                                                    fontSize: 17),
                                              ),
                                            ),
                                            const Text("Profesional verificado",
                                                style: TextStyle(
                                                    color: Colors.blue,
                                                    fontSize: 12)),
                                          ],
                                        ),
                                      ),
                                      Text(
                                        "\$${offer.amount.toStringAsFixed(0)}",
                                        style: const TextStyle(
                                            fontSize: 22,
                                            fontWeight: FontWeight.w900,
                                            color: Colors.green),
                                      ),
                                    ],
                                  ),
                                  const SizedBox(height: 15),
                                  Container(
                                    padding: const EdgeInsets.all(12),
                                    decoration: BoxDecoration(
                                      color:
                                          Colors.grey.withValues(alpha: 0.05),
                                      borderRadius: BorderRadius.circular(10),
                                    ),
                                    child: Text(
                                      offer.message,
                                      style: TextStyle(
                                          color: Colors.grey[800], height: 1.4),
                                    ),
                                  ),
                                  const SizedBox(height: 20),

                                  // LÓGICA DE BOTONES
                                  if (isAccepted)
                                    _buildContactActions(context, offer)
                                  else if (job.status == 'open')
                                    _buildAcceptButton(context, ref, offer)
                                  else
                                    const Center(
                                      child: Text(
                                          "Trabajo en proceso con otro profesional",
                                          style: TextStyle(
                                              color: Colors.grey,
                                              fontSize: 12,
                                              fontStyle: FontStyle.italic)),
                                    ),
                                ],
                              ),
                            ),
                          ],
                        ),
                      ),
                    );
                  },
                );
              },
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildAcceptButton(
      BuildContext context, WidgetRef ref, OfferModel offer) {
    return SizedBox(
      width: double.infinity,
      child: ElevatedButton(
        onPressed: () => _handleAcceptOffer(context, ref, offer),
        style: ElevatedButton.styleFrom(
          backgroundColor: Colors.black,
          foregroundColor: Colors.white,
          padding: const EdgeInsets.symmetric(vertical: 16),
          shape:
              RoundedRectangleBorder(borderRadius: BorderRadius.circular(15)),
          elevation: 0,
        ),
        child: const Text("ACEPTAR PROPUESTA",
            style: TextStyle(fontWeight: FontWeight.bold, letterSpacing: 1.1)),
      ),
    );
  }

  Future<void> _handleAcceptOffer(
      BuildContext context, WidgetRef ref, OfferModel offer) async {
    final confirm = await showDialog<bool>(
      context: context,
      builder: (context) => AlertDialog(
        title: const Text("¿Confirmar selección?"),
        content: const Text(
            "Al aceptar, el trabajo pasará a estado 'En proceso' y se notificará al profesional."),
        actions: [
          TextButton(
              onPressed: () => Navigator.pop(context, false),
              child: const Text("CANCELAR")),
          TextButton(
              onPressed: () => Navigator.pop(context, true),
              child: const Text("SÍ, ACEPTAR",
                  style: TextStyle(fontWeight: FontWeight.bold))),
        ],
      ),
    );

    if (confirm != true) return;

    try {
      await ref.read(offersRepositoryProvider).acceptOffer(offer.id, job.id);
      if (context.mounted) {
        UIUtils.showSnackBar(context, "¡Profesional asignado correctamente!",
            isError: false);
        Navigator.pop(context);
      }
    } catch (e) {
      if (context.mounted) UIUtils.showSnackBar(context, "Error: $e");
    }
  }

  Widget _buildContactActions(BuildContext context, OfferModel offer) {
    return Row(
      children: [
        Expanded(
          child: ElevatedButton.icon(
            onPressed: () => _launchWhatsApp(context, offer.professionalId),
            // CAMBIO: Usamos Icons.chat en lugar de Icons.whatsapp
            icon: const Icon(Icons.chat_bubble_outline, size: 20),
            label: const Text("CONTACTAR POR WHATSAPP",
                style: TextStyle(fontWeight: FontWeight.bold)),
            style: ElevatedButton.styleFrom(
              backgroundColor: const Color(0xFF25D366),
              foregroundColor: Colors.white,
              padding: const EdgeInsets.symmetric(vertical: 16),
              shape: RoundedRectangleBorder(
                  borderRadius: BorderRadius.circular(15)),
              elevation: 0,
            ),
          ),
        ),
      ],
    );
  }

  Future<void> _launchWhatsApp(BuildContext context, String profId) async {
    try {
      final data = await Supabase.instance.client
          .from('profiles')
          .select('phone')
          .eq('id', profId)
          .single();
      final phone = data['phone']?.toString().replaceAll(RegExp(r'\D'), '');

      if (phone == null || phone.isEmpty) {
        throw "El profesional no tiene teléfono registrado";
      }

      final url = Uri.parse(
          "https://wa.me/$phone?text=Hola! He aceptado tu oferta en App Oficios.");
      if (await canLaunchUrl(url)) {
        await launchUrl(url, mode: LaunchMode.externalApplication);
      } else {
        throw "No se pudo abrir WhatsApp";
      }
    } catch (e) {
      if (context.mounted) UIUtils.showSnackBar(context, e.toString());
    }
  }
}
