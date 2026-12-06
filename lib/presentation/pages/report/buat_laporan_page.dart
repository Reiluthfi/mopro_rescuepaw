import 'dart:io';
import 'package:flutter/material.dart';
import 'package:image_picker/image_picker.dart';
import 'package:latlong2/latlong.dart';
import 'package:provider/provider.dart';
import '../../provider/controller/auth_controller.dart';
import '../../provider/controller/notification_controller.dart';
import '../../provider/controller/report_controller.dart';
import '../report/map_picker_screen.dart';

class BuatLaporanPage extends StatefulWidget {
  const BuatLaporanPage({super.key});

  @override
  State<BuatLaporanPage> createState() => _BuatLaporanPageState();
}

class _BuatLaporanPageState extends State<BuatLaporanPage> {
  final _deskripsiCtrl = TextEditingController();
  final _lokasiCtrl = TextEditingController();
  final _picker = ImagePicker();

  String _jenisHewan = 'Kucing';
  String _kondisi = 'Terluka';
  String? _fotoPath;
  LatLng? _pickedLatLng;

  final List<String> _jenisOptions = ['Kucing', 'Anjing', 'Lainnya'];
  final List<String> _kondisiOptions = [
    'Terluka',
    'Sakit / Lemas',
    'Terlantar / Dibuang',
    'Terjebak',
  ];

  @override
  void dispose() {
    _deskripsiCtrl.dispose();
    _lokasiCtrl.dispose();
    super.dispose();
  }

  Future<void> _pickImage(ImageSource source) async {
    try {
      final XFile? file = await _picker.pickImage(
        source: source,
        maxWidth: 1280,
        imageQuality: 85,
      );
      if (file != null) {
        setState(() => _fotoPath = file.path);
      }
    } catch (_) {
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(
            content: Text('Gagal mengakses kamera atau galeri perangkat.'),
          ),
        );
      }
    }
  }

  Future<void> _openMapPicker() async {
    final result = await Navigator.of(context).push<PickedLocationResult>(
      MaterialPageRoute(
        builder: (_) => MapPickerScreen(initialPosition: _pickedLatLng),
      ),
    );
    if (result != null) {
      setState(() {
        _pickedLatLng = result.coordinates;
        _lokasiCtrl.text = result.addressText;
      });
    }
  }

  void _submitReport() {
    final user = context.read<AuthController>().currentUser;
    if (user == null) return;

    final error = context.read<ReportController>().createReport(
          pelapor: user,
          jenisHewan: _jenisHewan,
          kondisi: _kondisi,
          deskripsi: _deskripsiCtrl.text,
          fotoPath: _fotoPath ?? '',
          lokasiTeks: _lokasiCtrl.text,
          latitude: _pickedLatLng?.latitude,
          longitude: _pickedLatLng?.longitude,
          notifController: context.read<NotificationController>(),
        );

    if (error != null) {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text(error), backgroundColor: Colors.red.shade700),
      );
      return;
    }

    ScaffoldMessenger.of(context).showSnackBar(
      const SnackBar(
        content: Text('Laporan berhasil dikirim dan diteruskan ke relawan!'),
        backgroundColor: Colors.green,
      ),
    );
    Navigator.of(context).pop();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text('Buat Laporan Hewan Terlantar')),
      body: SingleChildScrollView(
        padding: const EdgeInsets.all(20),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            // M7: Pratinjau Foto dari Kamera / Galeri
            Container(
              height: 200,
              decoration: BoxDecoration(
                color: Colors.grey.shade100,
                borderRadius: BorderRadius.circular(14),
                border: Border.all(color: Colors.grey.shade300),
              ),
              child: _fotoPath == null
                  ? Column(
                      mainAxisAlignment: MainAxisAlignment.center,
                      children: [
                        Icon(Icons.add_a_photo_outlined,
                            size: 44, color: Colors.grey.shade500),
                        const SizedBox(height: 8),
                        const Text('Lampirkan Foto Kondisi Hewan *'),
                      ],
                    )
                  : ClipRRect(
                      borderRadius: BorderRadius.circular(13),
                      child: Image.file(
                        File(_fotoPath!),
                        fit: BoxFit.cover,
                        width: double.infinity,
                      ),
                    ),
            ),
            const SizedBox(height: 10),
            Row(
              children: [
                Expanded(
                  child: OutlinedButton.icon(
                    onPressed: () => _pickImage(ImageSource.camera),
                    icon: const Icon(Icons.camera_alt_outlined),
                    label: const Text('Kamera'),
                  ),
                ),
                const SizedBox(width: 12),
                Expanded(
                  child: OutlinedButton.icon(
                    onPressed: () => _pickImage(ImageSource.gallery),
                    icon: const Icon(Icons.photo_library_outlined),
                    label: const Text('Galeri'),
                  ),
                ),
              ],
            ),
            const SizedBox(height: 18),
            DropdownButtonFormField<String>(
              initialValue: _jenisHewan,
              decoration: const InputDecoration(
                labelText: 'Jenis Hewan *',
                prefixIcon: Icon(Icons.pets_outlined),
              ),
              items: _jenisOptions
                  .map((e) => DropdownMenuItem(value: e, child: Text(e)))
                  .toList(),
              onChanged: (v) {
                if (v != null) setState(() => _jenisHewan = v);
              },
            ),
            const SizedBox(height: 14),
            DropdownButtonFormField<String>(
              initialValue: _kondisi,
              decoration: const InputDecoration(
                labelText: 'Kondisi Hewan *',
                prefixIcon: Icon(Icons.healing_outlined),
              ),
              items: _kondisiOptions
                  .map((e) => DropdownMenuItem(value: e, child: Text(e)))
                  .toList(),
              onChanged: (v) {
                if (v != null) setState(() => _kondisi = v);
              },
            ),
            const SizedBox(height: 14),
            TextField(
              controller: _deskripsiCtrl,
              maxLines: 3,
              decoration: const InputDecoration(
                labelText: 'Deskripsi Ciri & Kondisi Detail *',
                hintText: 'Contoh: Warna bulu, luka terlihat, perilaku hewan...',
                alignLabelWithHint: true,
              ),
            ),
            const SizedBox(height: 14),
            // M3: Penandaan titik lokasi di peta
            TextField(
              controller: _lokasiCtrl,
              readOnly: true,
              onTap: _openMapPicker,
              decoration: InputDecoration(
                labelText: 'Titik Lokasi Penemuan *',
                hintText: 'Ketuk untuk menandai titik di peta',
                prefixIcon: const Icon(Icons.location_on_outlined),
                suffixIcon: IconButton(
                  icon: const Icon(Icons.map),
                  onPressed: _openMapPicker,
                ),
              ),
            ),
            if (_pickedLatLng != null)
              Padding(
                padding: const EdgeInsets.only(top: 6, left: 4),
                child: Text(
                  'Koordinat terpin: ${_pickedLatLng!.latitude.toStringAsFixed(5)}, ${_pickedLatLng!.longitude.toStringAsFixed(5)}',
                  style: TextStyle(fontSize: 12, color: Colors.green.shade700),
                ),
              ),
            const SizedBox(height: 24),
            FilledButton.icon(
              onPressed: _submitReport,
              icon: const Icon(Icons.send),
              label: const Text('Kirim Laporan', style: TextStyle(fontSize: 16)),
              style: FilledButton.styleFrom(
                padding: const EdgeInsets.symmetric(vertical: 16),
              ),
            ),
          ],
        ),
      ),
    );
  }
}