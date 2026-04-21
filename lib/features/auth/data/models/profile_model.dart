class ProfileModel {
  final String id;
  final String fullName;
  final String? phone;
  final String userType; // Puede ser 'client' o 'pro'
  final String? avatarUrl;

  ProfileModel({
    required this.id,
    required this.fullName,
    this.phone,
    required this.userType,
    this.avatarUrl,
  });

  // Este método transforma lo que viene de la base de datos (JSON) a un objeto Dart
  factory ProfileModel.fromJson(Map<String, dynamic> json) {
    return ProfileModel(
      id: json['id'] ?? '',
      fullName: json['full_name'] ?? 'Usuario',
      phone: json['phone'],
      userType: json['user_type'] ?? 'client',
      avatarUrl: json['avatar_url'], // <--- MAPEADO
    );
  }

  // Este método hace lo contrario: convierte el objeto a JSON para enviarlo a Supabase
  Map<String, dynamic> toJson() {
    return {
      'id': id,
      'full_name': fullName,
      'phone': phone,
      'user_type': userType,
    };
  }

  // Útil para crear copias rápidas del perfil con cambios específicos
  ProfileModel copyWith({
    String? id,
    String? fullName,
    String? phone,
    String? userType,
  }) {
    return ProfileModel(
      id: id ?? this.id,
      fullName: fullName ?? this.fullName,
      phone: phone ?? this.phone,
      userType: userType ?? this.userType,
    );
  }
}
