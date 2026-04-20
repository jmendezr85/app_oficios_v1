import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:app_oficios/features/services/data/offers_repository.dart';

final offersControllerProvider =
    StateNotifierProvider<OffersController, bool>((ref) {
  return OffersController(ref.watch(offersRepositoryProvider));
});

class OffersController extends StateNotifier<bool> {
  final OffersRepository _repository;

  OffersController(this._repository) : super(false);

  Future<void> sendOffer({
    required String jobId,
    required double amount,
    required String message,
  }) async {
    state = true; // Empieza a cargar
    try {
      await _repository.sendOffer(
          jobId: jobId, amount: amount, message: message);
    } finally {
      state = false; // Termina de cargar
    }
  }
}
