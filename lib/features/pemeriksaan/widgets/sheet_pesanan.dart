import 'package:material_ui/material_ui.dart';
import 'package:wiji_mobile/core/api/api_client.dart';
import 'package:wiji_mobile/core/theme/wiji_colors.dart';
import 'package:wiji_mobile/core/theme/wiji_theme.dart';
import 'package:wiji_mobile/features/pemeriksaan/models/pesanan.dart';
import 'package:wiji_mobile/features/pemeriksaan/services/pesanan_service.dart';
import 'package:wiji_mobile/features/pemeriksaan/widgets/isian_jadwal.dart';

// Aksi yang ngubah pesanan dibuka di bottom sheet, kayak di desain. Sheet-nya
// sendiri yang manggil API, terus nutup sambil bawa pesanan versi terbaru.
// Kalau pemilik nutup tanpa ngirim, hasilnya null.

Future<Pesanan?> bukaSheetBatal(
  BuildContext context, {
  required Pesanan pesanan,
  required PesananService service,
}) => _buka(context, _SheetBatal(pesanan: pesanan, service: service));

/// Sheet pilih tanggal dan sesi baru. [ulang] true buat minta jadwal ulang
/// (alasan wajib), false buat ubah usulan selama pesanan masih Diajukan.
Future<Pesanan?> bukaSheetJadwal(
  BuildContext context, {
  required Pesanan pesanan,
  required PesananService service,
  required bool ulang,
}) => _buka(
  context,
  _SheetJadwal(pesanan: pesanan, service: service, ulang: ulang),
);

Future<Pesanan?> _buka(BuildContext context, Widget isi) {
  return showModalBottomSheet<Pesanan>(
    context: context,
    isScrollControlled: true,
    useSafeArea: true,
    showDragHandle: true,
    backgroundColor: WijiColors.paper,
    builder: (context) => Padding(
      // Biar isian nggak ketutup keyboard.
      padding: EdgeInsets.only(bottom: MediaQuery.viewInsetsOf(context).bottom),
      child: SingleChildScrollView(
        padding: const EdgeInsets.fromLTRB(
          WijiSpacing.lg,
          0,
          WijiSpacing.lg,
          WijiSpacing.lg,
        ),
        child: isi,
      ),
    ),
  );
}

class _SheetBatal extends StatefulWidget {
  const _SheetBatal({required this.pesanan, required this.service});

  final Pesanan pesanan;
  final PesananService service;

  @override
  State<_SheetBatal> createState() => _SheetBatalState();
}

class _SheetBatalState extends State<_SheetBatal> {
  final _form = GlobalKey<FormState>();
  final _alasan = TextEditingController();
  bool _mengirim = false;
  String? _error;

  @override
  void dispose() {
    _alasan.dispose();
    super.dispose();
  }

  Future<void> _kirim() async {
    if (!_form.currentState!.validate()) return;
    setState(() {
      _mengirim = true;
      _error = null;
    });
    try {
      final hasil = await widget.service.batalkan(
        widget.pesanan.id,
        alasan: _alasan.text.trim(),
      );
      if (mounted) Navigator.of(context).pop(hasil);
    } on ApiException catch (e) {
      if (!mounted) return;
      setState(() {
        _mengirim = false;
        _error = e.pesanField('alasan') ?? e.message;
      });
    }
  }

  @override
  Widget build(BuildContext context) {
    return Form(
      key: _form,
      child: Column(
        mainAxisSize: MainAxisSize.min,
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Semantics(
            header: true,
            child: Text(
              'Batalkan pesanan ${widget.pesanan.kode}?',
              style: WijiFont.display(24, tinggi: 1.15),
            ),
          ),
          const SizedBox(height: WijiSpacing.sm),
          const Text(
            'Pesanan tetap kesimpen sebagai riwayat dan nggak bisa dibuka lagi.',
            style: TextStyle(
              color: WijiColors.inkSoft,
              fontSize: 14,
              height: 1.5,
            ),
          ),
          const SizedBox(height: 18),
          const JudulIsian('Alasan'),
          const SizedBox(height: WijiSpacing.sm),
          TextFormField(
            controller: _alasan,
            enabled: !_mengirim,
            maxLines: 2,
            textCapitalization: TextCapitalization.sentences,
            decoration: const InputDecoration(hintText: 'Kenapa dibatalin?'),
            validator: (v) => (v == null || v.trim().isEmpty)
                ? 'Alasan pembatalan wajib diisi.'
                : null,
          ),
          if (_error != null) _PesanError(_error!),
          const SizedBox(height: 20),
          FilledButton(
            onPressed: _mengirim ? null : _kirim,
            style: FilledButton.styleFrom(
              backgroundColor: WijiColors.brick,
              minimumSize: const Size.fromHeight(54),
            ),
            child: _mengirim ? const _Muter() : const Text('Batalkan pesanan'),
          ),
          const SizedBox(height: 6),
          TextButton(
            onPressed: _mengirim ? null : () => Navigator.of(context).pop(),
            style: TextButton.styleFrom(
              foregroundColor: WijiColors.ink,
              minimumSize: const Size.fromHeight(46),
              textStyle: const TextStyle(fontWeight: FontWeight.w700),
            ),
            child: const Text('Nggak jadi'),
          ),
        ],
      ),
    );
  }
}

