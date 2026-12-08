import 'package:flutter/services.dart';
import 'package:material_ui/material_ui.dart';
import 'package:wiji_mobile/core/api/api_client.dart';
import 'package:wiji_mobile/core/theme/wiji_colors.dart';
import 'package:wiji_mobile/core/theme/wiji_theme.dart';
import 'package:wiji_mobile/features/rekomendasi/models/rekomendasi_data.dart';
import 'package:wiji_mobile/features/rekomendasi/services/rekomendasi_service.dart';

String? validasiJumlahBibit(String? value) {
  final jumlah = int.tryParse(value?.trim() ?? '');
  if (jumlah == null || jumlah < 1) return 'Jumlah bibit minimal 1.';
  return null;
}

String? validasiLuasTanam(String? value, {double? maksimum}) {
  final luas = double.tryParse((value ?? '').trim().replaceAll(',', '.'));
  if (luas == null || !luas.isFinite || luas <= 0) {
    return 'Masukkan luas tanam lebih dari 0 m².';
  }
  if (maksimum != null && luas > maksimum) {
    return 'Luas tanam tidak boleh melebihi ${maksimum.toStringAsFixed(2)} m².';
  }
  return null;
}

class SimpanRencanaSheet extends StatefulWidget {
  const SimpanRencanaSheet({
    super.key,
    required this.service,
    required this.rekomendasi,
    required this.kandidat,
    this.maksimumLuasM2,
  });

  final RekomendasiService service;
  final HasilRekomendasi rekomendasi;
  final KandidatRekomendasi kandidat;
  final double? maksimumLuasM2;

  @override
  State<SimpanRencanaSheet> createState() => _SimpanRencanaSheetState();
}

class _SimpanRencanaSheetState extends State<SimpanRencanaSheet> {
  final _formKey = GlobalKey<FormState>();
  final _bibit = TextEditingController(text: '1');
  final _luas = TextEditingController();
  final _catatan = TextEditingController();
  DateTime _tanggal = DateTime.now();
  bool _menyimpan = false;
  String? _error;

  @override
  void dispose() {
    _bibit.dispose();
    _luas.dispose();
    _catatan.dispose();
    super.dispose();
  }

  Future<void> _pilihTanggal() async {
    final tanggal = await showDatePicker(
      context: context,
      initialDate: _tanggal,
      firstDate: DateTime(2000),
      lastDate: DateTime(2100),
      helpText: 'Pilih tanggal tanam',
    );
    if (tanggal != null && mounted) setState(() => _tanggal = tanggal);
  }

  Future<void> _simpan() async {
    if (!_formKey.currentState!.validate() || _menyimpan) return;
    setState(() {
      _menyimpan = true;
      _error = null;
    });
    try {
      final rencana = await widget.service.simpan(
        hasil: widget.rekomendasi,
        kandidat: widget.kandidat,
        luasTanamM2: double.parse(_luas.text.trim().replaceAll(',', '.')),
        jumlahBibit: int.parse(_bibit.text.trim()),
        tanggalTanam: _tanggal,
        catatan: _catatan.text.trim(),
      );
      if (!mounted) return;
      Navigator.of(context).pop(rencana);
    } on ApiException catch (error) {
      if (!mounted) return;
      setState(() {
        _menyimpan = false;
        _error = error.message;
      });
    } catch (_) {
      if (!mounted) return;
      setState(() {
        _menyimpan = false;
        _error = 'Rencana belum tersimpan. Periksa isian lalu coba lagi.';
      });
    }
  }

