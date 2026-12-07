import 'package:material_ui/material_ui.dart';
import 'package:wiji_mobile/core/api/api_client.dart';
import 'package:wiji_mobile/core/utils/tanggal.dart';
import 'package:wiji_mobile/features/hasil/services/hasil_service.dart';
import 'package:wiji_mobile/features/hasil/models/detail_hasil.dart';
import 'package:wiji_mobile/core/theme/wiji_colors.dart';
import 'package:wiji_mobile/core/widgets/bar_atas.dart';
import 'package:wiji_mobile/core/widgets/judul_halaman.dart';

class FormHasilMandiriScreen extends StatefulWidget {
  const FormHasilMandiriScreen({
    super.key,
    required this.service,
    this.detailAwal,
    this.pesananId,
    this.namaLahanTugas,
  });

  final DetailHasil? detailAwal;
  final int? pesananId;
  final String? namaLahanTugas;

  final HasilService service;

  @override
  State<FormHasilMandiriScreen> createState() => _FormHasilMandiriScreenState();
}

class _FormHasilMandiriScreenState extends State<FormHasilMandiriScreen> {
  final _form = GlobalKey<FormState>();
  final _data = <String, String>{};
  static const _teksturBaku = ['Pasir', 'Lempung', 'Liat', 'Debu'];
  String? _pilihanTekstur;
  String _teksturLain = '';
  late Future<Map<String, String>> _lahan;
  DateTime _tanggal = DateUtils.dateOnly(DateTime.now());
  bool _menyimpan = false;
  String? _error;

  @override
  void initState() {
    super.initState();

    final detail = widget.detailAwal;
    if (widget.pesananId != null) {
      _lahan = Future.value(const <String, String>{});
    } else if (detail == null) {
      _lahan = widget.service.pilihanLahan();
    } else {
      final hasil = detail.hasil;
      _lahan = Future.value({hasil.lahanId: hasil.namaLahanTampilan});
    }

    if (detail == null) return;
    final hasil = detail.hasil;

    _tanggal = hasil.tanggalPemeriksaan;

    final tekstur = detail.tekstur.trim();
    if (tekstur.isNotEmpty) {
      if (_teksturBaku.contains(tekstur)) {
        _pilihanTekstur = tekstur;
      } else {
        _pilihanTekstur = 'Lainnya';
        _teksturLain = tekstur;
      }
    }
    _data.addAll({
      'sumber': hasil.sumber,
      'ph': hasil.ph?.toString() ?? '',
      'kelembapan': detail.kelembapan?.toString() ?? '',
      'bahan_organik': detail.bahanOrganik?.toString() ?? '',
      'tekstur': detail.tekstur,
      'catatan': detail.catatan,
    });
  }

  Future<void> _pilihTanggal() async {
    final tanggal = await showDatePicker(
      context: context,
      initialDate: _tanggal,
      firstDate: DateTime(1900),
      lastDate: DateUtils.dateOnly(DateTime.now()),
    );
    if (!mounted || tanggal == null) return;
    setState(() => _tanggal = tanggal);
  }

  Future<void> _simpan() async {
    if (_menyimpan || !_form.currentState!.validate()) return;
    _form.currentState!.save();
    FocusScope.of(context).unfocus();

    setState(() {
      _menyimpan = true;
      _error = null;
    });

    try {
      final data = {
        ..._data,
        'tekstur': _pilihanTekstur == 'Lainnya'
            ? _teksturLain.trim()
            : (_pilihanTekstur ?? ''),
        'tanggal_pemeriksaan': tanggalApi(_tanggal),
      };
      final detail = widget.detailAwal;
      final pesananId = widget.pesananId;
      final int id;
      if (pesananId != null) {
        id = await widget.service.simpanDrafPetugas(pesananId, data);
      } else if (detail == null) {
        id = await widget.service.tambahMandiri(data);
      } else {
        id = await widget.service.ubahMandiri(detail.hasil.id, data);
      }

      if (mounted) Navigator.of(context).pop(id);
    } on ApiException catch (error) {
      if (!mounted) return;
      setState(() {
        _error = error.message;
        _menyimpan = false;
      });
    }
  }

