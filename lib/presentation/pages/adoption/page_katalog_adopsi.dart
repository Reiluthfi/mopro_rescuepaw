import 'dart:io';
import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../../provider/controller/adoption_controller.dart';
import '../../provider/controller/auth_controller.dart';
import '../../../domain/model/adoption_model.dart';
import '../../../domain/model/user_model.dart';
import '../../../core/theme/app_theme.dart';
import '../adoption/page_detail_hewan.dart';
import '../adoption/page_kelola_pengajuan.dart';
import '../adoption/page_tambah_adopsi.dart';

class PageKatalogAdopsi extends StatefulWidget {
  const PageKatalogAdopsi({super.key});

  @override
  State<PageKatalogAdopsi> createState() => _PageKatalogAdopsiState();
}

class _PageKatalogAdopsiState extends State<PageKatalogAdopsi> {
  String _selectedJenis = 'Semua';
  final _usiaCtrl = TextEditingController();
  final _lokasiCtrl = TextEditingController();

  final List<String> _jenisOptions = ['Semua', 'Kucing', 'Anjing', 'Lainnya'];

  @override
  void dispose() {
    _usiaCtrl.dispose();
    _lokasiCtrl.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final user = context.watch<AuthController>().currentUser;
    if (user == null) return const SizedBox.shrink();

    final adoptionCtrl = context.watch<AdoptionController>();
    final isRelawan = user.role == UserRole.relawan;

    final animals = adoptionCtrl.filterCatalog(
      jenis: _selectedJenis,
      usiaKeyword: _usiaCtrl.text,
      lokasiKeyword: _lokasiCtrl.text,
      onlyAvailable: !isRelawan,
    );

    final pendingRequestsCount = adoptionCtrl.allRequests
        .where((r) => r.status == AdoptionRequestStatus.menunggu)
        .length;

    return Scaffold(
      appBar: AppBar(
        title: Text(isRelawan ? 'Kelola Katalog Adopsi' : 'Katalog Adopsi'),
        actions: [
          if (isRelawan)
            IconButton(
              tooltip: 'Kelola Pengajuan Adopsi',
              onPressed: () {
                Navigator.of(context).push(
                  MaterialPageRoute(
                    builder: (_) => const PageKelolaPengajuan(),
                  ),
                );
              },
              icon: Badge(
                isLabelVisible: pendingRequestsCount > 0,
                backgroundColor: AppColors.accentAmber,
                textColor: AppColors.onAccentAmber,
                label: Text('$pendingRequestsCount'),
                child: const Icon(
                  Icons.inbox_outlined,
                  color: AppColors.primaryTeal,
                ),
              ),
            ),
        ],
      ),
      floatingActionButton: isRelawan
          ? FloatingActionButton.extended(
              onPressed: () {
                Navigator.of(context).push(
                  MaterialPageRoute(builder: (_) => const PageTambahAdopsi()),
                );
              },
              backgroundColor: AppColors.accentAmber,
              foregroundColor: AppColors.onAccentAmber,
              icon: const Icon(Icons.add),
              label: const Text(
                'Tambah Hewan',
                style: TextStyle(fontWeight: FontWeight.w700),
              ),
            )
          : null,
      body: Column(
        children: [
          // M8: Filter berdasarkan jenis, usia, dan lokasi
          Container(
            padding: const EdgeInsets.all(14),
            decoration: const BoxDecoration(
              color: AppColors.surface,
              border: Border(
                bottom: BorderSide(color: AppColors.border),
              ),
            ),
            child: Column(
              children: [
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
                      child: TextField(
                        controller: _usiaCtrl,
                        onChanged: (_) => setState(() {}),
                        decoration: const InputDecoration(
                          labelText: 'Filter Usia',
                          hintText: 'Mis. Bulan / Tahun',
                          isDense: true,
                        ),
                      ),
                    ),
                  ],
                ),
                const SizedBox(height: 10),
                TextField(
                  controller: _lokasiCtrl,
                  onChanged: (_) => setState(() {}),
                  decoration: InputDecoration(
                    hintText: 'Filter lokasi hewan (mis. Bandung)...',
                    prefixIcon: const Icon(
                      Icons.location_on_outlined,
                      color: AppColors.textSecondary,
                    ),
                    suffixIcon: (_selectedJenis != 'Semua' ||
                            _usiaCtrl.text.isNotEmpty ||
                            _lokasiCtrl.text.isNotEmpty)
                        ? TextButton(
                            onPressed: () {
                              setState(() {
                                _selectedJenis = 'Semua';
                                _usiaCtrl.clear();
                                _lokasiCtrl.clear();
                              });
                            },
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
          Expanded(
            child: animals.isEmpty
                ? const Center(
                    child: Text(
                      'Belum ada hewan adopsi yang sesuai filter.',
                      style: TextStyle(color: AppColors.textSecondary),
                    ),
                  )
                : ListView.builder(
                    padding: const EdgeInsets.all(16),
                    itemCount: animals.length,
                    itemBuilder: (context, index) {
                      final animal = animals[index];
                      return Card(
                        margin: const EdgeInsets.only(bottom: 12),
                        clipBehavior: Clip.antiAlias,
                        child: InkWell(
                          onTap: () {
                            Navigator.of(context).push(
                              MaterialPageRoute(
                                builder: (_) =>
                                    PageDetailHewan(animalId: animal.id),
                              ),
                            );
                          },
                          child: Row(
                            children: [
                              SizedBox(
                                width: 105,
                                height: 105,
                                child: animal.fotoPath.isNotEmpty &&
                                        File(animal.fotoPath).existsSync()
                                    ? Image.file(
                                        File(animal.fotoPath),
                                        fit: BoxFit.cover,
                                      )
                                    : Container(
                                        color: AppColors.primaryTealTint,
                                        child: const Icon(
                                          Icons.pets,
                                          size: 40,
                                          color: AppColors.primaryTeal,
                                        ),
                                      ),
                              ),
                              Expanded(
                                child: Padding(
                                  padding: const EdgeInsets.all(12),
                                  child: Column(
                                    crossAxisAlignment:
                                        CrossAxisAlignment.start,
                                    children: [
                                      Row(
                                        mainAxisAlignment:
                                            MainAxisAlignment.spaceBetween,
                                        children: [
                                          Text(
                                            animal.namaHewan,
                                            style: const TextStyle(
                                              fontSize: 16,
                                              fontWeight: FontWeight.bold,
                                              color: AppColors.textMain,
                                            ),
                                          ),
                                          if (animal.sudahDiadopsi)
                                            Container(
                                              padding:
                                                  const EdgeInsets.symmetric(
                                                horizontal: 8,
                                                vertical: 3,
                                              ),
                                              decoration: BoxDecoration(
                                                color: AppColors.successTint,
                                                borderRadius:
                                                    BorderRadius.circular(12),
                                              ),
                                              child: const Text(
                                                'Teradopsi',
                                                style: TextStyle(
                                                  fontSize: 10,
                                                  fontWeight: FontWeight.w700,
                                                  color: AppColors.success,
                                                ),
                                              ),
                                            ),
                                        ],
                                      ),
                                      const SizedBox(height: 4),
                                      Text(
                                        '${animal.jenisHewan} • Usia: ${animal.usia}',
                                        style: const TextStyle(
                                          fontSize: 12,
                                          color: AppColors.textSecondary,
                                        ),
                                      ),
                                      const SizedBox(height: 4),
                                      Row(
                                        children: [
                                          const Icon(
                                            Icons.place,
                                            size: 14,
                                            color: AppColors.primaryTeal,
                                          ),
                                          const SizedBox(width: 4),
                                          Expanded(
                                            child: Text(
                                              animal.lokasi,
                                              maxLines: 1,
                                              overflow: TextOverflow.ellipsis,
                                              style: const TextStyle(
                                                fontSize: 12,
                                                color: AppColors.textSecondary,
                                              ),
                                            ),
                                          ),
                                        ],
                                      ),
                                    ],
                                  ),
                                ),
                              ),
                            ],
                          ),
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