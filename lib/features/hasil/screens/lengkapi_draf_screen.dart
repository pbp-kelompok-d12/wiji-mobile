import 'package:material_ui/material_ui.dart';
import 'package:wiji_mobile/core/api/api_client.dart';
import 'package:wiji_mobile/core/widgets/state_views.dart';
import 'package:wiji_mobile/features/hasil/models/detail_hasil.dart';
import 'package:wiji_mobile/features/hasil/screens/form_hasil_mandiri_screen.dart';
import 'package:wiji_mobile/features/hasil/screens/kelola_kontaminan_screen.dart';
import 'package:wiji_mobile/features/hasil/screens/kelola_unsur_hara_screen.dart';
import 'package:wiji_mobile/features/hasil/services/hasil_service.dart';
import 'package:wiji_mobile/features/hasil/widgets/ringkasan_hasil.dart';
import 'package:wiji_mobile/core/theme/wiji_colors.dart';
import 'package:wiji_mobile/core/theme/wiji_theme.dart';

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
    await Navigator.of(context)
        .push<Object?>(MaterialPageRoute<Object?>(builder: (_) => halaman));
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
            final dataDasarLengkap =
                hasil.ph != null &&
                detail.kelembapan != null &&
                detail.bahanOrganik != null &&
                detail.tekstur.trim().isNotEmpty;

            return Align(
              alignment: Alignment.topCenter,
              child: ConstrainedBox(
                constraints: const BoxConstraints(maxWidth: 600),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.stretch,
                  children: [
                    Expanded(
                      child: ListView(
                        padding: const EdgeInsets.all(20),
                        children: [
                          Text(
                            hasil.statusHasilLabel,
                            style: const TextStyle(color: WijiColors.inkSoft),
                          ),
                          const SizedBox(height: 6),
                          Text(
                            hasil.namaLahanTampilan,
                            style: WijiFont.display(30, tinggi: 1.1),
                          ),
                          const SizedBox(height: 20),
                          if (detail.bolehKelolaDraf) ...[
                            Card(
                              clipBehavior: Clip.antiAlias,
                              child: Column(
                                children: [
                                  ListTile(
                                    leading: Icon(
                                      dataDasarLengkap
                                          ? Icons.check_circle_outline
                                          : Icons.edit_outlined,
                                    ),
                                    title: const Text('Data dasar'),
                                    subtitle: const Text(
                                      'pH, kelembapan, tekstur, bahan organik',
                                    ),
                                    trailing: const Icon(Icons.chevron_right),
                                    onTap: bisaKelola && pesananId != null
                                        ? () => _buka(
                                            FormHasilMandiriScreen(
                                              service: widget.service,
                                              detailAwal: detail,
                                              pesananId: pesananId,
                                              namaLahanTugas:
                                                  hasil.namaLahanTampilan,
                                            ),
                                          )
                                        : null,
                                  ),
                                  const Divider(height: 1),
                                  ListTile(
                                    leading: const Icon(Icons.science_outlined),
                                    title: const Text('Unsur hara'),
                                    subtitle: Text(
                                      '${detail.unsurHara.length} pengukuran',
                                    ),
                                    trailing: const Icon(Icons.chevron_right),
                                    onTap: bisaKelola
                                        ? () => _buka(
                                            KelolaUnsurHaraScreen(
                                              detail: detail,
                                              service: widget.service,
                                            ),
                                          )
                                        : null,
                                  ),
                                  const Divider(height: 1),
                                  ListTile(
                                    leading: const Icon(
                                      Icons.warning_amber_outlined,
                                    ),
                                    title: const Text('Kontaminan'),
                                    subtitle: Text(
                                      '${detail.kontaminan.length} temuan',
                                    ),
                                    trailing: const Icon(Icons.chevron_right),
                                    onTap: bisaKelola
                                        ? () => _buka(
                                            KelolaKontaminanScreen(
                                              detail: detail,
                                              service: widget.service,
                                              bolehKelola: true,
                                            ),
                                          )
                                        : null,
                                  ),
                                ],
                              ),
                            ),
                            const SizedBox(height: 12),
                            Container(
                              padding: const EdgeInsets.all(14),
                              decoration: BoxDecoration(
                                color: WijiColors.paperDeep,
                                borderRadius: BorderRadius.circular(16),
                              ),
                              child: const Text(
                                'Dokumen laboratorium diunggah lewat web. '
                                'Setelah hasil final, pesanan jadi Selesai.',
                              ),
                            ),
                          ] else ...[
                            RingkasanHasil(detail: detail),
                            const SizedBox(height: 12),
                            OutlinedButton(
                              onPressed: () => _buka(
                                KelolaKontaminanScreen(
                                  detail: detail,
                                  service: widget.service,
                                  bolehKelola: false,
                                ),
                              ),
                              child: Text(
                                'Lihat kontaminan (${detail.kontaminan.length})',
                              ),
                            ),
                          ],
                          if (_pesanFinalisasi != null) ...[
                            const SizedBox(height: 12),
                            Text(
                              _pesanFinalisasi!,
                              style: TextStyle(
                                color: Theme.of(context).colorScheme.error,
                              ),
                            ),
                          ],
                        ],
                      ),
                    ),
                    if (detail.bolehKelolaDraf)
                      SafeArea(
                        top: false,
                        minimum: const EdgeInsets.fromLTRB(20, 8, 20, 16),
                        child: FilledButton(
                          style: FilledButton.styleFrom(
                            backgroundColor: WijiColors.moss,
                            minimumSize: const Size.fromHeight(52),
                          ),
                          onPressed: bisaKelola ? _finalisasi : null,
                          child: Text(
                            _memfinalkan ? 'Memfinalkan…' : 'Finalin hasil',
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
    );
  }
}
