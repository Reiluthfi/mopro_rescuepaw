import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../../provider/controller/auth_controller.dart';
import '../../../domain/model/user_model.dart';
import '../shell/main_shell.dart';

class RegisterPage extends StatefulWidget {
  const RegisterPage({super.key});

  @override
  State<RegisterPage> createState() => _RegisterPageState();
}

class _RegisterPageState extends State<RegisterPage> {
  final _namaCtrl = TextEditingController();
  final _emailCtrl = TextEditingController();
  final _passwordCtrl = TextEditingController();
  final _kontakCtrl = TextEditingController();
  final _domisiliCtrl = TextEditingController();
  final _komunitasCtrl = TextEditingController();
  final _areaLayananCtrl = TextEditingController();

  UserRole _selectedRole = UserRole.pelapor;
  bool _obscure = true;

  @override
  void dispose() {
    _namaCtrl.dispose();
    _emailCtrl.dispose();
    _passwordCtrl.dispose();
    _kontakCtrl.dispose();
    _domisiliCtrl.dispose();
    _komunitasCtrl.dispose();
    _areaLayananCtrl.dispose();
    super.dispose();
  }

  void _handleRegister() {
    final auth = context.read<AuthController>();
    final error = auth.register(
      nama: _namaCtrl.text,
      email: _emailCtrl.text,
      password: _passwordCtrl.text,
      nomorKontak: _kontakCtrl.text,
      role: _selectedRole,
      domisili: _domisiliCtrl.text,
      komunitasShelter: _komunitasCtrl.text,
      areaLayanan: _areaLayananCtrl.text,
    );

    if (error != null) {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text(error), backgroundColor: Colors.red.shade700),
      );
      return;
    }

    Navigator.of(context).pushAndRemoveUntil(
      MaterialPageRoute(builder: (_) => const MainShell()),
      (route) => false,
    );
  }

  @override
  Widget build(BuildContext context) {
    final isRelawan = _selectedRole == UserRole.relawan;

    return Scaffold(
      appBar: AppBar(title: const Text('Registrasi Akun Baru')),
      body: SingleChildScrollView(
        padding: const EdgeInsets.all(20),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            const Text(
              'Pilih Peran Akun',
              style: TextStyle(fontWeight: FontWeight.bold, fontSize: 15),
            ),
            const SizedBox(height: 8),
            SegmentedButton<UserRole>(
              segments: const [
                ButtonSegment(
                  value: UserRole.pelapor,
                  label: Text('Pelapor'),
                  icon: Icon(Icons.campaign_outlined),
                ),
                ButtonSegment(
                  value: UserRole.relawan,
                  label: Text('Relawan'),
                  icon: Icon(Icons.volunteer_activism_outlined),
                ),
                ButtonSegment(
                  value: UserRole.adopter,
                  label: Text('Adopter'),
                  icon: Icon(Icons.favorite_border),
                ),
              ],
              selected: {_selectedRole},
              onSelectionChanged: (set) {
                setState(() => _selectedRole = set.first);
              },
            ),
            const SizedBox(height: 20),
            TextField(
              controller: _namaCtrl,
              decoration: const InputDecoration(
                labelText: 'Nama Lengkap *',
                prefixIcon: Icon(Icons.person_outline),
              ),
            ),
            const SizedBox(height: 14),
            TextField(
              controller: _emailCtrl,
              keyboardType: TextInputType.emailAddress,
              decoration: const InputDecoration(
                labelText: 'Email *',
                prefixIcon: Icon(Icons.email_outlined),
              ),
            ),
            const SizedBox(height: 14),
            TextField(
              controller: _passwordCtrl,
              obscureText: _obscure,
              decoration: InputDecoration(
                labelText: 'Kata Sandi (min. 6 karakter) *',
                prefixIcon: const Icon(Icons.lock_outline),
                suffixIcon: IconButton(
                  icon: Icon(
                    _obscure ? Icons.visibility_off : Icons.visibility,
                  ),
                  onPressed: () => setState(() => _obscure = !_obscure),
                ),
              ),
            ),
            const SizedBox(height: 14),
            TextField(
              controller: _kontakCtrl,
              keyboardType: TextInputType.phone,
              decoration: const InputDecoration(
                labelText: 'Nomor Kontak / WhatsApp *',
                prefixIcon: Icon(Icons.phone_outlined),
              ),
            ),
            const SizedBox(height: 14),
            if (!isRelawan)
              TextField(
                controller: _domisiliCtrl,
                decoration: const InputDecoration(
                  labelText: 'Domisili (Kecamatan / Kota) *',
                  prefixIcon: Icon(Icons.location_city_outlined),
                ),
              )
            else ...[
              TextField(
                controller: _komunitasCtrl,
                decoration: const InputDecoration(
                  labelText: 'Nama Komunitas / Shelter *',
                  prefixIcon: Icon(Icons.groups_outlined),
                ),
              ),
              const SizedBox(height: 14),
              TextField(
                controller: _areaLayananCtrl,
                decoration: const InputDecoration(
                  labelText: 'Area Layanan Penyelamatan *',
                  prefixIcon: Icon(Icons.map_outlined),
                ),
              ),
            ],
            const SizedBox(height: 24),
            FilledButton(
              onPressed: _handleRegister,
              style: FilledButton.styleFrom(
                padding: const EdgeInsets.symmetric(vertical: 16),
              ),
              child: const Text('Daftar & Masuk', style: TextStyle(fontSize: 16)),
            ),
          ],
        ),
      ),
    );
  }
}