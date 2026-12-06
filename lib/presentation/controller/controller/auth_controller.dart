import 'package:flutter/foundation.dart';
import '../../../domain/model/user_model.dart';

class AuthController extends ChangeNotifier {
  final List<UserModel> _users = [
    const UserModel(
      id: 'u_pelapor_1',
      nama: 'Reiluthfi Wienarya',
      email: 'pelapor@rescuepaw.id',
      password: 'password123',
      nomorKontak: '081234567890',
      role: UserRole.pelapor,
      domisili: 'Bojongsoang, Kab. Bandung',
    ),
    const UserModel(
      id: 'u_relawan_1',
      nama: 'Rosa Ardila',
      email: 'relawan@rescuepaw.id',
      password: 'password123',
      nomorKontak: '081298765432',
      role: UserRole.relawan,
      komunitasShelter: 'Paw Patrol Rescue Bandung',
      areaLayanan: 'Bandung Selatan & Buah Batu',
    ),
    const UserModel(
      id: 'u_adopter_1',
      nama: 'Nasywa Azalia',
      email: 'adopter@rescuepaw.id',
      password: 'password123',
      nomorKontak: '085611223344',
      role: UserRole.adopter,
      domisili: 'Dago, Kota Bandung',
    ),
  ];

  UserModel? _currentUser;

  UserModel? get currentUser => _currentUser;
  bool get isLoggedIn => _currentUser != null;

  /// Login dan kembalikan pesan error jika gagal (null jika berhasil)
  String? login(String email, String password) {
    final cleanEmail = email.trim().toLowerCase();
    if (cleanEmail.isEmpty || password.isEmpty) {
      return 'Email dan kata sandi wajib diisi.';
    }

    try {
      final user = _users.firstWhere(
        (u) => u.email.toLowerCase() == cleanEmail && u.password == password,
      );
      _currentUser = user;
      notifyListeners();
      return null;
    } catch (_) {
      return 'Email atau kata sandi tidak sesuai. Silakan periksa kembali.';
    }
  }

  /// Registrasi akun baru sesuai peran (M1 & M12)
  String? register({
    required String nama,
    required String email,
    required String password,
    required String nomorKontak,
    required UserRole role,
    String? domisili,
    String? komunitasShelter,
    String? areaLayanan,
  }) {
    final cleanEmail = email.trim().toLowerCase();
    if (nama.trim().isEmpty ||
        cleanEmail.isEmpty ||
        password.isEmpty ||
        nomorKontak.trim().isEmpty) {
      return 'Semua kolom wajib harus diisi.';
    }
    if (!cleanEmail.contains('@')) {
      return 'Format email tidak valid.';
    }
    if (password.length < 6) {
      return 'Kata sandi minimal terdiri dari 6 karakter.';
    }
    if (role == UserRole.relawan) {
      if ((komunitasShelter ?? '').trim().isEmpty ||
          (areaLayanan ?? '').trim().isEmpty) {
        return 'Relawan wajib mengisi nama komunitas/shelter dan area layanan.';
      }
    } else {
      if ((domisili ?? '').trim().isEmpty) {
        return 'Domisili wajib diisi untuk ${role.shortLabel}.';
      }
    }

    final exists = _users.any((u) => u.email.toLowerCase() == cleanEmail);
    if (exists) {
      return 'Email sudah terdaftar. Silakan masuk menggunakan akun tersebut.';
    }

    final newUser = UserModel(
      id: 'u_${DateTime.now().millisecondsSinceEpoch}',
      nama: nama.trim(),
      email: cleanEmail,
      password: password,
      nomorKontak: nomorKontak.trim(),
      role: role,
      domisili: role == UserRole.relawan ? null : domisili?.trim(),
      komunitasShelter:
          role == UserRole.relawan ? komunitasShelter?.trim() : null,
      areaLayanan: role == UserRole.relawan ? areaLayanan?.trim() : null,
    );

    _users.add(newUser);
    _currentUser = newUser;
    notifyListeners();
    return null;
  }

  /// Pembaruan profil pengguna (M12)
  String? updateProfile({
    required String nama,
    required String email,
    required String nomorKontak,
    String? domisili,
    String? komunitasShelter,
    String? areaLayanan,
  }) {
    if (_currentUser == null) return 'Sesi pengguna tidak ditemukan.';
    if (nama.trim().isEmpty ||
        email.trim().isEmpty ||
        nomorKontak.trim().isEmpty) {
      return 'Nama, email, dan nomor kontak tidak boleh kosong.';
    }

    if (_currentUser!.role == UserRole.relawan) {
      if ((komunitasShelter ?? '').trim().isEmpty ||
          (areaLayanan ?? '').trim().isEmpty) {
        return 'Komunitas/shelter dan area layanan wajib diisi.';
      }
    } else {
      if ((domisili ?? '').trim().isEmpty) {
        return 'Domisili wajib diisi.';
      }
    }

    final updated = _currentUser!.copyWith(
      nama: nama.trim(),
      email: email.trim().toLowerCase(),
      nomorKontak: nomorKontak.trim(),
      domisili:
          _currentUser!.role == UserRole.relawan ? null : domisili?.trim(),
      komunitasShelter: _currentUser!.role == UserRole.relawan
          ? komunitasShelter?.trim()
          : null,
      areaLayanan:
          _currentUser!.role == UserRole.relawan ? areaLayanan?.trim() : null,
    );

    final index = _users.indexWhere((u) => u.id == updated.id);
    if (index != -1) {
      _users[index] = updated;
    }
    _currentUser = updated;
    notifyListeners();
    return null;
  }

  void logout() {
    _currentUser = null;
    notifyListeners();
  }
}