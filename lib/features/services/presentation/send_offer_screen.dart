import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:app_oficios/core/theme/app_theme.dart';
import 'package:app_oficios/features/services/presentation/offers_controller.dart';
import 'package:app_oficios/features/services/data/offers_repository.dart';

class SendOfferScreen extends ConsumerStatefulWidget {
  final Map<String, dynamic> job;

  const SendOfferScreen({super.key, required this.job});

  @override
  ConsumerState<SendOfferScreen> createState() => _SendOfferScreenState();
}

class _SendOfferScreenState extends ConsumerState<SendOfferScreen> {
  final _amountController = TextEditingController();
  final _messageController = TextEditingController();

  bool _alreadySent = false;
  bool _isChecking = true;

  @override
  void initState() {
    super.initState();
    _checkExistingOffer();
  }

  Future<void> _checkExistingOffer() async {
    try {
      final exists = await ref
          .read(offersRepositoryProvider)
          .checkIfExists(widget.job['id']);
      if (mounted) {
        setState(() {
          _alreadySent = exists;
          _isChecking = false;
        });
      }
    } catch (e) {
      if (mounted) setState(() => _isChecking = false);
    }
  }

  @override
  void dispose() {
    _amountController.dispose();
    _messageController.dispose();
    super.dispose();
  }

  void _submitOffer() async {
    final amountText = _amountController.text.trim();
    final message = _messageController.text.trim();

    if (amountText.isEmpty || message.isEmpty) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
            content: Text("Por favor, ingresa tu tarifa y un mensaje.")),
      );
      return;
    }

    final amount = double.tryParse(amountText) ?? 0.0;

    try {
      await ref.read(offersControllerProvider.notifier).sendOffer(
            jobId: widget.job['id'],
            amount: amount,
            message: message,
          );

      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(
              content: Text("¡Oferta enviada con éxito!"),
              backgroundColor: Colors.green),
        );
        Navigator.pop(context);
      }
    } catch (e) {
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
              content: Text("Error al enviar oferta: $e"),
              backgroundColor: Colors.red),
        );
      }
    }
  }

  @override
  Widget build(BuildContext context) {
    final isLoading = ref.watch(offersControllerProvider);

    return Scaffold(
      appBar: AppBar(
        title: const Text("Detalles del Trabajo"),
        backgroundColor: Colors.white,
        foregroundColor: Colors.black,
        elevation: 0,
      ),
      body: _isChecking
          ? const Center(
              child: CircularProgressIndicator(color: AppTheme.primaryYellow))
          : SingleChildScrollView(
              padding: const EdgeInsets.all(24.0),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Container(
                    width: double.infinity,
                    padding: const EdgeInsets.all(20),
                    decoration: BoxDecoration(
                      color: Colors.grey.withValues(alpha: 0.1),
                      borderRadius: BorderRadius.circular(15),
                      border:
                          Border.all(color: Colors.grey.withValues(alpha: 0.2)),
                    ),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        const Text("SOLICITUD:",
                            style: TextStyle(
                                fontSize: 12,
                                fontWeight: FontWeight.bold,
                                color: Colors.grey)),
                        const SizedBox(height: 8),
                        Text(widget.job['title'],
                            style: const TextStyle(
                                fontSize: 20, fontWeight: FontWeight.bold)),
                        const SizedBox(height: 10),
                        Text(widget.job['description'],
                            style: TextStyle(
                                fontSize: 15,
                                color: Colors.grey[800],
                                height: 1.5)),
                      ],
                    ),
                  ),
                  const SizedBox(height: 32),
                  const Text("Tu Propuesta",
                      style:
                          TextStyle(fontSize: 22, fontWeight: FontWeight.bold)),
                  const SizedBox(height: 16),
                  TextField(
                    controller: _amountController,
                    enabled: !_alreadySent,
                    keyboardType: TextInputType.number,
                    decoration: InputDecoration(
                      labelText: "¿Cuánto cobrarás?",
                      prefixIcon:
                          const Icon(Icons.attach_money, color: Colors.green),
                      filled: _alreadySent,
                      fillColor: Colors.grey[100],
                      border: OutlineInputBorder(
                          borderRadius: BorderRadius.circular(12)),
                    ),
                  ),
                  const SizedBox(height: 16),
                  TextField(
                    controller: _messageController,
                    enabled: !_alreadySent,
                    maxLines: 4,
                    decoration: InputDecoration(
                      labelText: "Mensaje para el cliente",
                      hintText:
                          "Ej: Puedo realizar el trabajo mañana a primera hora...",
                      alignLabelWithHint: true,
                      filled: _alreadySent,
                      fillColor: Colors.grey[100],
                      border: OutlineInputBorder(
                          borderRadius: BorderRadius.circular(12)),
                    ),
                  ),
                  const SizedBox(height: 32),
                  if (_alreadySent)
                    Container(
                      width: double.infinity,
                      padding: const EdgeInsets.all(20),
                      decoration: BoxDecoration(
                        color: Colors.blue.withValues(alpha: 0.1),
                        borderRadius: BorderRadius.circular(12),
                        border: Border.all(
                            color: Colors.blue.withValues(alpha: 0.3)),
                      ),
                      // AQUÍ SE CORRIGIÓ EL ERROR: Quitamos const innecesarios
                      child: Row(
                        children: [
                          const Icon(Icons.info_outline, color: Colors.blue),
                          const SizedBox(width: 12),
                          Expanded(
                            child: Text(
                              "Ya enviaste una oferta para este trabajo. Está en espera de respuesta.",
                              style: TextStyle(
                                  color: Colors.blue.withValues(alpha: 0.8),
                                  fontWeight: FontWeight.bold),
                            ),
                          ),
                        ],
                      ),
                    )
                  else
                    SizedBox(
                      width: double.infinity,
                      height: 55,
                      child: ElevatedButton(
                        onPressed: isLoading ? null : _submitOffer,
                        style: ElevatedButton.styleFrom(
                          backgroundColor: AppTheme.primaryYellow,
                          foregroundColor: Colors.black,
                          elevation: 0,
                          shape: RoundedRectangleBorder(
                              borderRadius: BorderRadius.circular(12)),
                        ),
                        child: isLoading
                            ? const CircularProgressIndicator(
                                color: Colors.black)
                            : const Text("ENVIAR MI PROPUESTA",
                                style: TextStyle(
                                    fontWeight: FontWeight.bold, fontSize: 16)),
                      ),
                    ),
                ],
              ),
            ),
    );
  }
}
