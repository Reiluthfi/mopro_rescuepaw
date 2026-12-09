import 'dart:typed_data';
import 'package:intl/intl.dart';
import 'package:pdf/pdf.dart';
import 'package:pdf/widgets.dart' as pw;
import 'package:printing/printing.dart';
import '../../domain/model/report_model.dart';
import '../../domain/model/user_model.dart';

class PdfExportService {
  /// M11: Mengekspor riwayat laporan yang dapat diakses pengguna ke file PDF
  static Future<void> exportReportHistory({
    required UserModel user,
    required List<ReportModel> reports,
    String filterSummary = 'Semua Laporan',
  }) async {
    final pdfBytes = await _buildPdfBytes(
      user: user,
      reports: reports,
      filterSummary: filterSummary,
    );

    final fileName =
        'RescuePaw_Laporan_${DateFormat('yyyyMMdd_HHmm').format(DateTime.now())}.pdf';

    // Membuka pratinjau cetak / simpan / bagikan PDF bawaan perangkat
    await Printing.layoutPdf(
      onLayout: (_) async => pdfBytes,
      name: fileName,
    );
  }

  static Future<Uint8List> _buildPdfBytes({
    required UserModel user,
    required List<ReportModel> reports,
    required String filterSummary,
  }) async {
    final doc = pw.Document(
      title: 'Riwayat Laporan RescuePaw',
      author: user.nama,
    );

    final dateFormatter = DateFormat('dd/MM/yyyy HH:mm');
    final generatedAt = dateFormatter.format(DateTime.now());

    doc.addPage(
      pw.MultiPage(
        pageFormat: PdfPageFormat.a4,
        margin: const pw.EdgeInsets.all(28),
        header: (context) => pw.Column(
          crossAxisAlignment: pw.CrossAxisAlignment.start,
          children: [
            pw.Row(
              mainAxisAlignment: pw.MainAxisAlignment.spaceBetween,
              children: [
                pw.Text(
                  'RESCUEPAW - RIWAYAT LAPORAN HEWAN TERLANTAR',
                  style: pw.TextStyle(
                    fontSize: 13,
                    fontWeight: pw.FontWeight.bold,
                    color: PdfColor.fromHex('#0F766E'),
                  ),
                ),
                pw.Text(
                  'Hal. ${context.pageNumber}/${context.pagesCount}',
                  style: const pw.TextStyle(fontSize: 9, color: PdfColors.grey700),
                ),
              ],
            ),
            pw.Divider(color: PdfColor.fromHex('#CCFBF1')),
            pw.SizedBox(height: 4),
          ],
        ),
        build: (context) => [
          pw.Container(
            padding: const pw.EdgeInsets.all(10),
            decoration: pw.BoxDecoration(
              color: PdfColor.fromHex('#F0F9FF'),
              borderRadius: pw.BorderRadius.circular(6),
            ),
            child: pw.Column(
              crossAxisAlignment: pw.CrossAxisAlignment.start,
              children: [
                pw.Text('Dicetak oleh : ${user.nama} (${user.role.shortLabel})',
                    style: const pw.TextStyle(fontSize: 10)),
                pw.Text('Tanggal Cetak: $generatedAt',
                    style: const pw.TextStyle(fontSize: 10)),
                pw.Text('Filter Aktif : $filterSummary',
                    style: const pw.TextStyle(fontSize: 10)),
                pw.Text('Total Data   : ${reports.length} laporan',
                    style: pw.TextStyle(
                        fontSize: 10, fontWeight: pw.FontWeight.bold)),
              ],
            ),
          ),
          pw.SizedBox(height: 14),
          if (reports.isEmpty)
            pw.Center(
              child: pw.Padding(
                padding: const pw.EdgeInsets.all(24),
                child: pw.Text('Tidak ada data laporan untuk diekspor.'),
              ),
            )
          else
            pw.TableHelper.fromTextArray(
              headerStyle: pw.TextStyle(
                fontWeight: pw.FontWeight.bold,
                color: PdfColors.white,
                fontSize: 9,
              ),
              headerDecoration:
                  const pw.BoxDecoration(color: PdfColors.orange800),
              cellStyle: const pw.TextStyle(fontSize: 8.5),
              cellAlignment: pw.Alignment.topLeft,
              columnWidths: {
                0: const pw.FixedColumnWidth(24),
                1: const pw.FixedColumnWidth(72),
                2: const pw.FixedColumnWidth(75),
                3: const pw.FlexColumnWidth(2.2),
                4: const pw.FixedColumnWidth(62),
                5: const pw.FlexColumnWidth(1.4),
              },
              headers: [
                'No',
                'Waktu',
                'Jenis & Kondisi',
                'Lokasi & Deskripsi',
                'Status',
                'Penanggung Jawab',
              ],
              data: List.generate(reports.length, (index) {
                final r = reports[index];
                return [
                  '${index + 1}',
                  dateFormatter.format(r.waktuLapor),
                  '${r.jenisHewan}\n(${r.kondisi})',
                  '${r.lokasiTeks}\n${r.deskripsi}',
                  r.status.label,
                  r.penanggungJawabNama ?? '-',
                ];
              }),
            ),
        ],
      ),
    );

    return doc.save();
  }
}