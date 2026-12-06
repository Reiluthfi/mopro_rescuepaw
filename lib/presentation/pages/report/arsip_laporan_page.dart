import 'package:flutter/material.dart';
import 'package:intl/intl.dart';
import 'package:provider/provider.dart';
import '../../provider/controller/auth_controller.dart';
import '../../provider/controller/report_controller.dart';
import '../../../domain/model/report_model.dart';
import '../../../domain/model/user_model.dart';
import '../../../core/service/pdf_export_service.dart';
import '../../../core/theme/app_theme.dart';
import '../report/report_detail_screen.dart';

class ArsipLaporanPage extends StatefulWidget {
  const ArsipLaporanPage({super.key});

  @override
  State<ArsipLaporanPage> createState() => _ArsipLaporanPageState();
}

class _ArsipLaporanPageState extends State<ArsipLaporanPage> {
  final _searchCtrl = TextEditingController();
  final _lokasiFilterCtrl = TextEditingController();

  String _selectedJenis = 'Semua';
  ReportStatus? _selectedStatus;
  bool _exporting = false;

  final List<String> _jenisOptions = ['Semua', 'Kucing', 'Anjing', 'Lainnya'];

  @override
  void dispose() {
    _searchCtrl.dispose();
    _lokasiFilterCtrl.dispose();
    super.dispose();
  }

  String _buildFilterDescription() {
    final parts = <String>[];
    if (_searchCtrl.text.trim().isNotEmpty) {
      parts.add('Kata kunci: "${_searchCtrl.text.trim()}"');
    }
    if (_selectedJenis != 'Semua') {
      parts.add('Jenis: $_selectedJenis');
    }
    if (_selectedStatus != null) {
      parts.add('Status: ${_selectedStatus!.label}');
    }
    if (_lokasiFilterCtrl.text.trim().isNotEmpty) {
      parts.add('Lokasi: "${_lokasiFilterCtrl.text.trim()}"');
    }
    return parts.isEmpty ? 'Semua Laporan' : parts.join(' | ');
  }

