import 'package:flutter/material.dart';
import 'package:intl/intl.dart';
import 'package:provider/provider.dart';
import '../../provider/controller/adoption_controller.dart';
import '../../provider/controller/auth_controller.dart';
import '../../provider/controller/notification_controller.dart';
import '../../../domain/model/adoption_model.dart';

class PageKelolaPengajuan extends StatelessWidget {
  const PageKelolaPengajuan({super.key});

  @override
  Widget build(BuildContext context) {
    final user = context.watch<AuthController>().currentUser;
    if (user == null) return const SizedBox.shrink();

    final adoptionCtrl = context.watch<AdoptionController>();
    final myAnimalIds = adoptionCtrl.allAnimals
        .where((a) => a.relawanId == user.id)
        .map((a) => a.id)
        .toSet();

    final requests = adoptionCtrl.allRequests
        .where((r) => myAnimalIds.contains(r.animalId))
        .toList();

    return Scaffold(
      appBar: AppBar(title: const Text('Tinjau Pengajuan Adopsi')),
      body: requests.isEmpty
          ? const Center(
              child: Text('Belum ada permohonan adopsi masuk.'),
            )
          : ListView.builder(
              padding: const EdgeInsets.all(16),
              itemCount: requests.length,
              itemBuilder: (context, index) {
                final req = requests[index];
                final isPending = req.status == AdoptionRequestStatus.menunggu;

                return Card(
                  margin: const EdgeInsets.only(bottom: 12),
                  child: Padding(
                    padding: const EdgeInsets.all(16),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Row(
                          mainAxisAlignment: MainAxisAlignment.spaceBetween,
                          children: [
                            Text(
                              'Hewan: ${req.animalNama}',
                              style: const TextStyle(
                                  fontSize: 16, fontWeight: FontWeight.bold),
                            ),
                            Chip(label: Text(req.status.label)),
                          ],
                        ),
                        const SizedBox(height: 6),
                        Text('Pemohon : ${req.adopterNama}'),
                        Text('Domisili: ${req.adopterDomisili}'),
                        Text('Kontak  : ${req.adopterKontak}'),
                        Text(
                          'Waktu   : ${DateFormat('dd MMM yyyy, HH:mm').format(req.waktuPengajuan)}',
                          style: const TextStyle(fontSize: 12),
                        ),
                        const Divider(height: 20),
                        const Text('Alasan Adopsi:',
                            style: TextStyle(fontWeight: FontWeight.bold)),
                        const SizedBox(height: 4),
                        Text(req.alasanAdopsi),
                        if (isPending) ...[
                          const SizedBox(height: 16),
                          Row(
                            children: [
                              Expanded(
                                child: OutlinedButton.icon(
                                  onPressed: () {
                                    final err = context
                                        .read<AdoptionController>()
                                        .decideAdoptionRequest(
                                          requestId: req.id,
                                          relawan: user,
                                          approve: false,
                                          notifController: context
                                              .read<NotificationController>(),
                                        );
                                    if (err != null) {
                                      ScaffoldMessenger.of(context)
                                          .showSnackBar(
                                              SnackBar(content: Text(err)));
                                    }
                                  },
                                  icon: const Icon(Icons.close,
                                      color: Colors.red),
                                  label: const Text('Tolak',
                                      style: TextStyle(color: Colors.red)),
                                ),
                              ),
                              const SizedBox(width: 12),
                              Expanded(
                                child: FilledButton.icon(
                                  onPressed: () {
                                    final err = context
                                        .read<AdoptionController>()
                                        .decideAdoptionRequest(
                                          requestId: req.id,
                                          relawan: user,
                                          approve: true,
                                          notifController: context
                                              .read<NotificationController>(),
                                        );
                                    if (err != null) {
                                      ScaffoldMessenger.of(context)
                                          .showSnackBar(
                                              SnackBar(content: Text(err)));
                                    }
                                  },
                                  icon: const Icon(Icons.check),
                                  label: const Text('Setujui'),
                                ),
                              ),
                            ],
                          ),
                        ],
                      ],
                    ),
                  ),
                );
              },
            ),
    );
  }
}