  @override
  Widget build(BuildContext context) {
    final bottomInset = MediaQuery.viewInsetsOf(context).bottom;
    return Padding(
      padding: EdgeInsets.only(bottom: bottomInset),
      child: SingleChildScrollView(
        child: Padding(
          padding: const EdgeInsets.fromLTRB(20, 12, 20, 24),
          child: Form(
            key: _formKey,
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              mainAxisSize: MainAxisSize.min,
              children: [
                Center(
                  child: Container(
                    width: 42,
                    height: 4,
                    decoration: BoxDecoration(
                      color: WijiColors.stone,
                      borderRadius: BorderRadius.circular(4),
                    ),
                  ),
                ),
                const SizedBox(height: WijiSpacing.md),
                Text('Simpan jadi rencana', style: WijiFont.display(23)),
                const SizedBox(height: WijiSpacing.md),
                _ringkasanTanaman(),
                const SizedBox(height: WijiSpacing.md),
                const Text(
                  'Jumlah bibit',
                  style: TextStyle(fontWeight: FontWeight.w700),
                ),
                const SizedBox(height: WijiSpacing.xs),
                Row(
                  children: [
                    IconButton.filledTonal(
                      tooltip: 'Kurangi bibit',
                      onPressed: _menyimpan ? null : _kurangi,
                      icon: const Icon(Icons.remove),
                    ),
                    Expanded(
                      child: TextFormField(
                        controller: _bibit,
                        textAlign: TextAlign.center,
                        keyboardType: TextInputType.number,
                        inputFormatters: [
                          FilteringTextInputFormatter.digitsOnly,
                        ],
                        decoration: const InputDecoration(suffixText: 'bibit'),
                        validator: validasiJumlahBibit,
                      ),
                    ),
                    IconButton.filledTonal(
                      tooltip: 'Tambah bibit',
                      onPressed: _menyimpan ? null : _tambah,
                      icon: const Icon(Icons.add),
                    ),
                  ],
                ),
                const SizedBox(height: WijiSpacing.md),
                const Text(
                  'Luas tanam',
                  style: TextStyle(fontWeight: FontWeight.w700),
                ),
                const SizedBox(height: WijiSpacing.xs),
                TextFormField(
                  controller: _luas,
                  keyboardType: const TextInputType.numberWithOptions(
                    decimal: true,
                  ),
                  inputFormatters: [
                    FilteringTextInputFormatter.allow(RegExp(r'[0-9.,]')),
                  ],
                  decoration: InputDecoration(
                    hintText: 'Contoh: 120',
                    suffixText: 'm²',
                    helperText: widget.maksimumLuasM2 == null
                        ? null
                        : 'Luas lahan ${widget.maksimumLuasM2!.toStringAsFixed(2)} m²',
                  ),
                  validator: (value) =>
                      validasiLuasTanam(value, maksimum: widget.maksimumLuasM2),
                ),
                const SizedBox(height: WijiSpacing.md),
                const Text(
                  'Tanggal tanam',
                  style: TextStyle(fontWeight: FontWeight.w700),
                ),
                const SizedBox(height: WijiSpacing.xs),
                OutlinedButton.icon(
                  onPressed: _menyimpan ? null : _pilihTanggal,
                  icon: const Icon(Icons.calendar_month_outlined),
                  label: Text(_formatTanggal(_tanggal)),
                ),
                const SizedBox(height: WijiSpacing.md),
                TextFormField(
                  controller: _catatan,
                  minLines: 1,
                  maxLines: 3,
                  decoration: const InputDecoration(
                    labelText: 'Catatan (opsional)',
                    hintText: 'Tambahkan catatan untuk rencana ini',
                  ),
                ),
                if (_error != null) ...[
                  const SizedBox(height: WijiSpacing.md),
                  Text(
                    _error!,
                    style: const TextStyle(color: WijiColors.brick),
                  ),
                ],
                const SizedBox(height: WijiSpacing.md),
                FilledButton.icon(
                  onPressed: _menyimpan ? null : _simpan,
                  icon: _menyimpan
                      ? const SizedBox.square(
                          dimension: 18,
                          child: CircularProgressIndicator(strokeWidth: 2),
                        )
                      : const Icon(Icons.bookmark_add_outlined),
                  label: Text(_menyimpan ? 'Menyimpan…' : 'Simpan rencana'),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }

  Widget _ringkasanTanaman() => Container(
    padding: const EdgeInsets.all(WijiSpacing.md),
    decoration: BoxDecoration(
      color: WijiColors.leaf,
      borderRadius: BorderRadius.circular(18),
    ),
    child: Row(
      children: [
        const Icon(Icons.eco_outlined, color: WijiColors.mossDeep),
        const SizedBox(width: WijiSpacing.sm),
        Expanded(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(
                widget.kandidat.tanaman.nama,
                style: const TextStyle(fontWeight: FontWeight.w800),
              ),
              Text(
                '${widget.rekomendasi.namaLahan} · skor ${widget.kandidat.skor}',
                style: Theme.of(context).textTheme.bodySmall,
              ),
            ],
          ),
        ),
      ],
    ),
  );

  void _kurangi() {
    final value = int.tryParse(_bibit.text) ?? 1;
    if (value <= 1) return;
    setState(() => _bibit.text = '${value - 1}');
  }

  void _tambah() {
    final value = int.tryParse(_bibit.text) ?? 0;
    setState(() => _bibit.text = '${value + 1}');
  }

  String _formatTanggal(DateTime date) {
    const bulan = [
      'Jan',
      'Feb',
      'Mar',
      'Apr',
      'Mei',
      'Jun',
      'Jul',
      'Agu',
      'Sep',
      'Okt',
      'Nov',
      'Des',
    ];
    return '${date.day} ${bulan[date.month - 1]} ${date.year}';
  }
}