  Widget _berlabel(String label, Widget isian) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        Text(label, style: const TextStyle(fontWeight: FontWeight.w700)),
        const SizedBox(height: 6),
        isian,
      ],
    );
  }

  Widget _kolom(
    String field,
    String label, {
    bool wajib = false,
    bool angka = false,
    int baris = 1,
  }) {
    return _berlabel(
      label,
      TextFormField(
        initialValue: _data[field],
        enabled: !_menyimpan,
        decoration: InputDecoration(hintText: label, semanticCounterText: ''),
        keyboardType: angka
            ? const TextInputType.numberWithOptions(decimal: true)
            : TextInputType.text,
        maxLines: baris,
        validator: (input) {
          if (wajib && (input ?? '').trim().isEmpty) {
            return 'Isi nama laboratorium atau sumber hasil.';
          }
          return null;
        },
        onSaved: (input) {
          final nilai = (input ?? '').trim();
          _data[field] = angka ? nilai.replaceAll(',', '.') : nilai;
        },
      ),
    );
  }

  Widget _sepasang(Widget kiri, Widget kanan) {
    return LayoutBuilder(
      builder: (context, constraints) {
        final satuKolom =
            constraints.maxWidth < 300 ||
            MediaQuery.textScalerOf(context).scale(14) > 19;

        if (satuKolom) {
          return Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [kiri, const SizedBox(height: 14), kanan],
          );
        }

        return Row(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Expanded(child: kiri),
            const SizedBox(width: 12),
            Expanded(child: kanan),
          ],
        );
      },
    );
  }

  Widget _isianTekstur() {
    return _berlabel(
      'Tekstur',
      Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Wrap(
            spacing: 8,
            runSpacing: 6,
            children: [
              for (final opsi in [..._teksturBaku, 'Lainnya'])
                ChoiceChip(
                  label: Text(opsi),
                  selected: _pilihanTekstur == opsi,
                  selectedColor: WijiColors.forest,
                  backgroundColor: WijiColors.white,
                  showCheckmark: false,
                  shape: const StadiumBorder(),
                  labelStyle: TextStyle(
                    color: _pilihanTekstur == opsi
                        ? WijiColors.white
                        : WijiColors.ink,
                  ),
                  onSelected: _menyimpan
                      ? null
                      : (dipilih) => setState(() {
                          _pilihanTekstur = dipilih ? opsi : null;
                        }),
                ),
            ],
          ),
          if (_pilihanTekstur == 'Lainnya') ...[
            const SizedBox(height: 8),
            TextFormField(
              initialValue: _teksturLain,
              enabled: !_menyimpan,
              decoration: const InputDecoration(labelText: 'Tekstur lainnya'),
              onChanged: (nilai) => _teksturLain = nilai,
            ),
          ],
        ],
      ),
    );
  }

  Widget _isiForm(Map<String, String> pilihan, {required bool petugas}) {
    final edit = widget.detailAwal != null;
    final teksSimpan = petugas ? 'Simpan draf' : 'Simpan hasil';

    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        Expanded(
          child: SingleChildScrollView(
            padding: const EdgeInsets.only(bottom: 16),
            child: Form(
              key: _form,
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: [
                  JudulHalaman(
                    judul: petugas
                        ? 'Data dasar'
                        : (edit ? 'Ubah hasil' : 'Hasil dari'),
                    aksen: petugas ? null : (edit ? 'mandiri.' : 'lab lain.'),
                  ),
                  Padding(
                    padding: const EdgeInsets.fromLTRB(24, 20, 24, 0),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.stretch,
                      children: [
                        if (petugas)
                          Text(widget.namaLahanTugas ?? 'Lahan tugas')
                        else ...[
                          _berlabel(
                            'Lahan *',
                            DropdownButtonFormField<String>(
                              initialValue: widget.detailAwal?.hasil.lahanId,
                              isExpanded: true,
                              hint: const Text('Pilih lahan'),
                              items: [
                                for (final lahan in pilihan.entries)
                                  DropdownMenuItem(
                                    value: lahan.key,
                                    child: Text(
                                      lahan.value,
                                      overflow: TextOverflow.ellipsis,
                                    ),
                                  ),
                              ],
                              onChanged: _menyimpan || edit ? null : (_) {},
                              validator: (id) => id == null
                                  ? 'Pilih lahan terlebih dahulu.'
                                  : null,
                              onSaved: (id) {
                                if (!edit && id != null) _data['lahan'] = id;
                              },
                            ),
                          ),
                          const SizedBox(height: 14),
                          _kolom('sumber', 'Nama lab / sumber *', wajib: true),
                        ],
                        const SizedBox(height: 14),
                        _sepasang(
                          _berlabel(
                            'Tanggal periksa',
                            OutlinedButton(
                              onPressed: _menyimpan ? null : _pilihTanggal,
                              child: Text(
                                '${tanggalBulan(_tanggal)} ${_tanggal.year}',
                              ),
                            ),
                          ),
                          _kolom('ph', 'pH', angka: true),
                        ),
                        const SizedBox(height: 14),
                        _sepasang(
                          _kolom('kelembapan', 'Kelembapan (%)', angka: true),
                          _kolom(
                            'bahan_organik',
                            'Bahan organik (%)',
                            angka: true,
                          ),
                        ),
                        const SizedBox(height: 14),
                        _isianTekstur(),
                        const SizedBox(height: 14),
                        _kolom('catatan', 'Catatan', baris: 3),
                        if (!petugas && !edit) ...[
                          const SizedBox(height: 14),
                          Container(
                            padding: const EdgeInsets.all(14),
                            decoration: BoxDecoration(
                              color: WijiColors.paperDeep,
                              borderRadius: BorderRadius.circular(16),
                            ),
                            child: const Text(
                              'Unsur hara dan kontaminan bisa ditambah setelah hasil disimpan.',
                            ),
                          ),
                        ],
                      ],
                    ),
                  ),
                ],
              ),
            ),
          ),
        ),
        Padding(
          padding: const EdgeInsets.fromLTRB(24, 8, 24, 16),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              if (_error != null) ...[
                Text(
                  _error!,
                  style: TextStyle(color: Theme.of(context).colorScheme.error),
                ),
                const SizedBox(height: 8),
              ],
              FilledButton.icon(
                onPressed: _menyimpan ? null : _simpan,
                icon: const Icon(Icons.chevron_right),
                label: Text(_menyimpan ? 'Menyimpan…' : teksSimpan),
              ),
            ],
          ),
        ),
      ],
    );
  }

  @override
  Widget build(BuildContext context) {
    final petugas = widget.pesananId != null;
    return PopScope(
      canPop: !_menyimpan,
      child: Scaffold(
        body: SafeArea(
          child: Center(
            child: ConstrainedBox(
              constraints: const BoxConstraints(maxWidth: 600),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: [
                  BarAtas(label: petugas ? 'Hasil petugas' : 'Hasil mandiri'),
                  Expanded(
                    child: FutureBuilder<Map<String, String>>(
                      future: _lahan,
                      builder: (context, snapshot) {
                        if (snapshot.connectionState != ConnectionState.done) {
                          return const Center(
                            child: CircularProgressIndicator(),
                          );
                        }
                        if (snapshot.hasError) {
                          final error = snapshot.error;
                          return Center(
                            child: Padding(
                              padding: const EdgeInsets.all(24),
                              child: Column(
                                mainAxisSize: MainAxisSize.min,
                                children: [
                                  Text(
                                    error is ApiException
                                        ? error.message
                                        : 'Pilihan lahan gagal dimuat.',
                                    textAlign: TextAlign.center,
                                  ),
                                  TextButton(
                                    onPressed: () => setState(() {
                                      _lahan = widget.service.pilihanLahan();
                                    }),
                                    child: const Text('Coba lagi'),
                                  ),
                                ],
                              ),
                            ),
                          );
                        }

                        final pilihan = snapshot.data!;
                        if (!petugas && pilihan.isEmpty) {
                          return const Center(
                            child: Padding(
                              padding: EdgeInsets.all(24),
                              child: Text(
                                'Belum ada lahan aktif. Tambahkan lahan di web Wiji terlebih dahulu.',
                                textAlign: TextAlign.center,
                              ),
                            ),
                          );
                        }

                        return _isiForm(pilihan, petugas: petugas);
                      },
                    ),
                  ),
                ],
              ),
            ),
          ),
        ),
      ),
    );
  }
}
