import 'package:material_ui/material_ui.dart';
import 'package:wiji_mobile/core/api/api_client.dart';
import 'package:wiji_mobile/core/widgets/state_views.dart';
import 'package:wiji_mobile/features/hasil/models/detail_hasil.dart';
import 'package:wiji_mobile/features/hasil/screens/form_hasil_mandiri_screen.dart';
import 'package:wiji_mobile/features/hasil/screens/kelola_kontaminan_screen.dart';
import 'package:wiji_mobile/features/hasil/screens/kelola_unsur_hara_screen.dart';
import 'package:wiji_mobile/features/hasil/services/hasil_service.dart';
import 'package:wiji_mobile/features/hasil/widgets/ringkasan_hasil.dart';

class LengkapiDrafScreen extends StatefulWidget {
  const LengkapiDrafScreen({
    super.key,
    required this.hasilId,
    this.pesananId,
    required this.service,
  });

  final int hasilId;
  final int? pesananId;
  final HasilService service;

  @override
  State<LengkapiDrafScreen> createState() => _LengkapiDrafScreenState();
}

class _LengkapiDrafScreenState extends State<LengkapiDrafScreen> {
  late Future<DetailHasil> _detail;
  bool _memfinalkan = false;
  String? _pesanFinalisasi;

  @override
  void initState() {
    super.initState();
    _detail = widget.service.detail(widget.hasilId);
  }

  void _muatUlang() {
    setState(() {
      _pesanFinalisasi = null;
      _detail = widget.service.detail(widget.hasilId);
    });
  }

  Future<void> _buka(Widget halaman) async {
    await Navigator.of(context).push<Object?>(
      MaterialPageRoute<Object?>(builder: (_) => halaman),
    );
    if (mounted) _muatUlang();
  }

  Future<void> _finalisasi() async {
    if (_memfinalkan) return;

    final setuju = await showDialog<bool>(
      context: context,
      builder: (dialogContext) => AlertDialog(
        title: const Text('Finalin hasil?'),
        content: const Text(
          'Pemilik akan bisa melihat hasil ini dan pesanan akan ditandai '
          'Selesai. Setelah itu petugas tidak bisa mengubah hasilnya.',
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.of(dialogContext).pop(false),
            child: const Text('Batal'),
          ),
          FilledButton(
            onPressed: () => Navigator.of(dialogContext).pop(true),
            child: const Text('Finalin hasil'),
          ),
        ],
      ),
    );

    if (!mounted || setuju != true || _memfinalkan) return;
    setState(() {
      _memfinalkan = true;
      _pesanFinalisasi = null;
    });

    try {
      await widget.service.finalisasiHasil(widget.hasilId);
      if (mounted) Navigator.of(context).pop(true);
    } catch (error) {
      if (!mounted) return;
      setState(() {
        _memfinalkan = false;
        _pesanFinalisasi = error is ApiException
            ? error.message
            : 'Finalisasi belum dapat dipastikan. Muat ulang untuk cek status.';
      });
    }
  }

  @override
  Widget build(BuildContext context) {
    return PopScope(
      canPop: !_memfinalkan,
      child: Scaffold(
        appBar: AppBar(
          title: const Text('Hasil pemeriksaan'),
          actions: [
            IconButton(
              onPressed: _memfinalkan ? null : _muatUlang,
              tooltip: 'Muat ulang hasil',
              icon: const Icon(Icons.refresh),
            ),
          ],
        ),
        body: FutureBuilder<DetailHasil>(
          future: _detail,
          builder: (context, snapshot) {
            if (snapshot.connectionState != ConnectionState.done) {
              return const Center(child: CircularProgressIndicator());
            }

            final detail = snapshot.data;
            if (detail == null) {
              final error = snapshot.error;
              return ErrorView(
                message: error is ApiException
                    ? error.message
                    : 'Data hasil gagal dimuat.',
                onRetry: _muatUlang,
              );
            }

            final hasil = detail.hasil;
            final pesananId = detail.pesananId ?? widget.pesananId;
            final bisaKelola = detail.bolehKelolaDraf && !_memfinalkan;
            return ListView(
              padding: const EdgeInsets.all(20),
              children: [
                Text(
                  hasil.namaLahanTampilan,
                  style: Theme.of(context).textTheme.headlineSmall,
                ),
                const SizedBox(height: 16),
                RingkasanHasil(detail: detail),
                const SizedBox(height: 16),
                if (detail.bolehKelolaDraf) ...[
                  OutlinedButton(
                    onPressed: bisaKelola && pesananId != null
                        ? () => _buka(
                            FormHasilMandiriScreen(
                              service: widget.service,
                              detailAwal: detail,
                              pesananId: pesananId,
                              namaLahanTugas: hasil.namaLahanTampilan,
                            ),
                          )
                        : null,
                    child: const Text('Ubah data dasar'),
                  ),
                  OutlinedButton(
                    onPressed: bisaKelola
                        ? () => _buka(
                            KelolaUnsurHaraScreen(
                              detail: detail,
                              service: widget.service,
                            ),
                          )
                        : null,
                    child: const Text('Kelola unsur hara'),
                  ),
                ],
                OutlinedButton(
                  onPressed: _memfinalkan
                      ? null
                      : () => _buka(
                          KelolaKontaminanScreen(
                            detail: detail,
                            service: widget.service,
                            bolehKelola: detail.bolehKelolaDraf,
                          ),
                        ),
                  child: Text('Kontaminan (${detail.kontaminan.length})'),
                ),
                if (_pesanFinalisasi != null)
                  Padding(
                    padding: const EdgeInsets.symmetric(vertical: 12),
                    child: Text(
                      _pesanFinalisasi!,
                      style: TextStyle(
                        color: Theme.of(context).colorScheme.error,
                      ),
                    ),
                  ),
                if (detail.bolehKelolaDraf)
                  FilledButton(
                    onPressed: bisaKelola ? _finalisasi : null,
                    child: Text(
                      _memfinalkan ? 'Memfinalkan…' : 'Finalin hasil',
                    ),
                  ),
              ],
            );
          },
        ),
      ),
    );
  }
}