import 'package:flutter/material.dart';
import 'package:flutter_map/flutter_map.dart';
import 'package:latlong2/latlong.dart';
import 'package:provider/provider.dart';
import '../../provider/controller/auth_controller.dart';
import '../../provider/controller/report_controller.dart';
import '../../../domain/model/report_model.dart';
import '../../../domain/model/user_model.dart';
import '../../../core/theme/app_theme.dart';
import '../report/buat_laporan_page.dart';
import '../report/report_detail_screen.dart';

class HomeScreen extends StatelessWidget {
  const HomeScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final user = context.watch<AuthController>().currentUser;
    if (user == null) return const SizedBox.shrink();

    final reportCtrl = context.watch<ReportController>();
    final reports = reportCtrl.accessibleReports(user);

    if (user.role == UserRole.relawan) {
      return _RelawanRadarView(user: user, reports: reports);
    }
    return _PelaporHomeView(user: user, reports: reports);
  }
}

class _PelaporHomeView extends StatelessWidget {
  final UserModel user;
  final List<ReportModel> reports;

  const _PelaporHomeView({required this.user, required this.reports});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text('Halo, ${user.nama}', style: const TextStyle(fontSize: 18)),
            Text(
              user.domisili ?? 'Pelapor Warga',
              style: TextStyle(fontSize: 12, color: Colors.grey.shade600),
            ),
          ],
        ),
      ),
      floatingActionButton: FloatingActionButton.extended(
        onPressed: () {
          Navigator.of(context).push(
            MaterialPageRoute(builder: (_) => const BuatLaporanPage()),
          );
        },
        icon: const Icon(Icons.add_a_photo),
        label: const Text('Lapor Hewan'),
      ),
      body: ListView(
        padding: const EdgeInsets.all(16),
        children: [
          Container(
            padding: const EdgeInsets.all(18),
            decoration: BoxDecoration(
              gradient: const LinearGradient(
                colors: [AppColors.primaryTeal, AppColors.primaryTealDark],
              ),
              borderRadius: BorderRadius.circular(16),
            ),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                const Text(
                  'Temukan Hewan Terlantar atau Terluka?',
                  style: TextStyle(
                    color: Colors.white,
                    fontSize: 17,
                    fontWeight: FontWeight.bold,
                  ),
                ),
                const SizedBox(height: 6),
                const Text(
                  'Ambil foto, tandai titik lokasi di peta, dan teruskan ke relawan terdekat.',
                  style: TextStyle(color: Colors.white70, fontSize: 13),
                ),
                const SizedBox(height: 14),
                FilledButton.tonalIcon(
                  onPressed: () {
                    Navigator.of(context).push(
                      MaterialPageRoute(
                          builder: (_) => const BuatLaporanPage()),
                    );
                  },
                  icon: const Icon(Icons.campaign),
                  label: const Text('Buat Laporan Sekarang'),
                ),
              ],
            ),
          ),
          const SizedBox(height: 20),
          const Text(
            'Laporan Terbaru Anda',
            style: TextStyle(fontSize: 16, fontWeight: FontWeight.bold),
          ),
          const SizedBox(height: 10),
          if (reports.isEmpty)
            const Padding(
              padding: EdgeInsets.symmetric(vertical: 32),
              child: Center(
                child: Text('Belum ada laporan yang Anda buat.'),
              ),
            )
          else
            ...reports.map((r) => _ReportSummaryCard(report: r)),
        ],
      ),
    );
  }
}

/// M3: Relawan melihat laporan sebagai marker pada peta & membuka detail dari marker
class _RelawanRadarView extends StatelessWidget {
  final UserModel user;
  final List<ReportModel> reports;

  const _RelawanRadarView({required this.user, required this.reports});

  Color _markerColor(ReportStatus status) {
    switch (status) {
      case ReportStatus.menunggu:
        return AppColors.warning;
      case ReportStatus.diproses:
        return AppColors.info;
      case ReportStatus.selesai:
        return AppColors.success;
    }
  }

  @override
  Widget build(BuildContext context) {
    final center = reports.isNotEmpty
        ? LatLng(reports.first.latitude, reports.first.longitude)
        : const LatLng(-6.9730, 107.6303);

    return Scaffold(
      appBar: AppBar(
        title: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            const Text('Peta Sebaran Laporan', style: TextStyle(fontSize: 18)),
            Text(
              'Area Layanan: ${user.areaLayanan ?? '-'}',
              style: TextStyle(fontSize: 12, color: Colors.grey.shade600),
            ),
          ],
        ),
      ),
      body: Column(
        children: [
          Expanded(
            flex: 3,
            child: FlutterMap(
              options: MapOptions(
                initialCenter: center,
                initialZoom: 14.5,
              ),
              children: [
                TileLayer(
                  urlTemplate: 'https://tile.openstreetmap.org/{z}/{x}/{y}.png',
                  userAgentPackageName: 'com.example.mopro_rescuepaw',
                ),
                MarkerLayer(
                  markers: reports.map((r) {
                    return Marker(
                      point: LatLng(r.latitude, r.longitude),
                      width: 46,
                      height: 46,
                      child: GestureDetector(
                        onTap: () {
                          Navigator.of(context).push(
                            MaterialPageRoute(
                              builder: (_) => ReportDetailScreen(reportId: r.id),
                            ),
                          );
                        },
                        child: Icon(
                          Icons.location_on,
                          color: _markerColor(r.status),
                          size: 42,
                        ),
                      ),
                    );
                  }).toList(),
                ),
              ],
            ),
          ),
          Expanded(
            flex: 2,
            child: ListView(
              padding: const EdgeInsets.all(14),
              children: [
                const Text(
                  'Ketuk marker di peta atau pilih laporan di bawah:',
                  style: TextStyle(fontWeight: FontWeight.bold, fontSize: 13),
                ),
                const SizedBox(height: 8),
                ...reports.map((r) => _ReportSummaryCard(report: r)),
              ],
            ),
          ),
        ],
      ),
    );
  }
}

class _ReportSummaryCard extends StatelessWidget {
  final ReportModel report;

  const _ReportSummaryCard({required this.report});

  Color _statusColor(ReportStatus s) {
    switch (s) {
      case ReportStatus.menunggu:
        return AppColors.warning;
      case ReportStatus.diproses:
        return AppColors.info;
      case ReportStatus.selesai:
        return AppColors.success;
    }
  }

  @override
  Widget build(BuildContext context) {
    return Card(
      margin: const EdgeInsets.only(bottom: 10),
      child: ListTile(
        leading: CircleAvatar(
          backgroundColor: _statusColor(report.status).withValues(alpha: 0.15),
          child: Icon(Icons.pets, color: _statusColor(report.status)),
        ),
        title: Text('${report.jenisHewan} • ${report.kondisi}',
            style: const TextStyle(fontWeight: FontWeight.bold)),
        subtitle: Text(
          report.lokasiTeks,
          maxLines: 1,
          overflow: TextOverflow.ellipsis,
        ),
        trailing: Chip(
          label: Text(
            report.status.label,
            style: TextStyle(
              fontSize: 11,
              color: _statusColor(report.status),
              fontWeight: FontWeight.bold,
            ),
          ),
        ),
        onTap: () {
          Navigator.of(context).push(
            MaterialPageRoute(
              builder: (_) => ReportDetailScreen(reportId: report.id),
            ),
          );
        },
      ),
    );
  }
}