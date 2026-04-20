class OfferModel {
  final String id;
  final String jobId;
  final String professionalId;
  final double amount;
  final String message;
  final String status;

  OfferModel({
    required this.id,
    required this.jobId,
    required this.professionalId,
    required this.amount,
    required this.message,
    required this.status,
  });

  // Esta "fábrica" toma el Map de Supabase y lo convierte en nuestro Objeto seguro
  factory OfferModel.fromJson(Map<String, dynamic> json) {
    return OfferModel(
      id: json['id'].toString(),
      jobId: json['job_id'].toString(),
      professionalId: json['professional_id'].toString(),
      amount: (json['amount'] as num)
          .toDouble(), // Protegemos por si viene como entero o decimal
      message: json['message']?.toString() ?? '',
      status: json['status']?.toString() ?? 'pending',
    );
  }
}
