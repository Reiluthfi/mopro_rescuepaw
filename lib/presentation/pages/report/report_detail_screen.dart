import 'dart:io';
import 'package:flutter/material.dart';
import 'package:intl/intl.dart';
import 'package:provider/provider.dart';
import '../../provider/controller/auth_controller.dart';
import '../../provider/controller/notification_controller.dart';
import '../../provider/controller/report_controller.dart';
import '../../../domain/model/report_model.dart';
import '../../../domain/model/user_model.dart';

class ReportDetailScreen extends StatelessWidget {
  final String reportId;

  const ReportDetailScreen({super.key, required this.reportId});

  @override
  Widget build(BuildContext context) {
    final user = context.watch<AuthController>().currentUser;
    final reportCtrl = context.watch<ReportController>();
    final report = reportCtrl.allReports.where((r) => r.id == reportId).firstOrNull;

    if (user == null || report == null) {
      return Scaffold(
        appBar: AppBar(title: const Text('Detail Laporan')),
        body: const Center(child: Text('Laporan tidak ditemukan.')),
      );
    }

    final isRelawan = user.role == UserRole.relawan;
    final isAssignee = report.penanggungJawabId == user.id;
    final formattedTime =
        DateFormat('dd MMM yyyy, HH:mm').format(report.waktuLapor);

    return Scaffold(
      appBar: AppBar(title: const Text('Detail Laporan')),
      body: SingleChildScrollView(
        padding: const EdgeInsets.all(20),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            // Foto bukti hewan (M4)
            ClipRRect(
              borderRadius: BorderRadius.circular(14),
              child: report.fotoPath.isNotEmpty &&
                      File(report.fotoPath).existsSync()
                  ? Image.file(
                      File(report.fotoPath),
                      height: 220,
                      width: double.infinity,
                      fit: BoxFit.cover,
                    )
                  : Container(
                      height: 180,
                      color: Colors.grey.shade200,
                      child: const Column(
                        mainAxisAlignment: MainAxisAlignment.center,
                        children: [
                          Icon(Icons.pets, size: 56, color: Colors.grey),
                          SizedBox(height: 6),
                          Text('Dokumentasi Hewan'),
                        ],
                      ),
                    ),
            ),
            const SizedBox(height: 16),
            Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                Text(
                  '${report.jenisHewan} - ${report.kondisi}',
                  style: const TextStyle(
                      fontSize: 20, fontWeight: FontWeight.bold),
                ),
                Chip(label: Text(report.status.label)),
              ],
            ),
            const SizedBox(height: 12),
            _InfoRow(icon: Icons.access_time, label: 'Waktu Lapor', value: formattedTime),
            _InfoRow(icon: Icons.person_outline, label: 'Pelapor', value: report.pelaporNama),
            _InfoRow(
              icon: Icons.location_on_outlined,
              label: 'Lokasi',
              value:
                  '${report.lokasiTeks}\n(${report.latitude.toStringAsFixed(5)}, ${report.longitude.toStringAsFixed(5)})',
            ),
            if (report.penanggungJawabNama != null)
              _InfoRow(
                icon: Icons.volunteer_activism,
                label: 'Relawan Penanggung Jawab',
                value: report.penanggungJawabNama!,
              ),
            const Divider(height: 28),
            const Text(
              'Deskripsi Kondisi',
              style: TextStyle(fontWeight: FontWeight.bold, fontSize: 15),
            ),
            const SizedBox(height: 6),
            Text(report.deskripsi, style: const TextStyle(height: 1.4)),
            const SizedBox(height: 28),

            // M5: Kontrol status khusus Relawan dengan penguncian penanggung jawab
            if (isRelawan) ...[
              if (report.status == ReportStatus.menunggu)
                FilledButton.icon(
                  onPressed: () {
                    final err = context.read<ReportController>().claimReport(
                          reportId: report.id,
                          relawan: user,
                          notifController:
                              context.read<NotificationController>(),
                        );
                    if (err != null) {
                      ScaffoldMessenger.of(context)
                          .showSnackBar(SnackBar(content: Text(err)));
                    }
                  },
                  icon: const Icon(Icons.pan_tool_alt),
                  label: const Text('Ambil Laporan (Jadi Penanggung Jawab)'),
                  style: FilledButton.styleFrom(
                    padding: const EdgeInsets.symmetric(vertical: 15),
                  ),
                )
              else if (report.status == ReportStatus.diproses && isAssignee)
                FilledButton.icon(
                  onPressed: () {
                    final err =
                        context.read<ReportController>().updateReportStatus(
                              reportId: report.id,
                              relawan: user,
                              newStatus: ReportStatus.selesai,
                              notifController:
                                  context.read<NotificationController>(),
                            );
                    if (err != null) {
                      ScaffoldMessenger.of(context)
                          .showSnackBar(SnackBar(content: Text(err)));
                    }
                  },
                  icon: const Icon(Icons.check_circle_outline),
                  label: const Text('Tandai Laporan Selesai'),
                  style: FilledButton.styleFrom(
                    backgroundColor: Colors.green.shade700,
                    padding: const EdgeInsets.symmetric(vertical: 15),
                  ),
                )
              else if (report.status == ReportStatus.diproses && !isAssignee)
                Container(
                  padding: const EdgeInsets.all(14),
                  decoration: BoxDecoration(
                    color: Colors.amber.shade50,
                    borderRadius: BorderRadius.circular(12),
                    border: Border.all(color: Colors.amber.shade300),
                  ),
                  child: Text(
                    'Laporan ini sedang ditangani oleh ${report.penanggungJawabNama}. Hanya relawan penanggung jawab yang dapat memperbarui statusnya.',
                    style: TextStyle(color: Colors.amber.shade900),
                  ),
                ),
            ],
          ],
        ),
      ),
    );
  }
}

class _InfoRow extends StatelessWidget {
  final IconData icon;
  final String label;
  final String value;

  const _InfoRow({
    required this.icon,
    required this.label,
    required this.value,
  });

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.only(bottom: 10),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Icon(icon, size: 20, color: Colors.grey.shade700),
          const SizedBox(width: 10),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(label,
                    style:
                        TextStyle(fontSize: 12, color: Colors.grey.shade600)),
                Text(value, style: const TextStyle(fontWeight: FontWeight.w500)),
              ],
            ),
          ),
        ],
      ),
    );
  }
}