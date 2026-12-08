import 'package:flutter/services.dart';
import 'package:material_ui/material_ui.dart';
import 'package:wiji_mobile/core/api/api_client.dart';
import 'package:wiji_mobile/core/theme/wiji_colors.dart';
import 'package:wiji_mobile/core/theme/wiji_theme.dart';
import 'package:wiji_mobile/core/widgets/state_views.dart';
import 'package:wiji_mobile/features/rekomendasi/models/rekomendasi_data.dart';
import 'package:wiji_mobile/features/rekomendasi/screens/simpan_rencana_sheet.dart';
import 'package:wiji_mobile/features/rekomendasi/services/rekomendasi_service.dart';

class DetailRencanaScreen extends StatefulWidget {
  const DetailRencanaScreen({
    super.key,
    required this.rencanaId,
    required this.service,
  });
  final int rencanaId;
  final RekomendasiService service;

  @override
  State<DetailRencanaScreen> createState() => _DetailRencanaScreenState();
}

class _DetailRencanaScreenState extends State<DetailRencanaScreen> {
  RencanaTanam? _rencana;
  bool _memuat = true;
  bool _mengubah = false;
  String? _error;

  @override
  void initState() {
    super.initState();
    _muat();
  }

  Future<void> _muat() async {
    setState(() {
      _memuat = true;
      _error = null;
    });
    try {
      final data = await widget.service.detail(widget.rencanaId);
      if (!mounted) return;
      setState(() {
        _rencana = data;
        _memuat = false;
      });
    } catch (error) {
      if (!mounted) return;
      setState(() {
        _memuat = false;
        _error = error is ApiException
            ? error.message
            : 'Detail rencana belum bisa dimuat.';
      });
    }
  }

