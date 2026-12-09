import 'package:material_ui/material_ui.dart';
import 'package:wiji_mobile/core/api/api_client.dart';
import 'package:wiji_mobile/core/theme/wiji_colors.dart';
import 'package:wiji_mobile/core/widgets/state_views.dart';
import 'package:wiji_mobile/features/hasil/models/detail_hasil.dart';
import 'package:wiji_mobile/features/hasil/services/hasil_service.dart';
import 'package:wiji_mobile/core/utils/angka.dart';

class LihatHasilPemeriksaanScreen extends StatefulWidget {
  const LihatHasilPemeriksaanScreen({
    super.key,
    required this.hasilId,
    required this.service,
  });

  final int hasilId;
  final HasilService service;

  @override
  State<LihatHasilPemeriksaanScreen> createState() =>
      _LihatHasilPemeriksaanScreenState();
}

class _LihatHasilPemeriksaanScreenState
    extends State<LihatHasilPemeriksaanScreen> {
  late Future<DetailHasil> _detail;

  @override
  void initState() {
    super.initState();
    _detail = widget.service.detail(widget.hasilId);
  }

  void _cobaLagi() => setState(() {
    _detail = widget.service.detail(widget.hasilId);
  });

  @override
  Widget build(BuildContext context) => Scaffold(
    appBar: AppBar(title: const Text('Hasil pemeriksaan')),
    body: FutureBuilder<DetailHasil>(
      future: _detail,
      builder: (context, snapshot) {
        if (snapshot.connectionState != ConnectionState.done) {
          return const LoadingView(message: 'Memuat hasil pemeriksaan…');
        }
        if (snapshot.hasError) {
          final error = snapshot.error;
          return ErrorView(
            message: error is ApiException
                ? error.message
                : 'Hasil pemeriksaan belum bisa dimuat.',
            onRetry: _cobaLagi,
          );
        }
        final detail = snapshot.data;
        if (detail == null) {
          return const EmptyView(
            title: 'Hasil tidak tersedia',
            message: 'Hasil pemeriksaan ini belum bisa ditampilkan.',
          );
        }
        return _isi(detail);
      },
    ),
  );

  Widget _isi(DetailHasil detail) {
    final hasil = detail.hasil;
    return ListView(
      padding: const EdgeInsets.fromLTRB(20, 8, 20, 28),
      children: [
        Text(
          hasil.namaLahanTampilan,
          style: const TextStyle(fontSize: 22, fontWeight: FontWeight.w800),
        ),
        Text(
          '${hasil.asalLabel} · ${hasil.tanggalPemeriksaan.day}/'
          '${hasil.tanggalPemeriksaan.month}/${hasil.tanggalPemeriksaan.year}',
          style: const TextStyle(color: WijiColors.inkSoft),
        ),
        const SizedBox(height: 16),
        _bagian(
          judul: 'Data tanah',
          isi: [
            _baris('pH', hasil.phTampilan),
            _baris('Kelembapan', _angka(detail.kelembapan, '%')),
            _baris('Bahan organik', _angka(detail.bahanOrganik, '%')),
            _baris(
              'Tekstur',
              detail.tekstur.trim().isEmpty ? 'Belum diisi' : detail.tekstur,
            ),
            _baris(
              'Sumber pemeriksaan',
              hasil.sumber.trim().isEmpty ? 'Tidak dicatat' : hasil.sumber,
            ),
          ],
        ),
        const SizedBox(height: 12),
        _bagian(
          judul: 'Unsur hara',
          isi: detail.unsurHara.isEmpty
              ? [const Text('Belum ada pengukuran unsur hara.')]
              : [
                  for (final item in detail.unsurHara)
                    _baris(item.nama, '${angkaRapi(item.nilai)} ${item.satuan}'),
                ],
        ),
        const SizedBox(height: 12),
        _bagian(
          judul: 'Temuan kontaminan',
          isi: detail.kontaminan.isEmpty
              ? [
                  const Text('Belum ada temuan kontaminan terstruktur.'),
                  const SizedBox(height: 6),
                  const Text(
                    'Data yang belum tersedia tidak berarti tanah bebas kontaminan.',
                    style: TextStyle(color: WijiColors.brickDeep),
                  ),
                ]
              : [
                  for (final item in detail.kontaminan) ...[
                    _baris(item.nama, _nilaiKontaminan(item)),
                    if (item.catatan.trim().isNotEmpty)
                      Padding(
                        padding: const EdgeInsets.only(bottom: 8),
                        child: Text(item.catatan),
                      ),
                  ],
                ],
        ),
        if (detail.catatan.trim().isNotEmpty) ...[
          const SizedBox(height: 12),
          _bagian(judul: 'Catatan pemeriksaan', isi: [Text(detail.catatan)]),
        ],
      ],
    );
  }

  Widget _bagian({required String judul, required List<Widget> isi}) => Card(
    child: Padding(
      padding: const EdgeInsets.all(16),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(judul, style: const TextStyle(fontWeight: FontWeight.w800)),
          const SizedBox(height: 10),
          ...isi,
        ],
      ),
    ),
  );

  Widget _baris(String label, String value) => Padding(
    padding: const EdgeInsets.only(bottom: 8),
    child: Row(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Expanded(
          child: Text(label, style: const TextStyle(color: WijiColors.inkSoft)),
        ),
        const SizedBox(width: 12),
        Flexible(
          child: Text(
            value,
            textAlign: TextAlign.end,
            style: const TextStyle(fontWeight: FontWeight.w600),
          ),
        ),
      ],
    ),
  );

  String _angka(double? value, String unit) =>
      value == null ? 'Belum diisi' : '${angkaRapi(value)} $unit';

  String _nilaiKontaminan(TemuanKontaminan item) {
    if (item.status == 'terdeteksi') {
      final nilai = item.nilai;
      return nilai == null
          ? '${item.statusLabel} · Nilai tidak dicatat'
          : '${item.statusLabel} · ${angkaRapi(nilai)} ${item.satuan}';
    }
    final batas = item.batasDeteksi == null
        ? ''
        : ' (batas ${angkaRapi(item.batasDeteksi!)} ${item.satuan})';
    return '${item.statusLabel}$batas';
  }
}
