class ProfileModel {
  final String id;
  final String fullName;
  final String? phone;
  final String? avatarUrl;
  final String role;

  ProfileModel({
    required this.id,
    required this.fullName,
    this.phone,
    this.avatarUrl,
    required this.role,
  });

  factory ProfileModel.fromJson(Map<String, dynamic> json) {
    return ProfileModel(
      id: json['id']?.toString() ?? '',
      fullName: json['full_name']?.toString() ?? 'Usuario',
      phone: json['phone']?.toString(),
      avatarUrl: json['avatar_url']?.toString(),
      role: json['role']?.toString() ?? 'client',
    );
  }
}