  Future<void> _ubahStatus(StatusRencana status) async {
    final current = _rencana;
    if (current == null || _mengubah || current.status == status) return;
    setState(() => _mengubah = true);
    try {
      final updated = await widget.service.ubahStatus(current.id, status);
      if (!mounted) return;
      setState(() {
        _rencana = updated;
        _mengubah = false;
      });
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text('Status rencana: ${updated.statusLabel}.')),
      );
    } on ApiException catch (error) {
      if (!mounted) return;
      setState(() => _mengubah = false);
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          backgroundColor: WijiColors.brick,
          content: Text(error.message),
        ),
      );
    }
  }

  Future<void> _ubahRencana() async {
    final current = _rencana;
    if (current == null ||
        _mengubah ||
        current.status == StatusRencana.selesai) {
      return;
    }
    final changes = await showModalBottomSheet<Map<String, Object?>>(
      context: context,
      isScrollControlled: true,
      useSafeArea: true,
      builder: (_) => _EditRencanaSheet(rencana: current),
    );
    if (!mounted || changes == null) return;
    setState(() => _mengubah = true);
    try {
      final updated = await widget.service.ubah(current.id, changes);
      if (!mounted) return;
      setState(() {
        _rencana = updated;
        _mengubah = false;
      });
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('Rencana berhasil diperbarui.')),
      );
    } on ApiException catch (error) {
      if (!mounted) return;
      setState(() => _mengubah = false);
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          backgroundColor: WijiColors.brick,
          content: Text(error.message),
        ),
      );
    }
  }

  Future<void> _hapus() async {
    final current = _rencana;
    if (current == null || _mengubah) return;
    final yakin = await showDialog<bool>(
      context: context,
      builder: (dialogContext) => AlertDialog(
        title: const Text('Hapus rencana tanam?'),
        content: Text(
          'Rencana ${current.tanaman.nama} dan snapshot rekomendasinya akan dihapus.',
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(dialogContext, false),
            child: const Text('Batal'),
          ),
          FilledButton(
            style: FilledButton.styleFrom(backgroundColor: WijiColors.brick),
            onPressed: () => Navigator.pop(dialogContext, true),
            child: const Text('Hapus rencana'),
          ),
        ],
      ),
    );
    if (!mounted || yakin != true) return;
    setState(() => _mengubah = true);
    try {
      await widget.service.hapus(current.id);
      if (mounted) Navigator.of(context).pop(true);
    } on ApiException catch (error) {
      if (!mounted) return;
      setState(() => _mengubah = false);
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          backgroundColor: WijiColors.brick,
          content: Text(error.message),
        ),
      );
    }
  }

  @override
  Widget build(BuildContext context) {
    final done = _rencana?.status == StatusRencana.selesai;
    return Scaffold(
      appBar: AppBar(
        title: const Text('Detail rencana'),
        actions: [
          PopupMenuButton<String>(
            tooltip: 'Pilihan rencana',
            enabled: !_memuat && !_mengubah && _rencana != null,
            onSelected: (action) {
              if (action == 'hapus') _hapus();
            },
            itemBuilder: (_) => const [
              PopupMenuItem(value: 'hapus', child: Text('Hapus rencana')),
            ],
          ),
        ],
      ),
      body: _isi(),
      bottomNavigationBar: _rencana == null || done
          ? null
          : SafeArea(
              minimum: const EdgeInsets.fromLTRB(20, 8, 20, 16),
              child: FilledButton.icon(
                onPressed: _mengubah ? null : _ubahRencana,
                icon: const Icon(Icons.edit_outlined),
                label: const Text('Ubah rencana'),
              ),
            ),
    );
  }

  Widget _isi() {
    if (_memuat) return const LoadingView(message: 'Memuat detail rencana…');
    if (_error != null) return ErrorView(message: _error!, onRetry: _muat);
    final item = _rencana;
    if (item == null) {
      return const EmptyView(
        title: 'Rencana tidak ditemukan',
        message: 'Rencana ini mungkin sudah dihapus.',
      );
    }
    return ListView(
      padding: const EdgeInsets.fromLTRB(20, 8, 20, 24),
      children: [
        _hero(item),
        const SizedBox(height: WijiSpacing.md),
        const Text(
          'Status rencana',
          style: TextStyle(fontWeight: FontWeight.w700),
        ),
        const SizedBox(height: WijiSpacing.xs),
        SegmentedButton<StatusRencana>(
          segments: [
            for (final status in StatusRencana.values)
              ButtonSegment(
                value: status,
                label: Text(status.label),
                enabled: !_mengubah && status.index >= item.status.index,
              ),
          ],
          selected: {item.status},
          showSelectedIcon: false,
          onSelectionChanged: _mengubah
              ? null
              : (selection) => _ubahStatus(selection.first),
        ),
        if (_mengubah) ...[
          const SizedBox(height: 8),
          const LinearProgressIndicator(),
        ],
        const SizedBox(height: WijiSpacing.md),
        _info(item),
        const SizedBox(height: WijiSpacing.md),
        Card(
          child: Padding(
            padding: const EdgeInsets.all(WijiSpacing.md),
            child: Text(
              'Skor rekomendasi ${item.skor}/100 · data tanah ${item.kelengkapanData}% lengkap',
              style: const TextStyle(fontWeight: FontWeight.w600),
            ),
          ),
        ),
        if (item.alasan.isNotEmpty) ...[
          const SizedBox(height: WijiSpacing.md),
          Card(
            child: Padding(
              padding: const EdgeInsets.all(WijiSpacing.md),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  const Text(
                    'Alasan rekomendasi',
                    style: TextStyle(fontWeight: FontWeight.w800),
                  ),
                  const SizedBox(height: 8),
                  for (final reason in item.alasan)
                    Padding(
                      padding: const EdgeInsets.only(bottom: 6),
                      child: Row(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          const Icon(
                            Icons.check_circle_outline,
                            size: 17,
                            color: WijiColors.moss,
                          ),
                          const SizedBox(width: 6),
                          Expanded(child: Text(reason)),
                        ],
                      ),
                    ),
                ],
              ),
            ),
          ),
        ],
      ],
    );
  }

  Widget _hero(RencanaTanam item) => Container(
    padding: const EdgeInsets.all(WijiSpacing.md),
    decoration: BoxDecoration(
      color: WijiColors.leaf,
      borderRadius: BorderRadius.circular(24),
    ),
    child: Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        const Center(
          child: Icon(Icons.eco_outlined, size: 58, color: WijiColors.mossDeep),
        ),
        const SizedBox(height: 8),
        Text(
          '${item.namaLahan.toUpperCase()} · SKOR ${item.skor}',
          style: const TextStyle(
            fontSize: 10,
            letterSpacing: .7,
            fontWeight: FontWeight.w800,
            color: WijiColors.mossDeep,
          ),
        ),
        Text(item.tanaman.nama, style: WijiFont.display(25)),
        Text(
          item.namaTujuan,
          style: const TextStyle(color: WijiColors.inkSoft),
        ),
      ],
    ),
  );

  Widget _info(RencanaTanam item) => Card(
    child: Column(
      children: [
        _infoRow(
          Icons.grass_outlined,
          'Jumlah bibit',
          item.jumlahBibit == null
              ? 'Belum diatur'
              : '${item.jumlahBibit} bibit',
        ),
        const Divider(height: 1, indent: 16, endIndent: 16),
        _infoRow(
          Icons.square_foot_outlined,
          'Luas tanam',
          item.luasTanamM2 == null
              ? 'Belum diatur'
              : '${_angka(item.luasTanamM2!)} m²',
        ),
        const Divider(height: 1, indent: 16, endIndent: 16),
        _infoRow(
          Icons.calendar_month_outlined,
          'Mulai tanam',
          item.tanggalTanam == null
              ? 'Belum ditentukan'
              : _tanggal(item.tanggalTanam!),
        ),
        if (item.catatan.trim().isNotEmpty) ...[
          const Divider(height: 1, indent: 16, endIndent: 16),
          _infoRow(Icons.notes_outlined, 'Catatan', item.catatan),
        ],
      ],
    ),
  );

  Widget _infoRow(IconData icon, String label, String value) => Padding(
    padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 13),
    child: Row(
      children: [
        Icon(icon, size: 18, color: WijiColors.moss),
        const SizedBox(width: 8),
        Expanded(
          child: Text(label, style: const TextStyle(color: WijiColors.inkSoft)),
        ),
        const SizedBox(width: 8),
        Flexible(
          child: Text(
            value,
            textAlign: TextAlign.end,
            style: const TextStyle(fontWeight: FontWeight.w700),
          ),
        ),
      ],
    ),
  );

  String _angka(double value) => value == value.roundToDouble()
      ? value.toInt().toString()
      : value.toStringAsFixed(2);
  String _tanggal(DateTime value) {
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
    return '${value.day} ${bulan[value.month - 1]} ${value.year}';
  }
}

