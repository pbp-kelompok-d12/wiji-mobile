# Pengungkapan Penggunaan AI — Modul D

**Nama:** Yosua Peitho Purba  
**NPM:** 2506657402  
**Proyek:** Wiji Mobile — Kelompok D12, PBP-D  
**Modul:** Katalog Tanaman  
**Alat AI:** Google Antigravity (Gemini)

## Cara Penggunaan

Saya menggunakan Google Antigravity secara langsung di lingkungan kerja untuk membantu merancang, menulis, meninjau, dan menyelaraskan kode Modul D pada aplikasi Flutter (`wiji-mobile`) maupun API Django REST Framework pada repo web (`wiji`). Saya memberikan rincian kebutuhan modul dari `docs/WORK-PLAN.md` serta konteks kode kelompok agar implementasi mengikuti tema, `ApiClient`, sistem autentikasi `Sesi`, dan pola DRF yang sudah digunakan tim.

Selain membantu menyusun kode dan pengujian, AI juga membantu melakukan *cross-check* kelengkapan fitur terhadap branch `main` terbaru, menelusuri penyebab error saat pengujian dan integrasi dengan server PWS, mengatur pemecahan commit per file beserta branching Git, serta menyusun dokumen pengungkapan ini.

## Dipakai untuk Apa

- Memahami cara menjalankan proyek Flutter dan memecah pengerjaan Modul D secara bertahap, mulai dari model data, service API, tampilan katalog/detail/form admin, hingga integrasi dengan sesi login.
- Melakukan *cross-check* antara kode katalog yang sudah dibuat, pembaruan fitur autentikasi dan navigasi bawah di `main`, serta ketersediaan endpoint backend di server PWS.
- Menelusuri penyebab kegagalan widget test dan error `HTTP 404` pada halaman katalog, lalu menyelaraskan kontrak JSON antara Django dan Flutter.

## Bagian yang Mendapat Bantuan AI

- **Flutter (`lib/features/katalog/`):** menyusun model `Tanaman` beserta turunannya (`JenisTanaman`, `TujuanTanaman`, `JenisKontaminan`, `KemampuanKontaminan`, `ReferensiTanaman`), `KatalogService` yang memakai `ApiClient` bersama dan `FavoritTanamanStore`, halaman `KatalogScreen` (pencarian dengan *debounce*, filter tujuan, jenis `umum`/`fitoremediasi`, ketersediaan di Indonesia, favorit, serta filter arsip untuk admin), halaman detail `DetailTanamanScreen(tanamanId: ...)`, dan form kelola admin `FormTanamanScreen`.
- **Integrasi sesi & akses pengunjung:** menyambungkan `KatalogScreen`, `DetailTanamanScreen`, dan `FormTanamanScreen` ke `Sesi` (`Provider`) agar hak akses admin otomatis aktif saat login sebagai staf/admin, serta menambahkan tombol **Lihat katalog tanpa masuk** pada `MasukScreen` agar pengunjung tetap bisa membuka katalog tanpa login.
- **Backend Django REST Framework (`core/` di repo `wiji`):** menyusun `serializers.py`, `api_views.py`, `api_urls.py`, dan `test_api_v1.py` untuk endpoint `GET/POST /api/v1/tanaman/`, `GET/PATCH/DELETE /api/v1/tanaman/<id>/`, `POST /api/v1/tanaman/<id>/arsip/`, `POST /api/v1/tanaman/<id>/pulihkan/`, dan `GET /api/v1/jenis-kontaminan/` dengan memakai ulang logika filter web (`_tanaman_terlihat`, `_saring`, `_ambil_tanaman`) serta izin bersama `API_AUTH`, `IsAdminWiji`, dan `IsAdminWijiOrReadOnly`.
- **Penyelarasan kontrak JSON & pengujian:** menyesuaikan nama field model dan payload form Flutter (`nama_latin`, `kondisi_pertumbuhan`, `kontaminan_ditangani`, `risiko_penggunaan`, `sumber_penelitian`, `tujuan_pengelolaan`, `tingkat_efektivitas`, `catatan_khusus`, `sumber_literatur`, `tautan`) agar cocok dengan serializer Django, serta menambahkan pengujian di `test/features/katalog/katalog_test.dart` dan `test/features/auth/auth_test.dart`.

## Contoh Prompt

Contoh berikut diringkas dari percakapan selama pengerjaan.

- “cara nge run flutter gimana ya”
- “tapi keseluruhan buat yang katalog tanaman udah oke belum. Coba crosscheck”
- “emang begini?” *(saat mencoba katalog di lokal dan muncul tampilan `HTTP 404` karena endpoint DRF Modul D belum tersedia di server PWS)*
- “branching dulu baru di commit lagi abis tiu langsung merge ya”

## Peninjauan dan Perbaikan

Saya mencoba tampilan katalog di lokal dan meninjau hasil analisis statis (`flutter analyze`) serta pengujian otomatis (`flutter test` dan `manage.py test`). Saat dicoba ke server PWS, halaman katalog sempat menampilkan `Gagal ngambil data · Permintaan gagal (HTTP 404)` karena endpoint DRF Modul D belum dideploy di repo web; dari temuan itu, API DRF dibuat di repo `wiji`, lalu field model, tampilan detail, dan payload form di Flutter disesuaikan agar cocok 100% dengan model Django.

Selama peninjauan test, beberapa kendala diperbaiki, antara lain tombol `Simpan Tanaman` pada `ListView` yang berada di luar *viewport* saat pengujian widget, pemanggilan `sesi.pulihkan()` di luar `pumpAndSettle()` yang menahan `FakeAsync`, serta mengembalikan perubahan `pubspec.lock` dan file Android yang tidak terkait agar riwayat commit tetap bersih.

Sebelum digabungkan dan di-push:
- `flutter analyze` selesai dengan **No issues found**.
- Pengujian Flutter pada `katalog_test.dart` lulus (**6/6 test lulus**), serta **45/45 test lulus** saat pengujian integrasi `katalog`, `auth`, `navigation`, `api_client`, dan `widget_test`.
- Pengujian backend Django `manage.py test core.test_api_v1` lulus (**12/12 test OK**), mencakup akses publik, filter pencarian/tujuan/jenis/lokal/arsip, pembatasan peran admin, penolakan hapus tanaman yang sudah dipakai rekomendasi (`409`), serta verifikasi minimal 50 tanaman awal dari migrasi *seed* muncul tanpa login.

## Tanggung Jawab

Saya bertanggung jawab atas perubahan yang saya ajukan, memahami dan menjelaskan cara kerjanya, serta meninjau kesesuaiannya dengan kebutuhan proyek dan ketentuan penggunaan AI pada mata kuliah.
