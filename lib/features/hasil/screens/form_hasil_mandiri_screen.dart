import 'package:material_ui/material_ui.dart';
import 'package:wiji_mobile/core/api/api_client.dart';
import 'package:wiji_mobile/core/utils/tanggal.dart';
import 'package:wiji_mobile/features/hasil/services/hasil_service.dart';
import 'package:wiji_mobile/features/hasil/models/detail_hasil.dart';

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

    setState(() {
      _menyimpan = true;
      _error = null;
    });

    try {
      final data = {
        ..._data,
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

  Widget _kolom(
    String field,
    String label, {
    bool wajib = false,
    bool angka = false,
    int baris = 1,
  }) {
    return Padding(
      padding: const EdgeInsets.only(bottom: 12),
      child: TextFormField(
        initialValue: _data[field],
        enabled: !_menyimpan,
        decoration: InputDecoration(labelText: label),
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

  @override
  Widget build(BuildContext context) {
    final petugas = widget.pesananId != null;
    final judul = petugas
        ? 'Isi hasil pemeriksaan'
        : widget.detailAwal == null
        ? 'Tambah hasil mandiri'
        : 'Ubah hasil mandiri';
    return PopScope(
      canPop: !_menyimpan,
      child: Scaffold(
        appBar: AppBar(title: Text(judul)),
        ),
        body: FutureBuilder<Map<String, String>>(
          future: _lahan,
          builder: (context, snapshot) {
            if (snapshot.connectionState != ConnectionState.done) {
              return const Center(child: CircularProgressIndicator());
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

            return Align(
              alignment: Alignment.topCenter,
              child: ConstrainedBox(
                constraints: const BoxConstraints(maxWidth: 600),
                child: Form(
                  key: _form,
                  child: ListView(
                    padding: const EdgeInsets.all(20),
                    children: [
                      if (petugas) ...[
                        Text(widget.namaLahanTugas ?? 'Lahan tugas'),
                        const SizedBox(height: 16),
                      ] else ...[
                        DropdownButtonFormField<String>(
                          initialValue: widget.detailAwal?.hasil.lahanId,
                          isExpanded: true,
                          decoration: const InputDecoration(labelText: 'Lahan *'),
                          items: [
                            for (final lahan in pilihan.entries)
                              DropdownMenuItem(
                                value: lahan.key,
                                child: Text(lahan.value),
                              ),
                          ],
                          onChanged: _menyimpan || widget.detailAwal != null
                              ? null
                              : (_) {},
                          validator: (id) =>
                              id == null ? 'Pilih lahan terlebih dahulu.' : null,
                          onSaved: (id) {
                            if (widget.detailAwal == null && id != null) {
                              _data['lahan'] = id;
                            }
                          },
                        ),
                        const SizedBox(height: 16),
                        _kolom(
                          'sumber',
                          'Nama laboratorium / sumber *',
                          wajib: true,
                        ),
                      ],
                      OutlinedButton.icon(
                        onPressed: _menyimpan ? null : _pilihTanggal,
                        icon: const Icon(Icons.calendar_today_outlined),
                        label: Text(
                          'Tanggal periksa · ${tanggalPanjang(_tanggal)}',
                        ),
                      ),
                      const SizedBox(height: 12),
                      _kolom('ph', 'pH', angka: true),
                      _kolom('kelembapan', 'Kelembapan (%)', angka: true),
                      _kolom('bahan_organik', 'Bahan organik (%)', angka: true),
                      _kolom('tekstur', 'Tekstur'),
                      _kolom('catatan', 'Catatan', baris: 3),
                      if (_error != null)
                        Padding(
                          padding: const EdgeInsets.only(bottom: 12),
                          child: Text(
                            _error!,
                            style: TextStyle(
                              color: Theme.of(context).colorScheme.error,
                            ),
                          ),
                        ),
                      FilledButton(
                        onPressed: _menyimpan ? null : _simpan,
                        child: Text(
                          _menyimpan
                              ? 'Menyimpan…'
                              : (petugas ? 'Simpan draf' : 'Simpan hasil'),
                        ),
                      ),
                    ],
                  ),
                ),
              ),
            );
          },
        ),
      ),
    );
  }
}
