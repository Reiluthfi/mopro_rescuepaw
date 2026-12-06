import 'dart:io';
import 'package:flutter/material.dart';
import 'package:image_picker/image_picker.dart';
import 'package:provider/provider.dart';
import '../../provider/controller/adoption_controller.dart';
import '../../provider/controller/auth_controller.dart';

class PageTambahAdopsi extends StatefulWidget {
  const PageTambahAdopsi({super.key});

  @override
  State<PageTambahAdopsi> createState() => _PageTambahAdopsiState();
}

class _PageTambahAdopsiState extends State<PageTambahAdopsi> {
  final _namaCtrl = TextEditingController();
  final _usiaCtrl = TextEditingController();
  final _lokasiCtrl = TextEditingController();
  final _deskripsiCtrl = TextEditingController();
  final _picker = ImagePicker();

  String _jenisHewan = 'Kucing';
  String? _fotoPath;

  final List<String> _jenisOptions = ['Kucing', 'Anjing', 'Lainnya'];

  @override
  void dispose() {
    _namaCtrl.dispose();
    _usiaCtrl.dispose();
    _lokasiCtrl.dispose();
    _deskripsiCtrl.dispose();
    super.dispose();
  }

  Future<void> _pickPhoto(ImageSource source) async {
    final file = await _picker.pickImage(source: source, maxWidth: 1280);
    if (file != null) {
      setState(() => _fotoPath = file.path);
    }
  }

  void _saveAnimal() {
    final user = context.read<AuthController>().currentUser;
    if (user == null) return;

    final err = context.read<AdoptionController>().addAnimal(
          relawan: user,
          namaHewan: _namaCtrl.text,
          jenisHewan: _jenisHewan,
          usia: _usiaCtrl.text,
          deskripsi: _deskripsiCtrl.text,
          lokasi: _lokasiCtrl.text,
          fotoPath: _fotoPath ?? '',
        );

    if (err != null) {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text(err), backgroundColor: Colors.red.shade700),
      );
      return;
    }

    ScaffoldMessenger.of(context).showSnackBar(
      const SnackBar(
        content: Text('Hewan berhasil ditambahkan ke katalog adopsi.'),
        backgroundColor: Colors.green,
      ),
    );
    Navigator.of(context).pop();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text('Tambah Hewan ke Katalog')),
      body: SingleChildScrollView(
        padding: const EdgeInsets.all(20),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            Container(
              height: 170,
              decoration: BoxDecoration(
                color: Colors.grey.shade100,
                borderRadius: BorderRadius.circular(12),
                border: Border.all(color: Colors.grey.shade300),
              ),
              child: _fotoPath == null
                  ? const Center(child: Text('Foto Hewan (Opsional)'))
                  : ClipRRect(
                      borderRadius: BorderRadius.circular(11),
                      child: Image.file(File(_fotoPath!), fit: BoxFit.cover),
                    ),
            ),
            const SizedBox(height: 8),
            Row(
              children: [
                Expanded(
                  child: OutlinedButton.icon(
                    onPressed: () => _pickPhoto(ImageSource.camera),
                    icon: const Icon(Icons.camera_alt_outlined),
                    label: const Text('Kamera'),
                  ),
                ),
                const SizedBox(width: 10),
                Expanded(
                  child: OutlinedButton.icon(
                    onPressed: () => _pickPhoto(ImageSource.gallery),
                    icon: const Icon(Icons.photo_library_outlined),
                    label: const Text('Galeri'),
                  ),
                ),
              ],
            ),
            const SizedBox(height: 16),
            TextField(
              controller: _namaCtrl,
              decoration: const InputDecoration(
                labelText: 'Nama Hewan *',
                prefixIcon: Icon(Icons.badge_outlined),
              ),
            ),
            const SizedBox(height: 14),
            DropdownButtonFormField<String>(
              initialValue: _jenisHewan,
              decoration: const InputDecoration(
                labelText: 'Jenis Hewan *',
                prefixIcon: Icon(Icons.pets_outlined),
              ),
              items: _jenisOptions
                  .map((j) => DropdownMenuItem(value: j, child: Text(j)))
                  .toList(),
              onChanged: (v) {
                if (v != null) setState(() => _jenisHewan = v);
              },
            ),
            const SizedBox(height: 14),
            TextField(
              controller: _usiaCtrl,
              decoration: const InputDecoration(
                labelText: 'Perkiraan Usia (Opsional)',
                hintText: 'Contoh: 6 Bulan / Tidak diketahui',
                prefixIcon: Icon(Icons.cake_outlined),
              ),
            ),
            const SizedBox(height: 14),
            TextField(
              controller: _lokasiCtrl,
              decoration: const InputDecoration(
                labelText: 'Lokasi Hewan Saat Ini *',
                prefixIcon: Icon(Icons.location_on_outlined),
              ),
            ),
            const SizedBox(height: 14),
            TextField(
              controller: _deskripsiCtrl,
              maxLines: 3,
              decoration: const InputDecoration(
                labelText: 'Deskripsi Kesehatan & Karakter *',
                alignLabelWithHint: true,
              ),
            ),
            const SizedBox(height: 24),
            FilledButton.icon(
              onPressed: _saveAnimal,
              icon: const Icon(Icons.publish),
              label: const Text('Unggah ke Katalog'),
              style: FilledButton.styleFrom(
                padding: const EdgeInsets.symmetric(vertical: 15),
              ),
            ),
          ],
        ),
      ),
    );
  }
}