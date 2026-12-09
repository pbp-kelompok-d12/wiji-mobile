# AI Disclosure: Modul B (Pemesanan Pemeriksaan)

**Penanggung jawab:** Muhammad Osman Fardin

Pengembangan Modul B versi mobile (halaman Flutter di repo ini dan endpoint Django REST Framework di repo web), beserta beberapa pekerjaan bersama seperti kerangka aplikasi, login, navigasi, dan rilis APK, memakai **Claude Code (Anthropic)** sebagai alat bantu di terminal. AI tidak menjadi sumber kebenaran tunggal. Arah dan keputusan datang dariku, dan hasilnya selalu dibaca, dijalankan, dan dites sebelum dipakai.

## Alat yang dipakai

| Alat | Dipakai untuk |
|---|---|
| Claude Code (CLI) | Menulis dan menjalankan kode Flutter, endpoint DRF, tes, dan dokumen di kedua repositori, serta menjalankan aplikasi di browser ukuran HP dan emulator Android |
| Claude Artifacts | Membuat kanvas rancangan layar HP sebelum dipindah ke Figma |
| Figma MCP | Memindahkan rancangan layar HP ke halaman "UI Mobile" di file Figma proyek |

## Tujuan penggunaan

- Memecah ketentuan Proyek Akhir menjadi rencana kerja tiap modul (`docs/WORK-PLAN.md`) dan urutan issue.
- Membuat rancangan awal endpoint DRF Modul B dan login token di repo web, lengkap dengan tes.
- Membuat rancangan awal model, service, widget, layar, dan tes Flutter untuk Modul B.
- Menyusun bagian yang dipakai bersama: proyek Flutter, `ApiClient`, sesi login, navigasi bawah per peran, tema, dan font.
- Membuat rancangan layar HP sebelum dikodekan, lalu memindahkannya ke Figma.
- Menyiapkan workflow GitHub Actions untuk build dan rilis APK.
- Menyiapkan dokumentasi, termasuk README, daftar endpoint, dan deskripsi Pull Request.

## Strategi prompt

Setiap sesi dimulai dengan file catatan proyek (disimpan lokal) yang berisi aturan kerja, supaya aturan itu berlaku di sesi berikutnya. Aturan utamanya:

- Semua perintah git (commit, branch, merge) kujalankan sendiri. AI hanya menulis kode dan menyiapkan daftar commit kecil beserta pesannya dan deskripsi PR, jadi setiap perubahan kubaca dulu sebelum di-commit.
- Data di aplikasi selalu diambil dari API DRF di proyek web, bukan data statis.
- Tampilan mengikuti halaman "UI Mobile" di Figma.
- Bahasa tulisan dan komentar kode santai dan singkat, penamaan memakai bahasa Indonesia sesuai kesepakatan tim.

Prompt biasanya berupa tujuan singkat plus batasan, lalu kuarahkan lewat umpan balik setelah hasilnya kucoba.

## Contoh penerapan

Contoh prompt di bawah ditulis ulang secara ringkas dari permintaan yang sebenarnya.

