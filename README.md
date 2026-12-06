# RescuePaw (`RescuePaw_SE-48-04`)

**RescuePaw** adalah aplikasi perangkat bergerak (*mobile application*) berbasis Flutter yang menghubungkan pelapor/warga penemu hewan terlantar, relawan penyelamat (*rescuer*), dan calon adopter dalam satu platform terkoordinasi.

---

## Anggota Kelompok — Paw Patrol (Kelas SE-48-04)

| No | Nama Lengkap | NIM | Peran / Kontribusi |
| :--- | :--- | :--- | :--- |
| 1 | **Reiluthfi Shidqi Wienarya** | `103022300112` | Arsitektur Aplikasi, Manajemen Laporan & Peta Lokasi |
| 2 | **Rosa Ardila** | `103022400022` | Autentikasi, Manajemen Peran & Profil Pengguna |
| 3 | **Nasywa Azalia Andrean** | `103022430012` | Katalog Adopsi, Pengajuan & Tinjauan Adopsi |
| 4 | **Rodzy Mahri Salim** | `103022400001` | Sistem Notifikasi, Pencarian/Filter & Ekspor Riwayat PDF |

---

## Latar Belakang & Solusi

Penanganan hewan terlantar atau terluka sering terhambat karena laporan tersebar di media sosial tanpa titik lokasi yang akurat, bukti kondisi yang jelas, maupun pelacakan status penanganan. RescuePaw menyediakan alur terstruktur dari penemuan hingga adopsi:
1. **Pelapor / Warga** mengambil foto hewan, menandai titik lokasi di peta, dan memantau progres penanganan secara real-time.
2. **Relawan / Rescuer** melihat sebaran laporan melalui marker peta, mengklaim laporan sebagai penanggung jawab tunggal (*anti-duplikasi*), memperbarui status (`Menunggu` → `Diproses` → `Selesai`), serta mengelola katalog hewan siap adopsi.
3. **Calon Adopter** menelusuri katalog adopsi berdasarkan jenis, usia, dan lokasi, lalu mengajukan permohonan adopsi langsung dari aplikasi.

---

## Daftar Fitur Utama (Berdasarkan PRD)

- **M1 — Registrasi & Login Multi-Peran:** Mendukung peran *Pelapor*, *Relawan*, dan *Calon Adopter* dengan navigasi serta hak akses sesuai peran.
- **M2 — Pembuatan Laporan Hewan Terlantar:** Formulir laporan tervalidasi (jenis hewan, kondisi, deskripsi, foto bukti, dan titik koordinat).
- **M3 — Lokasi & Peta Interaktif:** Penandaan pin lokasi penemuan oleh pelapor dan tampilan marker interaktif bagi relawan untuk membuka detail laporan.
- **M4 — Daftar & Detail Laporan:** Menampilkan foto bukti, koordinat/patokan lokasi, kondisi, waktu pelaporan, serta status terkini.
- **M5 — Pengambilan Laporan & Penguncian Penanggung Jawab:** Relawan pertama yang memilih *Ambil Laporan* otomatis dikunci sebagai penanggung jawab untuk mencegah penanganan ganda.
- **M6 — Pusat Notifikasi:** Notifikasi laporan baru untuk relawan, pembaruan status laporan untuk pelapor, dan keputusan permohonan adopsi untuk calon adopter.
- **M7 — Kamera & Galeri dengan Pratinjau:** Pengambilan foto langsung dari kamera perangkat maupun galeri lengkap dengan pratinjau sebelum unggah.
- **M8 — Katalog Adopsi:** Pengelolaan daftar hewan siap adopsi oleh relawan serta filter berdasarkan jenis hewan, usia, dan lokasi.
- **M9 — Pengajuan & Keputusan Adopsi:** Pengajuan adopsi oleh calon adopter (lokal maupun luar kota), peninjauan oleh relawan (*Setujui* / *Tolak*), dan informasi kontak serah-terima setelah disetujui.
- **M10 — Pencarian & Filter Multi-Kriteria:** Pencarian laporan berdasarkan kata kunci serta penyaringan berdasarkan jenis hewan, status, dan lokasi.
- **M11 — Ekspor Riwayat Laporan ke PDF:** Pembuatan dan pengunduhan dokumen ringkasan riwayat laporan dalam format PDF.
- **M12 — Manajemen Akun & Profil:** Pembaruan biodata sesuai peran (domisili untuk Pelapor/Adopter; komunitas/shelter dan area layanan untuk Relawan).

