class JobModel {
  final String id;
  final String clientId;
  final String categoryId;
  final String title;
  final String description;
  final double budgetEstimate;
  final String status;
  final DateTime createdAt;

  JobModel({
    required this.id,
    required this.clientId,
    required this.categoryId,
    required this.title,
    required this.description,
    required this.budgetEstimate,
    required this.status,
    required this.createdAt,
  });

  factory JobModel.fromJson(Map<String, dynamic> json) {
    return JobModel(
      id: json['id'],
      clientId: json['client_id'],
      categoryId: json['category_id'],
      title: json['title'],
      description: json['description'],
      budgetEstimate: (json['budget_estimate'] as num).toDouble(),
      status: json['status'],
      createdAt: DateTime.parse(json['created_at']),
    );
  }
}
