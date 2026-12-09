# Wiji Mobile

> Versi mobile dari **Wiji**: cek kondisi tanah dan dapet rekomendasi tanaman buat merawat atau memulihkan lahan, langsung dari HP.

**Kelompok:** D12 · **Kelas:** PBP-D · **Tema:** Sustainable Living · **Subtema:** Sustainable Soil and Land Management

**Repo web (Django):** [pbp-kelompok-d12/wiji](https://github.com/pbp-kelompok-d12/wiji) · **Desain Figma:** [Tab UI Mobile](https://www.figma.com/design/B4eTABpgEN98udSKNps3DU/Wiji?node-id=440-20) · **APK:** [unduh wiji.apk](https://github.com/pbp-kelompok-d12/wiji-mobile/releases/latest/download/wiji.apk) · **Video promosi:** [YouTube](https://www.youtube.com/watch?v=bVDzaEzhYdI)

## Tentang Aplikasi

**Wiji Mobile** bantu petani dan pemilik lahan ngurus lahannya dari HP. Pengguna bisa nyatet lahan, mesen pemeriksaan tanah, liat hasilnya, terus dapet rekomendasi tanaman yang cocok sama kondisi tanah, cuaca, dan iklim lahannya. Tanaman yang dipilih bisa disimpen jadi rencana tanam.

Aplikasi ini **nggak punya database sendiri**. Semua data tetap disimpan di [proyek web Wiji](https://github.com/pbp-kelompok-d12/wiji) (Django), terus diambil dan dikirim lewat API Django REST Framework. Jadi apa pun yang diubah di HP langsung keliatan di web, dan sebaliknya.

Nama **Wiji** dari bahasa Jawa, artinya benih.

## Video Promosi

[![Video promosi Wiji](https://img.youtube.com/vi/bVDzaEzhYdI/maxresdefault.jpg)](https://www.youtube.com/watch?v=bVDzaEzhYdI)

Tonton di YouTube: https://www.youtube.com/watch?v=bVDzaEzhYdI

Satu video (±2 menit) yang nunjukin web sama aplikasi HP sekaligus. Ceritanya sawah yang rusak abis banjir, terus gimana pemilik lahan, admin, dan petugas pakai Wiji dari daftar lahan, pesan pemeriksaan, ambil sampel, baca hasil, sampai dapet rekomendasi dan rencana tanam.

## Anggota Kelompok

| Nama | NPM | Modul |
|---|---|---|
| Rania Fauziah Nur Wahyudi | 2506595070 | A. Manajemen Lahan |
| Muhammad Osman Fardin | 2506541723 | B. Pemesanan Pemeriksaan |
| Nadya Sekar Kayrana | 2506607133 | C. Hasil Pemeriksaan Tanah |
| Yosua Peitho Purba | 2506657402 | D. Katalog Tanaman |
| Piedra Ridwan Azra Pulungan | 2506623055 | E. Rekomendasi dan Rencana Pengelolaan |

## Peran Pengguna

| Peran | Yang bisa dilakukan di aplikasi |
|---|---|
| **Pengunjung** | Liat katalog tanaman tanpa login, daftar akun, dan masuk. |
| **Pemilik Lahan** | Ngatur lahan, mesen pemeriksaan, liat dan nambah hasil pemeriksaan, dapet rekomendasi tanaman, dan bikin rencana tanam. |
| **Petugas Pemeriksa** | Liat tugas pemeriksaan, update status pemeriksaan, isi hasil, dan finalin hasil. |
| **Admin** | Kelola katalog tanaman. Urusan admin lain (nugasin petugas, jadwal final, bikin akun petugas) tetap lewat web. |

## Modul dan Pembagian Kerja

Tiap modul terdiri dari **endpoint DRF** di repo web dan **halaman Flutter** di repo ini. Rincian halaman, endpoint, dan target tiap modul ada di [docs/WORK-PLAN.md](docs/WORK-PLAN.md).

### Modul A: Manajemen Lahan
**Penanggung jawab:** Rania Fauziah Nur Wahyudi

Daftar lahan (aktif dan arsip), tambah dan ubah lahan lengkap dengan pencarian alamat, detail lahan, serta arsip, pulihkan, dan hapus.

### Modul B: Pemesanan Pemeriksaan
**Penanggung jawab:** Muhammad Osman Fardin

Pemilik mesen pemeriksaan, liat status dan riwayatnya, batal, atau minta jadwal ulang. Petugas liat tugasnya dan majuin status dari dijadwalkan sampai diproses.

### Modul C: Hasil Pemeriksaan Tanah
**Penanggung jawab:** Nadya Sekar Kayrana

Daftar dan detail hasil (pH, kelembapan, tekstur, unsur hara, kontaminan). Pemilik bisa masukin hasil mandiri, petugas ngisi dan finalin hasil buat pesanan yang lagi diproses.

### Modul D: Katalog Tanaman
**Penanggung jawab:** Yosua Peitho Purba

Katalog yang bisa dibuka tanpa login, lengkap dengan pencarian dan filter (tujuan, jenis, ketersediaan di Indonesia) dan detail tanaman beserta sumbernya. Admin bisa nambah, ngubah, ngarsipin, dan ngapus tanaman.

### Modul E: Rekomendasi dan Rencana Pengelolaan
**Penanggung jawab:** Piedra Ridwan Azra Pulungan

Rekomendasi tanaman per lahan berdasarkan hasil pemeriksaan final dan tujuan lahan, lengkap dengan skor dan alasannya. Rekomendasi bisa disimpen jadi rencana tanam, terus diubah statusnya atau dihapus.

## Alur Integrasi Data

```mermaid
sequenceDiagram
    actor U as Pengguna
    participant F as Aplikasi Flutter
    participant API as Django REST Framework (PWS)
    participant DB as Database Wiji

    U->>F: Buka halaman atau kirim form
    F->>API: Request HTTP async ke /api/v1/...
    API->>API: Cek login, cek izin, validasi pakai serializer
    API->>DB: Baca atau simpan data (aturannya sama kayak web)
    DB-->>API: Data
    API-->>F: Respons JSON
    F->>F: JSON diubah jadi objek Dart (fromJson)
    F-->>U: Data tampil di widget
```

1. **Satu sumber data.** Web dan aplikasi HP pakai database yang sama di PWS. Aplikasi HP nggak nyimpen data sendiri.
2. **Request.** Tiap halaman manggil endpoint di `/api/v1/` secara asinkron (`async`/`await`) lewat satu `ApiClient` bareng. Request yang butuh login bawa tanda login dari halaman masuk.
3. **Di server.** DRF ngecek siapa yang ngirim (autentikasi), boleh atau nggak (permission), terus serializer ngecek isi data. Logika bisnisnya manggil fungsi yang sama dengan web, jadi aturan kayak "satu lahan cuma boleh satu pesanan aktif" berlaku di dua-duanya.
4. **Respons.** Server balikin JSON. Kalau gagal, balikin kode status (400, 401, 403, 404) plus pesan error bahasa Indonesia.
5. **Di aplikasi.** JSON diubah jadi class model (`fromJson`), terus ditampilin di widget. Tiap halaman punya keadaan loading, gagal, dan kosong. Habis nambah atau ngubah data, aplikasi ngambil ulang datanya biar tampilannya sesuai server.

## Endpoint API

Semua endpoint ada di web Wiji, di bawah `/api/v1/`, dan dibikin pakai Django REST Framework. Login dari HP pakai token: `auth/login/` atau `auth/register/` ngasih token, terus aplikasi ngirimnya di header `Authorization: Token <token>` buat semua endpoint lain. Di web tetap bisa pakai sesi login biasa.

Semua endpoint di bawah udah jalan di PWS. Akses "Semua" artinya bisa tanpa login.

| Modul | Method | Endpoint | Akses | Fungsi |
|---|---|---|---|---|
| Bersama | POST | `auth/login/` | Semua | Masuk, balikin token plus data akun |
| Bersama | POST | `auth/register/` | Semua | Daftar akun pemilik lahan, langsung dapet token |
| Bersama | POST | `auth/logout/` | Login | Keluar, token-nya dihapus |
| Bersama | GET | `auth/me/` | Login | Data akun yang lagi login (nama, peran) |
| A. Lahan | GET | `lahan/` | Pemilik | Lahan sendiri, bisa difilter `?status=` (`active`, `archived`, `draft`) dan dicari `?q=` |
| A. Lahan | POST | `lahan/` | Pemilik | Tambah lahan baru |
| A. Lahan | GET | `lahan/<uuid>/` | Pemilik | Detail lahan |
| A. Lahan | PATCH | `lahan/<uuid>/` | Pemilik | Ubah data lahan |
| A. Lahan | DELETE | `lahan/<uuid>/` | Pemilik | Hapus lahan (cuma lahan draf yang belum punya riwayat) |
| A. Lahan | POST | `lahan/<uuid>/arsip/` | Pemilik | Arsipkan lahan |
| A. Lahan | POST | `lahan/<uuid>/pulihkan/` | Pemilik | Balikin lahan dari arsip |
| A. Lahan | GET | `tujuan-pengelolaan/` | Pemilik | Pilihan tujuan pengelolaan buat form lahan |
| A. Lahan | GET | `lokasi/cari/` | Login | Cari lokasi dari nama tempat |
| A. Lahan | GET | `lokasi/reverse/` | Login | Ubah titik di peta jadi alamat |
| A. Lahan | GET | `lokasi/cuaca-iklim/` | Login | Cuaca terkini (Open-Meteo) sama iklim historis (NASA POWER) di satu titik |
| B. Pemesanan | GET | `jenis-pemeriksaan/` | Login | Pilihan jenis pemeriksaan yang aktif |
| B. Pemesanan | GET | `pesanan/` | Pemilik | Pesanan sendiri, bisa difilter `?status=` |
| B. Pemesanan | POST | `pesanan/` | Pemilik | Pesan pemeriksaan baru |
| B. Pemesanan | GET | `pesanan/pilihan-lahan/` | Pemilik | Lahan buat form pesan, plus bisa dipesan atau nggak dan alasannya |
| B. Pemesanan | GET | `pesanan/<id>/` | Pemilik | Detail pesanan plus riwayat dan tombol yang boleh muncul |
| B. Pemesanan | PATCH | `pesanan/<id>/` | Pemilik | Ubah usulan tanggal, sesi, catatan (cuma pas masih Diajukan) |
| B. Pemesanan | POST | `pesanan/<id>/batalkan/` | Pemilik | Batalin pesanan, alasan wajib |
| B. Pemesanan | POST | `pesanan/<id>/jadwal-ulang/` | Pemilik | Minta jadwal ulang, status balik ke Dikonfirmasi |
| B. Pemesanan | GET | `tugas/` | Petugas | Tugas sendiri, jadwal terdekat duluan, bisa difilter `?status=` |
| B. Pemesanan | GET | `tugas/<id>/` | Petugas | Detail tugas plus lokasi lahan dan pemilik |
| B. Pemesanan | POST | `tugas/<id>/lanjut/` | Petugas | Majuin status satu langkah (Dijadwalkan → Sampel diambil → Diproses) |
| C. Hasil | GET | `hasil/` | Login | Hasil yang boleh diliat, bisa difilter `?lahan=` dan `?asal=` |
| C. Hasil | POST | `hasil/` | Pemilik | Tambah hasil mandiri (dari lab lain) |
| C. Hasil | GET | `hasil/<id>/` | Login | Detail hasil plus unsur hara dan kontaminan |
| C. Hasil | PATCH, DELETE | `hasil/<id>/` | Pemilik | Ubah atau hapus hasil mandiri sendiri (ditolak kalau udah dipakai rencana tanam) |
| C. Hasil | GET | `hasil/pilihan-lahan/` | Pemilik | Lahan buat form hasil mandiri |
| C. Hasil | GET | `hasil/jenis-kontaminan/` | Pemilik, petugas | Pilihan kontaminan buat form temuan |
| C. Hasil | POST | `hasil/<id>/unsur-hara/` | Pemilik, petugas | Tambah pengukuran unsur hara |
| C. Hasil | PATCH, DELETE | `unsur-hara/<id>/` | Pemilik, petugas | Ubah atau hapus pengukuran unsur hara |
| C. Hasil | POST | `hasil/<id>/kontaminan/` | Pemilik, petugas | Tambah temuan kontaminan |
| C. Hasil | PATCH, DELETE | `kontaminan/<id>/` | Pemilik, petugas | Ubah atau hapus temuan kontaminan |
| C. Hasil | GET | `tugas/<pesanan_id>/hasil/` | Petugas | Draf hasil buat satu tugas (kosong kalau belum ada) |
| C. Hasil | POST | `tugas/<pesanan_id>/hasil/` | Petugas | Bikin atau ubah data dasar draf hasil (cuma pas pesanan Diproses) |
| C. Hasil | POST | `hasil/<id>/finalisasi/` | Petugas | Finalin hasil, pesanannya otomatis jadi Selesai |
| D. Katalog | GET | `tanaman/` | Semua | Daftar tanaman, bisa difilter `?q=`, `?tujuan=`, `?jenis=`, `?lokal=1`, dan `?arsip=1` (admin) |
| D. Katalog | POST | `tanaman/` | Admin | Tambah tanaman |
| D. Katalog | GET | `tanaman/<id>/` | Semua | Detail tanaman plus kontaminan yang bisa ditangani dan referensinya |
| D. Katalog | PATCH, DELETE | `tanaman/<id>/` | Admin | Ubah atau hapus tanaman (hapus ditolak kalau udah dipakai rekomendasi) |
| D. Katalog | POST | `tanaman/<id>/arsip/` | Admin | Arsipkan tanaman biar nggak muncul ke pengunjung |
| D. Katalog | POST | `tanaman/<id>/pulihkan/` | Admin | Balikin tanaman dari arsip |
| D. Katalog | GET | `jenis-kontaminan/` | Semua | Daftar jenis kontaminan |
| E. Rekomendasi | GET | `lahan/<uuid>/rekomendasi/` | Pemilik | Tanaman yang cocok buat satu lahan, pakai `?hasil=` dan `?tujuan=` |
| E. Rekomendasi | GET | `rencana/` | Pemilik | Rencana tanam sendiri |
| E. Rekomendasi | POST | `rencana/` | Pemilik | Simpan tanaman rekomendasi jadi rencana tanam |
| E. Rekomendasi | GET | `rencana/<id>/` | Pemilik | Detail rencana tanam |
| E. Rekomendasi | PATCH | `rencana/<id>/` | Pemilik | Ubah rencana atau statusnya (Direncanakan, Berjalan, Selesai) |
| E. Rekomendasi | DELETE | `rencana/<id>/` | Pemilik | Hapus rencana tanam |

Web juga punya `lahan/tujuan/`, `lahan/cari-lokasi/`, `lahan/reverse-lokasi/`, dan `lahan/<uuid>/hapus/`. Isinya sama kayak endpoint Modul A di atas, cuma alamatnya beda.

Cara nyoba: masuk lewat `/api-auth/login/` di web Wiji, terus buka alamat endpoint-nya. Yang keluar halaman Browsable API dari DRF.

Rincian tiap endpoint (method, akses, dan yang wajib jalan pas Checkpoint 1) ada di [docs/WORK-PLAN.md](docs/WORK-PLAN.md).

## Teknologi

| Bagian | Yang dipakai |
|---|---|
| Aplikasi mobile | Flutter 3.47, Dart 3.13, `material_ui`, `http` |
| Web service | Django 5.2, Django REST Framework |
| Build APK | GitHub Actions, hasilnya di GitHub Release |

## Menjalankan Secara Lokal

Butuh Flutter 3.47 (Dart 3.13) atau lebih baru. Cek pakai `flutter --version`.

```bash
git clone https://github.com/pbp-kelompok-d12/wiji-mobile.git
cd wiji-mobile
flutter pub get
flutter run              # pilih emulator Android, HP, atau Chrome
```

Pertama kali dibuka, aplikasi nampilin layar pembuka terus halaman masuk. Akun yang dipakai sama kayak akun di web Wiji, atau daftar akun pemilik lahan baru langsung dari aplikasi. Habis masuk, aplikasi inget login-nya sampai kamu pilih **Keluar** di halaman Akun (ketuk avatar di beranda, atau tab Akun buat petugas dan admin).

Navigasinya pakai bar bawah yang isinya ikut peran:

| Peran | Tab di bar bawah |
|---|---|
| Pemilik lahan | Beranda, Lahan, Pesanan, Hasil, Tanaman (Rekomendasi, Rencana, Katalog) |
| Petugas | Tugas, Hasil, Katalog, Akun |
| Admin | Katalog, Akun |

Ngecek kode sebelum bikin PR:

```bash
flutter analyze
flutter test
```

Bawaannya aplikasi nyambung ke server Wiji. Kalau mau nyambung ke server Django di laptop sendiri, kasih alamatnya pas `flutter run`:

```bash
flutter run -d chrome --dart-define=API_BASE_URL=http://127.0.0.1:8000
flutter run --dart-define=API_BASE_URL=http://10.0.2.2:8000   # emulator Android
```

Di emulator Android, `127.0.0.1` itu emulatornya sendiri, makanya pakai `10.0.2.2`. Kalau pakai Chrome, server Django-nya harus ngizinin CORS dulu biar request dari browser nggak ditolak.

## Bikin dan Rilis APK

APK dibikin GitHub Actions (`.github/workflows/apk.yml`).

- Tiap PR ke `main`: `flutter analyze`, `flutter test`, terus build APK. Kalau ada yang gagal, PR-nya ketahuan merah sebelum di-merge. APK hasil build-nya bisa diunduh di halaman run (bagian Artifacts).
- Rilis: buka tab **Actions** → **APK** → **Run workflow**, isi versi baru (misal `v1.0.1`). APK-nya masuk ke [Releases](https://github.com/pbp-kelompok-d12/wiji-mobile/releases) dengan nama `wiji.apk`, dan tautan unduh di atas otomatis ngarah ke rilis terbaru.

Build sendiri di laptop:

```bash
flutter build apk --release   # hasilnya di build/app/outputs/flutter-apk/app-release.apk
```

Ikon aplikasi pakai logo Wiji (`assets/icon/wiji-icon.png`, sama kayak favicon web). Kalau logonya ganti, timpa file itu terus jalanin `dart run flutter_launcher_icons`.

## Struktur Proyek

```
lib/
├── main.dart          # titik masuk aplikasi
├── core/              # dipakai bareng semua modul
│   ├── api/           # ApiClient dan alamat server
│   ├── theme/         # warna, tema, dan jarak Wiji
│   ├── utils/         # format tanggal
│   └── widgets/       # judul halaman, bar atas, segmen, plus tampilan loading, gagal, dan kosong
└── features/
    ├── auth/          # layar pembuka, masuk, daftar, akun, dan sesi login
    ├── home/          # beranda, bar navigasi bawah, dan tab per peran
    ├── lahan/         # Modul A
    ├── pemeriksaan/   # Modul B
    ├── hasil/         # Modul C
    ├── katalog/       # Modul D
    └── rekomendasi/   # Modul E
assets/images/         # logo dan foto buat layar pembuka, masuk, dan daftar
assets/icon/           # logo Wiji buat ikon aplikasi
assets/fonts/          # font dari desain (Plus Jakarta Sans, Bricolage Grotesque, Fraunces) plus lisensi OFL
test/                  # test ApiClient, login, beranda, navigasi, dan Modul B
docs/                  # rencana kerja dan AI disclosure
```

## Alur Kerja Tim

```
feat/...  ─┐
fix/...   ─┼──►  main
docs/...  ─┘
```

- Branch baru selalu dari `main` terbaru (`git pull` dulu), terus PR ke `main` dan di-review satu teman.
- Nggak ada commit langsung ke `main`.
- Pesan commit pakai gaya conventional commit (`feat:`, `fix:`, `docs:`, `test:`, `style:`, `chore:`).
- Endpoint API dikerjain di repo proyek web, alurnya sama: branch dari `main`, PR ke `main`.



## AI Disclosure

Analisis pemakaian AI dicatat per modul di folder [`docs/ai-disclosure/`](docs/ai-disclosure/). Tiap berkas ngerangkum alat dan bentuk bantuan AI serta peninjauan hasilnya, dan tingkat detailnya ngikutin pengalaman tiap modul.

- [Modul B: Pemesanan Pemeriksaan](docs/ai-disclosure/modul-b.md)
- [Modul C: Hasil Pemeriksaan Tanah](docs/ai-disclosure/modul-c.md)
- [Modul D: Katalog Tanaman](docs/ai-disclosure/modul-d.md)
- [Modul E: Recommendations and Management Plans](docs/ai-disclosure/modul-e.md)

Penanggung jawab modul lain nambahin berkasnya sendiri di folder yang sama (`modul-a.md`).




## Tautan

- Repo web (Django dan API DRF): https://github.com/pbp-kelompok-d12/wiji
- Rencana kerja: [docs/WORK-PLAN.md](docs/WORK-PLAN.md)
- Figma: [Wiji — tab UI Mobile](https://www.figma.com/design/B4eTABpgEN98udSKNps3DU/Wiji?node-id=440-20)
- APK: [unduh wiji.apk](https://github.com/pbp-kelompok-d12/wiji-mobile/releases/latest/download/wiji.apk) · [semua rilis](https://github.com/pbp-kelompok-d12/wiji-mobile/releases)
- Video promosi: https://www.youtube.com/watch?v=bVDzaEzhYdI
