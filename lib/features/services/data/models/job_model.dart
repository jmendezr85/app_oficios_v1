class JobModel {
  final String id;
  final String title;
  final String description;
  final String category;
  final String status;
  final String clientId;
  final DateTime createdAt;

  JobModel({
    required this.id,
    required this.title,
    required this.description,
    required this.category,
    required this.status,
    required this.clientId,
    required this.createdAt,
  });

  factory JobModel.fromJson(Map<String, dynamic> json) {
    return JobModel(
      // Usamos .toString() y ?? '' para asegurar que NUNCA sea nulo
      id: json['id']?.toString() ?? '',
      title: json['title']?.toString() ?? 'Sin título',
      description: json['description'] ?? '',
      category: json['category'] ?? '',
      status: json['status']?.toString() ?? 'open',
      clientId: json['client_id']?.toString() ?? '',
      // Si la fecha falla, usamos la fecha actual por defecto
      createdAt: json['created_at'] != null
          ? DateTime.parse(json['created_at'].toString())
          : DateTime.now(),
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'id': id,
      'title': title,
      'description': description,
      'category': category,
      'status': status,
      'client_id': clientId,
      'created_at': createdAt.toIso8601String(),
    };
  }
}
