# Pengungkapan Penggunaan AI — Modul C

**Nama:** Nadya Sekar Kayrana  
**NPM:** 2506607133  
**Proyek:** Wiji Mobile — Kelompok D12, PBP-D  
**Modul:** Hasil Pemeriksaan Tanah  
**Alat AI:** ChatGPT (OpenAI)

## Cara Penggunaan

Saya menggunakan ChatGPT melalui percakapan untuk memahami alur data antara Flutter dan Django, menyusun sebagian kode dan pengujian, serta menelusuri error saat integrasi. Saya memberikan konteks dari file proyek agar saran kode mengikuti struktur dan komponen yang sudah digunakan kelompok.

Sebagian kode yang diterapkan berasal dari saran AI. Saya menyalin dan menyesuaikan kode tersebut secara manual di VS Code, mencoba fitur melalui browser, serta menjalankan perintah Git untuk commit dan push sendiri. ChatGPT juga membantu menyusun pesan commit, deskripsi pull request, dan dokumen pengungkapan ini.

## Dipakai untuk Apa

- Membagi pengerjaan fitur menjadi beberapa langkah, mulai dari membuat API Django, menyambungkannya ke Flutter, hingga mencoba alurnya.
- Memahami pesan error dan menentukan bagian kode yang perlu diperiksa ketika API atau tampilan belum bekerja sesuai harapan.

## Bagian yang Mendapat Bantuan AI

- **Backend Django REST Framework:** menyusun serializer, view, URL, dan pengujian untuk daftar dan detail hasil, pilihan lahan aktif, tambah, ubah, dan hapus hasil mandiri, serta pengelolaan unsur hara dan temuan kontaminan.
- **Alur petugas:** menyiapkan fitur untuk membaca, menyimpan, dan melanjutkan draf dari tugas yang sedang Diproses. Finalisasi memakai fungsi yang sudah digunakan web untuk memeriksa kelengkapan hasil, mengubah status pesanan menjadi Selesai, dan membuka akses hasil final bagi pemilik lahan.
- **Flutter:** menyusun model Dart untuk membaca JSON, service yang memakai `ApiClient` bersama, serta layar riwayat hasil, form hasil mandiri, pengelolaan unsur hara dan kontaminan, dan tab Draf dan Final untuk petugas.
- **Tampilan:** menyesuaikan kartu pH, form hasil mandiri, serta layar draf dan daftar hasil petugas berdasarkan acuan desain kelompok pada tab **UI Mobile** di Figma.

## Contoh Prompt

Contoh berikut diringkas dari percakapan selama pengerjaan.

- “Gimana cara bikin API tambah hasil mandiri yang pakai validasi yang sama dengan web?”
- “Gimana cara menyambungkan tombol Isi hasil di detail tugas ke form draf petugas?”
- “Kenapa pH 6 tertulis asam, tapi titiknya ada di bagian hijau?”

## Peninjauan dan Perbaikan

Saya mencoba alur Modul C di Chrome dan menggunakan hasil percobaan serta pesan dari Flutter Analyzer untuk memperbaiki implementasi. Saat form tambah hasil mendapat HTTP 404, saya mengarahkan Flutter ke Django lokal karena endpoint baru tersedia di sana. Saya kemudian memakai akun dan data lahan dari server lokal tersebut untuk melanjutkan pengujian.

Saya juga meninjau tampilan kartu pH. Pada versi awal, titik pH 6 berada di bagian hijau meskipun labelnya “asam”. Penanda hijau kemudian dipersempit dan ditempatkan tepat di pH 7 agar skala konsisten dengan label.

Sebelum pull request, **101 pengujian `soil_results` lulus**. Pengujian mencakup pembatasan akses, validasi input, dan finalisasi hasil petugas.

## Tanggung Jawab

Saya bertanggung jawab atas perubahan yang saya ajukan, memahami dan menjelaskan cara kerjanya, serta meninjau kesesuaiannya dengan kebutuhan proyek dan ketentuan penggunaan AI pada mata kuliah.