class _SheetJadwal extends StatefulWidget {
  const _SheetJadwal({
    required this.pesanan,
    required this.service,
    required this.ulang,
  });

  final Pesanan pesanan;
  final PesananService service;
  final bool ulang;

  @override
  State<_SheetJadwal> createState() => _SheetJadwalState();
}

class _SheetJadwalState extends State<_SheetJadwal> {
  final _form = GlobalKey<FormState>();
  late final TextEditingController _teks;
  DateTime? _tanggal;
  late String _sesi;
  bool _mengirim = false;
  String? _error;

  @override
  void initState() {
    super.initState();
    final p = widget.pesanan;
    _sesi = widget.ulang ? p.sesi : p.sesiUsulan;
    // Ubah usulan mulai dari isian lama. Jadwal ulang harus milih tanggal baru.
    _teks = TextEditingController(text: widget.ulang ? '' : p.catatan);
    if (!widget.ulang && p.tanggalUsulan.isAfter(DateTime.now())) {
      _tanggal = p.tanggalUsulan;
    }
  }

  @override
  void dispose() {
    _teks.dispose();
    super.dispose();
  }

  Future<void> _kirim() async {
    final tanggal = _tanggal;
    final formAman = _form.currentState!.validate();
    if (tanggal == null) {
      setState(() => _error = 'Pilih tanggal dulu.');
      return;
    }
    if (!formAman) return;
    setState(() {
      _mengirim = true;
      _error = null;
    });
    try {
      final p = widget.pesanan;
      final hasil = widget.ulang
          ? await widget.service.jadwalUlang(
              p.id,
              tanggal: tanggal,
              sesi: _sesi,
              alasan: _teks.text.trim(),
            )
          : await widget.service.ubahUsulan(
              p.id,
              tanggal: tanggal,
              sesi: _sesi,
              catatan: _teks.text.trim(),
            );
      if (mounted) Navigator.of(context).pop(hasil);
    } on ApiException catch (e) {
      if (!mounted) return;
      setState(() {
        _mengirim = false;
        _error = e.message;
      });
    }
  }

  @override
  Widget build(BuildContext context) {
    final ulang = widget.ulang;
    return Form(
      key: _form,
      child: Column(
        mainAxisSize: MainAxisSize.min,
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Semantics(
            header: true,
            child: Text(
              ulang ? 'Pilih tanggal baru' : 'Ubah usulan jadwal',
              style: WijiFont.display(24, tinggi: 1.15),
            ),
          ),
          if (ulang) ...[
            const SizedBox(height: WijiSpacing.sm),
            const Text(
              'Admin bakal ngejadwalin ulang dan nugasin petugas lagi.',
              style: TextStyle(
                color: WijiColors.inkSoft,
                fontSize: 14,
                height: 1.5,
              ),
            ),
          ],
          const SizedBox(height: WijiSpacing.md),
          PilihTanggal(
            terpilih: _tanggal,
            onPilih: (t) => setState(() {
              _tanggal = t;
              _error = null;
            }),
          ),
          const SizedBox(height: 18),
          PilihSesi(terpilih: _sesi, onPilih: (s) => setState(() => _sesi = s)),
          const SizedBox(height: WijiSpacing.md),
          JudulIsian(ulang ? 'Alasan' : 'Catatan buat petugas (boleh kosong)'),
          const SizedBox(height: WijiSpacing.sm),
          TextFormField(
            controller: _teks,
            enabled: !_mengirim,
            maxLines: 2,
            textCapitalization: TextCapitalization.sentences,
            decoration: InputDecoration(
              hintText: ulang
                  ? 'Kenapa ganti jadwal?'
                  : 'Misalnya patokan lokasi atau tempat parkir',
            ),
            validator: (v) => ulang && (v == null || v.trim().isEmpty)
                ? 'Alasan jadwal ulang wajib diisi.'
                : null,
          ),
          if (_error != null) _PesanError(_error!),
          const SizedBox(height: 20),
          FilledButton(
            onPressed: _mengirim ? null : _kirim,
            style: FilledButton.styleFrom(
              minimumSize: const Size.fromHeight(54),
            ),
            child: _mengirim
                ? const _Muter()
                : Text(ulang ? 'Kirim permintaan' : 'Simpan perubahan'),
          ),
        ],
      ),
    );
  }
}

class _PesanError extends StatelessWidget {
  const _PesanError(this.pesan);

  final String pesan;

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.only(top: 12),
      child: Semantics(
        liveRegion: true,
        child: Text(
          pesan,
          style: const TextStyle(color: WijiColors.brick, fontSize: 13.5),
        ),
      ),
    );
  }
}

class _Muter extends StatelessWidget {
  const _Muter();

  @override
  Widget build(BuildContext context) {
    return const SizedBox.square(
      dimension: 22,
      child: CircularProgressIndicator(
        strokeWidth: 2.5,
        color: WijiColors.white,
        semanticsLabel: 'Lagi ngirim',
      ),
    );
  }
}