| Tujuan | Contoh prompt | Hasil bantuan AI | Peninjauan dan perbaikan manual |
|---|---|---|---|
| Perencanaan | Susun rencana kerja tiap modul dan urutan issue untuk Checkpoint 1 berdasarkan soal Proyek Akhir. | `docs/WORK-PLAN.md`, urutan issue beserta ketergantungannya, dan README Checkpoint 1. | Pembagian modul mengikuti PTS dan disepakati bareng tim. |
| Kerangka aplikasi | Siapkan proyek Flutter dengan `material_ui` seperti Tutorial 09, plus `ApiClient` yang dipakai semua modul. | Proyek Flutter, tema warna Wiji, `ApiClient`, tampilan loading, gagal, dan kosong, serta tesnya. | Dijalankan ke Django lokal sebelum PR dibuka. |
| API | Buat endpoint DRF Modul B dengan pola Tutorial 07 (`@api_view`, serializer, permission class) di `/api/v1/`, lengkap dengan tes. | Serializer, view, URL, dan tes untuk pesanan, aksi pesanan (batal, ubah, jadwal ulang), dan tugas petugas. | Endpoint memanggil fungsi yang sama dengan halaman web (`pemesanan.py`, `services.py`), jadi tidak ada aturan status baru khusus API. |
| Login | Login di HP pakai token DRF, dan sesi tetap tersimpan waktu aplikasi dibuka ulang. | Endpoint masuk, daftar, keluar, dan `me` di web; `Sesi`, layar pembuka, masuk, dan daftar di Flutter; serta tesnya. | Keputusan memakai token kucatat di README dan rencana kerja. Alurnya kucoba di browser ukuran HP: daftar, buka ulang, keluar, dan password salah. |
| Desain antarmuka | Buat rancangan layar HP untuk semua modul, lalu pindahkan ke Figma per modul. | Kanvas rancangan 33 layar dan halaman "UI Mobile" di Figma dengan enam bagian. | Keputusan desain (navigasi bawah per peran, form pesan tiga langkah, aksi berisiko di bottom sheet) kupilih sebelum dikodekan. |
| Modul B | Kerjakan halaman Modul B sesuai Figma: daftar pesanan berjalan dan riwayat, detail, form pesan tiga langkah, sheet aksi, serta daftar dan detail tugas petugas. | Model, service, widget (badge status, kartu jadwal, timeline), layar, dan 18 tes. | Dicoba ke Django lokal sebelum PR dibuka. |
| Integrasi tim | Test Modul B merah setelah PR Modul C masuk. Cari penyebabnya. | Penelusuran: detail tugas sekarang menampilkan tombol "Isi hasil" dari Modul C, tapi test masih mencari catatan lama. | Perubahan Modul C dipertahankan, yang kusesuaikan test milikku. |
| Deployment | Bikin APK lewat GitHub Actions lalu unggah ke GitHub Release. | Workflow `apk.yml` (analyze, test, dan build di setiap PR, rilis manual) dan ikon aplikasi dari logo Wiji. | APK dicoba dipasang di emulator Android 16 dan berhasil mengambil data dari PWS. |
| Perbaikan bug | Akun yang sudah daftar hilang setiap PWS di-deploy ulang. Cari penyebabnya. | Penelusuran: SQLite ikut terhapus karena container dibuat ulang, lalu Django dipindah ke PostgreSQL kalau `DB_HOST` diisi. | Variabel database kuisi sendiri di dashboard PWS, lalu log deploy kucek. |
| Perapian tampilan | Angka dari API tampil dengan nol berlebih di belakang koma, dan label aksi lahan masih bahasa Inggris. | Helper perapi angka, perbaikan tampilan nilai kontaminan, dan label aksi lahan berbahasa Indonesia. | Perubahannya menyentuh layar Modul A dan C, jadi kubuka sebagai PR terpisah. |

## Keterbatasan dan perbaikan manual

- **Patch untuk repo web sempat rusak.** Karena branch lokal web ketinggalan, satu perubahan dikirim lewat file patch. Patch pertama dibuat dengan `diff` bawaan macOS, dan tiga baris di `recommendations/services.py` jadi tergabung sehingga Django gagal jalan (`IndentationError`). Ketahuan dari CI PR yang merah, lalu diperbaiki di commit terpisah. Patch berikutnya dibuat dengan `git diff` dan dicek ulang sebelum dipakai.
- **Repo mobile awalnya belum punya CI.** Test Modul B yang merah sejak tombol "Isi hasil" masuk baru ketahuan belakangan. Sejak workflow APK ada, `flutter analyze` dan `flutter test` jalan di setiap PR.
- **Desain Figma belum memakai komponen.** Layar di halaman "UI Mobile" masih berupa frame hasil tangkapan HTML, belum komponen design system, jadi perubahan desain harus diubah per layar.
- **Bergantung pada endpoint teman.** Beberapa layar sempat menampilkan error 404 karena endpoint modul lain belum ada di web, misalnya katalog sebelum endpoint `tanaman/` dibuat. Ini bukan bug di aplikasi, tapi perlu dicek ulang setiap ada perubahan dari teman.
- **Pengecekan terbatas di emulator dan browser.** Tampilan dicek di emulator Android dan browser ukuran HP, bukan di HP fisik. APK juga masih ditandatangani kunci debug.

## Pengecekan

```bash
flutter analyze
flutter test
```

Setiap Pull Request ke `main` menjalankan `flutter analyze`, `flutter test`, dan build APK lewat GitHub Actions. Saat dokumen ini ditulis, `flutter analyze` tidak menemukan masalah dan 97 tes seluruh aplikasi lulus, 18 di antaranya tes Modul B. Endpoint DRF Modul B dan login dites di repo web (`inspections/tests/test_api_v1.py`, `inspections/tests/test_api_v1_aksi.py`, `accounts/test_api_auth.py`, `accounts/test_api_v1.py`, total 64 tes) dan ikut dijalankan GitHub Actions di setiap PR repo web.
