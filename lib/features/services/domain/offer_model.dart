class OfferModel {
  final String id;
  final String jobId;
  final String proId;
  final double price;
  final String message;
  final String status;

  OfferModel({
    required this.id,
    required this.jobId,
    required this.proId,
    required this.price,
    required this.message,
    required this.status,
  });

  factory OfferModel.fromJson(Map<String, dynamic> json) {
    return OfferModel(
      id: json['id'],
      jobId: json['job_id'],
      proId: json['pro_id'],
      price: (json['price'] as num).toDouble(),
      message: json['message'] ?? '',
      status: json['status'],
    );
  }
}
