enum UserRole { pelapor, relawan, adopter }

extension UserRoleExt on UserRole {
  String get label {
    switch (this) {
      case UserRole.pelapor:
        return 'Pelapor / Warga';
      case UserRole.relawan:
        return 'Relawan / Rescuer';
      case UserRole.adopter:
        return 'Calon Adopter';
    }
  }

  String get shortLabel {
    switch (this) {
      case UserRole.pelapor:
        return 'Pelapor';
      case UserRole.relawan:
        return 'Relawan';
      case UserRole.adopter:
        return 'Calon Adopter';
    }
  }
}

class UserModel {
  final String id;
  final String nama;
  final String email;
  final String password;
  final String nomorKontak;
  final UserRole role;
  // Khusus Pelapor & Calon Adopter (M12)
  final String? domisili;
  // Khusus Relawan (M12)
  final String? komunitasShelter;
  final String? areaLayanan;

  const UserModel({
    required this.id,
    required this.nama,
    required this.email,
    required this.password,
    required this.nomorKontak,
    required this.role,
    this.domisili,
    this.komunitasShelter,
    this.areaLayanan,
  });

  UserModel copyWith({
    String? nama,
    String? email,
    String? password,
    String? nomorKontak,
    UserRole? role,
    String? domisili,
    String? komunitasShelter,
    String? areaLayanan,
  }) {
    return UserModel(
      id: id,
      nama: nama ?? this.nama,
      email: email ?? this.email,
      password: password ?? this.password,
      nomorKontak: nomorKontak ?? this.nomorKontak,
      role: role ?? this.role,
      domisili: domisili ?? this.domisili,
      komunitasShelter: komunitasShelter ?? this.komunitasShelter,
      areaLayanan: areaLayanan ?? this.areaLayanan,
    );
  }
}