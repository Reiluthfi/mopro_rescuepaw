import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../../provider/controller/auth_controller.dart';
import '../../../domain/model/user_model.dart';
import '../auth/login_page.dart';

class ProfilePage extends StatefulWidget {
  const ProfilePage({super.key});

  @override
  State<ProfilePage> createState() => _ProfilePageState();
}

class _ProfilePageState extends State<ProfilePage> {
  final _namaCtrl = TextEditingController();
  final _emailCtrl = TextEditingController();
  final _kontakCtrl = TextEditingController();
  final _domisiliCtrl = TextEditingController();
  final _komunitasCtrl = TextEditingController();
  final _areaCtrl = TextEditingController();

  String? _loadedUserId;

  void _syncControllers(UserModel user) {
    if (_loadedUserId == user.id) return;
    _loadedUserId = user.id;
    _namaCtrl.text = user.nama;
    _emailCtrl.text = user.email;
    _kontakCtrl.text = user.nomorKontak;
    _domisiliCtrl.text = user.domisili ?? '';
    _komunitasCtrl.text = user.komunitasShelter ?? '';
    _areaCtrl.text = user.areaLayanan ?? '';
  }

  @override
  void dispose() {
    _namaCtrl.dispose();
    _emailCtrl.dispose();
    _kontakCtrl.dispose();
    _domisiliCtrl.dispose();
    _komunitasCtrl.dispose();
    _areaCtrl.dispose();
    super.dispose();
  }

  void _saveProfile() {
    final error = context.read<AuthController>().updateProfile(
          nama: _namaCtrl.text,
          email: _emailCtrl.text,
          nomorKontak: _kontakCtrl.text,
          domisili: _domisiliCtrl.text,
          komunitasShelter: _komunitasCtrl.text,
          areaLayanan: _areaCtrl.text,
        );

    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        content: Text(error ?? 'Profil berhasil diperbarui.'),
        backgroundColor: error != null ? Colors.red.shade700 : Colors.green.shade700,
      ),
    );
  }

  void _logout() {
    context.read<AuthController>().logout();
    Navigator.of(context).pushAndRemoveUntil(
      MaterialPageRoute(builder: (_) => const LoginPage()),
      (route) => false,
    );
  }

  @override
  Widget build(BuildContext context) {
    final user = context.watch<AuthController>().currentUser;
    if (user == null) return const SizedBox.shrink();

    _syncControllers(user);
    final isRelawan = user.role == UserRole.relawan;

    return Scaffold(
      appBar: AppBar(
        title: const Text('Profil Akun'),
        actions: [
          IconButton(
            tooltip: 'Keluar',
            icon: const Icon(Icons.logout, color: Colors.red),
            onPressed: _logout,
          ),
        ],
      ),
      body: SingleChildScrollView(
        padding: const EdgeInsets.all(20),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            Center(
              child: CircleAvatar(
                radius: 40,
                backgroundColor: Theme.of(context).colorScheme.primaryContainer,
                child: Text(
                  user.nama.isNotEmpty ? user.nama[0].toUpperCase() : '?',
                  style: const TextStyle(fontSize: 32, fontWeight: FontWeight.bold),
                ),
              ),
            ),
            const SizedBox(height: 10),
            Center(
              child: Chip(
                avatar: const Icon(Icons.verified_user, size: 18),
                label: Text(user.role.label),
              ),
            ),
            const SizedBox(height: 24),
            TextField(
              controller: _namaCtrl,
              decoration: const InputDecoration(
                labelText: 'Nama Lengkap',
                prefixIcon: Icon(Icons.person_outline),
              ),
            ),
            const SizedBox(height: 14),
            TextField(
              controller: _emailCtrl,
              keyboardType: TextInputType.emailAddress,
              decoration: const InputDecoration(
                labelText: 'Email',
                prefixIcon: Icon(Icons.email_outlined),
              ),
            ),
            const SizedBox(height: 14),
            TextField(
              controller: _kontakCtrl,
              keyboardType: TextInputType.phone,
              decoration: const InputDecoration(
                labelText: 'Nomor Kontak',
                prefixIcon: Icon(Icons.phone_outlined),
              ),
            ),
            const SizedBox(height: 14),
            if (!isRelawan)
              TextField(
                controller: _domisiliCtrl,
                decoration: const InputDecoration(
                  labelText: 'Domisili',
                  prefixIcon: Icon(Icons.location_city_outlined),
                ),
              )
            else ...[
              TextField(
                controller: _komunitasCtrl,
                decoration: const InputDecoration(
                  labelText: 'Komunitas / Shelter',
                  prefixIcon: Icon(Icons.groups_outlined),
                ),
              ),
              const SizedBox(height: 14),
              TextField(
                controller: _areaCtrl,
                decoration: const InputDecoration(
                  labelText: 'Area Layanan',
                  prefixIcon: Icon(Icons.map_outlined),
                ),
              ),
            ],
            const SizedBox(height: 24),
            FilledButton.icon(
              onPressed: _saveProfile,
              icon: const Icon(Icons.save_outlined),
              label: const Text('Simpan Perubahan Profil'),
              style: FilledButton.styleFrom(
                padding: const EdgeInsets.symmetric(vertical: 14),
              ),
            ),
            const SizedBox(height: 12),
            OutlinedButton.icon(
              onPressed: _logout,
              icon: const Icon(Icons.logout, color: Colors.red),
              label: const Text('Keluar dari Akun', style: TextStyle(color: Colors.red)),
              style: OutlinedButton.styleFrom(
                padding: const EdgeInsets.symmetric(vertical: 14),
              ),
            ),
          ],
        ),
      ),
    );
  }
}