class _EditRencanaSheet extends StatefulWidget {
  const _EditRencanaSheet({required this.rencana});
  final RencanaTanam rencana;
  @override
  State<_EditRencanaSheet> createState() => _EditRencanaSheetState();
}

class _EditRencanaSheetState extends State<_EditRencanaSheet> {
  final _formKey = GlobalKey<FormState>();
  late final _bibit = TextEditingController(
    text: widget.rencana.jumlahBibit?.toString() ?? '',
  );
  late final _luas = TextEditingController(
    text: widget.rencana.luasTanamM2?.toString() ?? '',
  );
  late final _catatan = TextEditingController(text: widget.rencana.catatan);
  DateTime? _tanggal;

  @override
  void initState() {
    super.initState();
    _tanggal = widget.rencana.tanggalTanam;
  }

  @override
  void dispose() {
    _bibit.dispose();
    _luas.dispose();
    _catatan.dispose();
    super.dispose();
  }

  Future<void> _pilihTanggal() async {
    final value = await showDatePicker(
      context: context,
      initialDate: _tanggal ?? DateTime.now(),
      firstDate: DateTime(2000),
      lastDate: DateTime(2100),
      helpText: 'Pilih tanggal tanam',
    );
    if (value != null && mounted) setState(() => _tanggal = value);
  }

  void _simpan() {
    if (!_formKey.currentState!.validate()) return;
    final seed = _bibit.text.trim();
    final area = _luas.text.trim();
    final date = _tanggal;
    Navigator.of(context).pop(<String, Object?>{
      'jumlah_bibit': seed.isEmpty ? null : int.parse(seed),
      'luas_tanam_m2': area.isEmpty
          ? null
          : double.parse(area.replaceAll(',', '.')).toStringAsFixed(2),
      'tanggal_tanam': date == null
          ? null
          : '${date.year.toString().padLeft(4, '0')}-${date.month.toString().padLeft(2, '0')}-${date.day.toString().padLeft(2, '0')}',
      'catatan': _catatan.text.trim(),
    });
  }

  @override
  Widget build(BuildContext context) => Padding(
    padding: EdgeInsets.only(bottom: MediaQuery.viewInsetsOf(context).bottom),
    child: SingleChildScrollView(
      child: Padding(
        padding: const EdgeInsets.fromLTRB(20, 16, 20, 24),
        child: Form(
          key: _formKey,
          child: Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              Text('Ubah rencana', style: WijiFont.display(22)),
              const SizedBox(height: 16),
              TextFormField(
                controller: _bibit,
                keyboardType: TextInputType.number,
                inputFormatters: [FilteringTextInputFormatter.digitsOnly],
                decoration: const InputDecoration(labelText: 'Jumlah bibit'),
                validator: (value) => value == null || value.trim().isEmpty
                    ? null
                    : validasiJumlahBibit(value),
              ),
              const SizedBox(height: 12),
              TextFormField(
                controller: _luas,
                keyboardType: const TextInputType.numberWithOptions(
                  decimal: true,
                ),
                inputFormatters: [
                  FilteringTextInputFormatter.allow(RegExp(r'[0-9.,]')),
                ],
                decoration: const InputDecoration(
                  labelText: 'Luas tanam',
                  suffixText: 'm²',
                ),
                validator: (value) => value == null || value.trim().isEmpty
                    ? null
                    : validasiLuasTanam(
                        value,
                        maksimum: widget.rencana.luasLahanM2,
                      ),
              ),
              const SizedBox(height: 12),
              OutlinedButton.icon(
                onPressed: _pilihTanggal,
                icon: const Icon(Icons.calendar_month_outlined),
                label: Text(
                  _tanggal == null
                      ? 'Pilih tanggal tanam'
                      : '${_tanggal!.day}/${_tanggal!.month}/${_tanggal!.year}',
                ),
              ),
              TextButton(
                onPressed: () => setState(() => _tanggal = null),
                child: const Text('Hapus tanggal'),
              ),
              TextFormField(
                controller: _catatan,
                minLines: 1,
                maxLines: 3,
                decoration: const InputDecoration(labelText: 'Catatan'),
              ),
              const SizedBox(height: 16),
              FilledButton(
                onPressed: _simpan,
                child: const Text('Simpan perubahan'),
              ),
            ],
          ),
        ),
      ),
    ),
  );
}