  Future<void> _handleExportPdf(
    UserModel user,
    List<ReportModel> filteredReports,
  ) async {
    if (filteredReports.isEmpty) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          backgroundColor: AppColors.warning,
          content: Text('Tidak ada laporan yang cocok untuk diekspor ke PDF.'),
        ),
      );
      return;
    }

    setState(() => _exporting = true);
    try {
      await PdfExportService.exportReportHistory(
        user: user,
        reports: filteredReports,
        filterSummary: _buildFilterDescription(),
      );
    } catch (e) {
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Text('Gagal membuat file PDF: $e'),
            backgroundColor: AppColors.error,
          ),
        );
      }
    } finally {
      if (mounted) setState(() => _exporting = false);
    }
  }

  void _resetFilters() {
    setState(() {
      _searchCtrl.clear();
      _lokasiFilterCtrl.clear();
      _selectedJenis = 'Semua';
      _selectedStatus = null;
    });
  }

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

  Color _statusTint(ReportStatus s) {
    switch (s) {
      case ReportStatus.menunggu:
        return AppColors.warningTint;
      case ReportStatus.diproses:
        return AppColors.infoTint;
      case ReportStatus.selesai:
        return AppColors.successTint;
    }
  }

  @override
  Widget build(BuildContext context) {
    final user = context.watch<AuthController>().currentUser;
    if (user == null) return const SizedBox.shrink();

    final reportCtrl = context.watch<ReportController>();
    final filteredReports = reportCtrl.filterReports(
      user: user,
      keyword: _searchCtrl.text,
      jenisHewan: _selectedJenis,
      status: _selectedStatus,
      lokasiKeyword: _lokasiFilterCtrl.text,
    );

    final isPelapor = user.role == UserRole.pelapor;
    final hasActiveFilter = _searchCtrl.text.isNotEmpty ||
        _lokasiFilterCtrl.text.isNotEmpty ||
        _selectedJenis != 'Semua' ||
        _selectedStatus != null;

    return Scaffold(
      appBar: AppBar(
        title:
            Text(isPelapor ? 'Riwayat Laporan Saya' : 'Daftar & Arsip Laporan'),
        actions: [
          IconButton(
            tooltip: 'Ekspor Riwayat ke PDF',
            onPressed: _exporting
                ? null
                : () => _handleExportPdf(user, filteredReports),
            icon: _exporting
                ? const SizedBox(
                    width: 20,
                    height: 20,
                    child: CircularProgressIndicator(
                      strokeWidth: 2,
                      color: AppColors.primaryTeal,
                    ),
                  )
                : const Icon(
                    Icons.picture_as_pdf_outlined,
                    color: AppColors.primaryTeal,
                  ),
          ),
        ],
      ),
      body: Column(
        children: [
          // Panel Pencarian & Filter (M10)
          Container(
            padding: const EdgeInsets.fromLTRB(16, 12, 16, 12),
            decoration: const BoxDecoration(
              color: AppColors.surface,
              border: Border(
                bottom: BorderSide(color: AppColors.border),
              ),
            ),
            child: Column(
              children: [
                TextField(
                  controller: _searchCtrl,
                  onChanged: (_) => setState(() {}),
                  decoration: InputDecoration(
                    hintText: 'Cari kata kunci (deskripsi, kondisi, jenis)...',
                    prefixIcon: const Icon(
                      Icons.search,
                      color: AppColors.textSecondary,
                    ),
                    suffixIcon: _searchCtrl.text.isNotEmpty
                        ? IconButton(
                            icon: const Icon(Icons.clear),
                            onPressed: () {
                              _searchCtrl.clear();
                              setState(() {});
                            },
                          )
                        : null,
                    isDense: true,
                  ),
                ),
                const SizedBox(height: 10),
                Row(
                  children: [
                    Expanded(
                      child: DropdownButtonFormField<String>(
                        initialValue: _selectedJenis,
                        isDense: true,
                        decoration: const InputDecoration(
                          labelText: 'Jenis Hewan',
                          contentPadding: EdgeInsets.symmetric(
                              horizontal: 12, vertical: 10),
                        ),
                        items: _jenisOptions
                            .map((j) =>
                                DropdownMenuItem(value: j, child: Text(j)))
                            .toList(),
                        onChanged: (v) {
                          if (v != null) setState(() => _selectedJenis = v);
                        },
                      ),
                    ),
                    const SizedBox(width: 10),
                    Expanded(
                      child: DropdownButtonFormField<ReportStatus?>(
                        initialValue: _selectedStatus,
                        isDense: true,
                        decoration: const InputDecoration(
                          labelText: 'Status',
                          contentPadding: EdgeInsets.symmetric(
                              horizontal: 12, vertical: 10),
                        ),
                        items: [
                          const DropdownMenuItem<ReportStatus?>(
                            value: null,
                            child: Text('Semua Status'),
                          ),
                          ...ReportStatus.values.map(
                            (s) => DropdownMenuItem<ReportStatus?>(
                              value: s,
                              child: Text(s.label),
                            ),
                          ),
                        ],
                        onChanged: (v) => setState(() => _selectedStatus = v),
                      ),
                    ),
                  ],
                ),
                const SizedBox(height: 10),
                TextField(
                  controller: _lokasiFilterCtrl,
                  onChanged: (_) => setState(() {}),
                  decoration: InputDecoration(
                    hintText: 'Filter berdasarkan lokasi (mis. Bojongsoang)...',
                    prefixIcon: const Icon(
                      Icons.location_on_outlined,
                      color: AppColors.textSecondary,
                    ),
                    suffixIcon: hasActiveFilter
                        ? TextButton(
                            onPressed: _resetFilters,
                            style: TextButton.styleFrom(
                              foregroundColor: AppColors.primaryTeal,
                            ),
                            child: const Text('Reset'),
                          )
                        : null,
                    isDense: true,
                  ),
                ),
              ],
            ),
          ),
          Padding(
            padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
            child: Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                Text(
                  'Menampilkan ${filteredReports.length} laporan',
                  style: const TextStyle(
                    fontSize: 12,
                    color: AppColors.textSecondary,
                  ),
                ),
                TextButton.icon(
                  onPressed: _exporting
                      ? null
                      : () => _handleExportPdf(user, filteredReports),
                  style: TextButton.styleFrom(
                    foregroundColor: AppColors.primaryTeal,
                  ),
                  icon: const Icon(Icons.download, size: 16),
                  label: const Text(
                    'Unduh PDF',
                    style: TextStyle(fontSize: 12, fontWeight: FontWeight.w600),
                  ),
                ),
              ],
            ),
          ),
          Expanded(
            child: filteredReports.isEmpty
                ? const Center(
                    child: Text(
                      'Tidak ada laporan yang sesuai dengan filter.',
                      style: TextStyle(color: AppColors.textSecondary),
                    ),
                  )
                : ListView.builder(
                    padding: const EdgeInsets.symmetric(horizontal: 16),
                    itemCount: filteredReports.length,
                    itemBuilder: (context, index) {
                      final r = filteredReports[index];
                      final fg = _statusColor(r.status);
                      final bg = _statusTint(r.status);

                      return Card(
                        margin: const EdgeInsets.only(bottom: 10),
                        child: ListTile(
                          leading: CircleAvatar(
                            backgroundColor: bg,
                            child: Icon(Icons.pets, color: fg),
                          ),
                          title: Text(
                            '${r.jenisHewan} • ${r.kondisi}',
                            style: const TextStyle(
                              fontWeight: FontWeight.bold,
                              color: AppColors.textMain,
                            ),
                          ),
                          subtitle: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              Text(
                                r.lokasiTeks,
                                maxLines: 1,
                                overflow: TextOverflow.ellipsis,
                                style: const TextStyle(
                                  color: AppColors.textSecondary,
                                ),
                              ),
                              Text(
                                DateFormat('dd MMM yyyy, HH:mm')
                                    .format(r.waktuLapor),
                                style: const TextStyle(
                                  fontSize: 11,
                                  color: AppColors.textSecondary,
                                ),
                              ),
                            ],
                          ),
                          trailing: Container(
                            padding: const EdgeInsets.symmetric(
                              horizontal: 10,
                              vertical: 4,
                            ),
                            decoration: BoxDecoration(
                              color: bg,
                              borderRadius: BorderRadius.circular(20),
                              border: Border.all(color: fg.withValues(alpha: 0.3)),
                            ),
                            child: Text(
                              r.status.label,
                              style: TextStyle(
                                fontSize: 11,
                                fontWeight: FontWeight.w700,
                                color: fg,
                              ),
                            ),
                          ),
                          onTap: () {
                            Navigator.of(context).push(
                              MaterialPageRoute(
                                builder: (_) =>
                                    ReportDetailScreen(reportId: r.id),
                              ),
                            );
                          },
                        ),
                      );
                    },
                  ),
          ),
        ],
      ),
    );
  }
}