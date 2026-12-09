import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../../provider/controller/adoption_controller.dart';
import '../../provider/controller/auth_controller.dart';
import '../../provider/controller/notification_controller.dart';
import '../../../domain/model/adoption_model.dart';

class PageFormPengajuan extends StatefulWidget {
  final AdoptionAnimalModel animal;

  const PageFormPengajuan({super.key, required this.animal});

  @override
  State<PageFormPengajuan> createState() => _PageFormPengajuanState();
}

class _PageFormPengajuanState extends State<PageFormPengajuan> {
  final _alasanCtrl = TextEditingController();

  @override
  void dispose() {
    _alasanCtrl.dispose();
    super.dispose();
  }

  void _submitApplication() {
    final user = context.read<AuthController>().currentUser;
    if (user == null) return;

    final err = context.read<AdoptionController>().submitAdoptionRequest(
          animal: widget.animal,
          adopter: user,
          alasanAdopsi: _alasanCtrl.text,
          notifController: context.read<NotificationController>(),
        );

    if (err != null) {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text(err), backgroundColor: Colors.red.shade700),
      );
      return;
    }

    ScaffoldMessenger.of(context).showSnackBar(
      const SnackBar(
        content: Text('Permohonan adopsi berhasil dikirim ke relawan!'),
        backgroundColor: Colors.green,
      ),
    );
    Navigator.of(context).pop();
  }

  @override
  Widget build(BuildContext context) {
    final user = context.watch<AuthController>().currentUser;

    return Scaffold(
      appBar: AppBar(title: Text('Ajukan Adopsi: ${widget.animal.namaHewan}')),
      body: SingleChildScrollView(
        padding: const EdgeInsets.all(20),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            if (user != null)
              Card(
                child: Padding(
                  padding: const EdgeInsets.all(14),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      const Text('Data Calon Adopter',
                          style: TextStyle(fontWeight: FontWeight.bold)),
                      const SizedBox(height: 6),
                      Text('Nama: ${user.nama}'),
                      Text('Kontak: ${user.nomorKontak}'),
                      Text('Domisili: ${user.domisili ?? '-'}'),
                    ],
                  ),
                ),
              ),
            const SizedBox(height: 16),
            TextField(
              controller: _alasanCtrl,
              maxLines: 4,
              decoration: const InputDecoration(
                labelText: 'Alasan & Kesiapan Merawat Hewan *',
                hintText:
                    'Jelaskan pengalaman merawat hewan, kondisi tempat tinggal, serta rencana penjemputan/transportasi...',
                alignLabelWithHint: true,
              ),
            ),
            const SizedBox(height: 10),
            Text(
              'Catatan: Calon adopter dari luar kota tetap dapat mengajukan adopsi. Koordinasi serah-terima dilakukan langsung dengan relawan jika disetujui.',
              style: TextStyle(fontSize: 12, color: Colors.grey.shade600),
            ),
            const SizedBox(height: 24),
            FilledButton.icon(
              onPressed: _submitApplication,
              icon: const Icon(Icons.send),
              label: const Text('Kirim Permohonan Adopsi'),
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