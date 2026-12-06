import 'dart:io';
import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../../provider/controller/adoption_controller.dart';
import '../../provider/controller/auth_controller.dart';
import '../../../domain/model/adoption_model.dart';
import '../../../domain/model/user_model.dart';
import '../adoption/page_form_pengajuan.dart';

class PageDetailHewan extends StatelessWidget {
  final String animalId;

  const PageDetailHewan({super.key, required this.animalId});

  @override
  Widget build(BuildContext context) {
    final user = context.watch<AuthController>().currentUser;
    final adoptionCtrl = context.watch<AdoptionController>();
    final animal =
        adoptionCtrl.allAnimals.where((a) => a.id == animalId).firstOrNull;

    if (user == null || animal == null) {
      return Scaffold(
        appBar: AppBar(title: const Text('Detail Hewan')),
        body: const Center(child: Text('Data hewan tidak ditemukan.')),
      );
    }

    final isAdopter = user.role == UserRole.adopter;
    final myReq =
        isAdopter ? adoptionCtrl.latestRequestFor(animal.id, user.id) : null;

    return Scaffold(
      appBar: AppBar(title: Text(animal.namaHewan)),
      body: SingleChildScrollView(
        padding: const EdgeInsets.all(20),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            ClipRRect(
              borderRadius: BorderRadius.circular(14),
              child: animal.fotoPath.isNotEmpty &&
                      File(animal.fotoPath).existsSync()
                  ? Image.file(
                      File(animal.fotoPath),
                      height: 220,
                      width: double.infinity,
                      fit: BoxFit.cover,
                    )
                  : Container(
                      height: 190,
                      color: Colors.orange.shade50,
                      child: const Icon(Icons.pets,
                          size: 64, color: Color(0xFFE67E22)),
                    ),
            ),
            const SizedBox(height: 16),
            Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                Text(
                  animal.namaHewan,
                  style: const TextStyle(
                      fontSize: 22, fontWeight: FontWeight.bold),
                ),
                Chip(
                  label: Text(
                    animal.sudahDiadopsi ? 'Sudah Diadopsi' : 'Siap Diadopsi',
                  ),
                ),
              ],
            ),
            const SizedBox(height: 8),
            Text('Jenis: ${animal.jenisHewan} • Usia: ${animal.usia}'),
            const SizedBox(height: 4),
            Text('Lokasi: ${animal.lokasi}'),
            const SizedBox(height: 4),
            Text('Relawan Pengelola: ${animal.relawanNama}'),
            const Divider(height: 28),
            const Text(
              'Tentang Hewan',
              style: TextStyle(fontWeight: FontWeight.bold, fontSize: 15),
            ),
            const SizedBox(height: 6),
            Text(animal.deskripsi, style: const TextStyle(height: 1.4)),
            const SizedBox(height: 24),

            // M9: Pengajuan adopsi untuk Calon Adopter
            if (isAdopter) ...[
              if (myReq != null) ...[
                Container(
                  padding: const EdgeInsets.all(14),
                  decoration: BoxDecoration(
                    color: myReq.status == AdoptionRequestStatus.disetujui
                        ? Colors.green.shade50
                        : Colors.blueGrey.shade50,
                    borderRadius: BorderRadius.circular(12),
                    border: Border.all(
                      color: myReq.status == AdoptionRequestStatus.disetujui
                          ? Colors.green.shade300
                          : Colors.grey.shade300,
                    ),
                  ),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        'Status Pengajuan Anda: ${myReq.status.label}',
                        style: const TextStyle(fontWeight: FontWeight.bold),
                      ),
                      if (myReq.status == AdoptionRequestStatus.disetujui) ...[
                        const SizedBox(height: 8),
                        Text(
                          'Hubungi Relawan (${animal.relawanNama}) di nomor ${animal.relawanKontak} untuk mengatur jadwal dan lokasi serah-terima secara langsung.',
                        ),
                      ],
                    ],
                  ),
                ),
              ] else if (!animal.sudahDiadopsi)
                FilledButton.icon(
                  onPressed: () {
                    Navigator.of(context).push(
                      MaterialPageRoute(
                        builder: (_) => PageFormPengajuan(animal: animal),
                      ),
                    );
                  },
                  icon: const Icon(Icons.favorite),
                  label: const Text('Ajukan Adopsi'),
                  style: FilledButton.styleFrom(
                    padding: const EdgeInsets.symmetric(vertical: 15),
                  ),
                ),
            ],
          ],
        ),
      ),
    );
  }
}