---

## Arsitektur Project (Clean Architecture)

Struktur kode pada direktori `lib/` dipisahkan ke dalam empat lapisan utama untuk menjaga keterbacaan, modularitas, dan kemudahan pengujian:

```text
lib/
├── core/                  # Tema aplikasi (AppTheme), layanan utilitas (PDF Export, Notifikasi), & klien API
├── domain/                # Entitas bisnis (UserModel, ReportModel, AdoptionModel) & kontrak repository
├── data/                  # Implementasi repository & sumber data REST API (Remote DataSource)
└── presentation/          # Antarmuka pengguna (Pages) & State Management (ChangeNotifier Providers)
```

---

## Daftar Library / Package Pihak Ketiga (Ketentuan C.1.4)

Sesuai ketentuan teknis proyek, berikut daftar library pihak ketiga yang digunakan beserta fungsinya:

| Package | Versi | Fungsi & Mekanisme Penggunaan |
| :--- | :--- | :--- |
| `provider` | `^6.1.2` | State management berbasis `ChangeNotifier` untuk memisahkan logika bisnis dari lapisan UI (`AuthController`, `ReportController`, `AdoptionController`, `NotificationController`). |
| `flutter_map` & `latlong2` | `^7.0.2` / `^0.9.1` | Menampilkan peta interaktif, penandaan pin titik lokasi oleh pelapor, serta visualisasi marker laporan bagi relawan. |
| `geolocator` | `^13.0.1` | Mengambil koordinat GPS perangkat secara real-time saat pelapor menandai lokasi penemuan hewan. |
| `image_picker` | `^1.1.2` | Mengakses kamera dan galeri perangkat untuk melampirkan foto bukti kondisi hewan pada laporan dan katalog adopsi. |
| `pdf` & `printing` | `^3.11.1` / `^5.13.4` | Membuat dokumen laporan berformat PDF secara dinamis serta menampilkan pratinjau cetak/simpan/bagikan bawaan perangkat. |
| `intl` | `^0.19.0` | Pemformatan tanggal dan waktu laporan, notifikasi, pengajuan adopsi, serta timestamp ekspor PDF. |
| `http` | `^1.2.2` | Komunikasi pertukaran data HTTP/REST API dengan server database utama. |

---

## Cara Menjalankan Aplikasi

1. Pastikan Flutter SDK (`^3.5.0`) telah terpasang.
2. Clone repository dan masuk ke direktori proyek:
   ```bash
   git clone <url-repository-github>
   cd mopro_rescuepaw
   ```
3. Unduh seluruh dependensi:
   ```bash
   flutter pub get
   ```
4. Jalankan aplikasi pada emulator atau perangkat Android:
   ```bash
   flutter run
   ```

### Akun Demo Cepat (Pengujian Peran)
Pada halaman **Login**, tersedia tombol *Akun Cepat (Demo Peran)* untuk menguji alur tiap pengguna:
- **Pelapor:** `pelapor@rescuepaw.id` | Password: `password123`
- **Relawan:** `relawan@rescuepaw.id` | Password: `password123`
- **Calon Adopter:** `adopter@rescuepaw.id` | Password: `password123`

---

## Demo Aplikasi

- **Tautan Video Demo:** *(Tambahkan link Google Drive / YouTube demo aplikasi di sini)*
- **Tangkapan Layar (Screenshots):** *(Tambahkan screenshot alur Pelapor, Peta Relawan, Katalog Adopsi, dan Ekspor PDF sebelum pengumpulan final)*