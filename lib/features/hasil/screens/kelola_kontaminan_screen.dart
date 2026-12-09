import 'package:material_ui/material_ui.dart';
import 'package:wiji_mobile/core/api/api_client.dart';
import 'package:wiji_mobile/features/hasil/models/detail_hasil.dart';
import 'package:wiji_mobile/features/hasil/services/hasil_service.dart';
import 'package:wiji_mobile/core/utils/angka.dart';

class KelolaKontaminanScreen extends StatefulWidget {
  const KelolaKontaminanScreen({
    super.key,
    required this.detail,
    required this.service,
    required this.bolehKelola,
  });

  final DetailHasil detail;
  final HasilService service;
  final bool bolehKelola;

  @override
  State<KelolaKontaminanScreen> createState() => _KelolaKontaminanScreenState();
}

class _KelolaKontaminanScreenState extends State<KelolaKontaminanScreen> {
  late final _temuan = [...widget.detail.kontaminan];
  bool _sibuk = false;

  void _tampilkanPesan(String pesan) {
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(content: Text(pesan)),
    );
  }

  Future<void> _bukaForm([TemuanKontaminan? temuan]) async {
    if (_sibuk) return;
    setState(() => _sibuk = true);

    try {
      final pilihan = await widget.service.jenisKontaminan();
      if (!mounted) return;

      if (pilihan.isEmpty) {
        _tampilkanPesan('Jenis kontaminan belum tersedia di server ini.');
        return;
      }

      final tersimpan = await showDialog<TemuanKontaminan>(
        context: context,
        barrierDismissible: false,
        builder: (_) => _FormKontaminan(
          pilihan: pilihan,
          awal: temuan,
          simpan: (data) => widget.service.simpanKontaminan(
            hasilId: widget.detail.hasil.id,
            temuanId: temuan?.id,
            data: data,
          ),
        ),
      );

      if (!mounted || tersimpan == null) return;
      setState(() {
        final index = _temuan.indexWhere((item) => item.id == tersimpan.id);
        if (index == -1) {
          _temuan.add(tersimpan);
        } else {
          _temuan[index] = tersimpan;
        }
      });
    } catch (error) {
      if (mounted) {
        _tampilkanPesan(
          error is ApiException ? error.message : 'Jenis kontaminan gagal dimuat.',
        );
      }
    } finally {
      if (mounted) setState(() => _sibuk = false);
    }
  }

  Future<void> _hapus(TemuanKontaminan temuan) async {
    final setuju = await showDialog<bool>(
      context: context,
      builder: (dialogContext) => AlertDialog(
        title: const Text('Hapus temuan?'),
        content: Text('Temuan ${temuan.nama} akan dihapus dari hasil ini.'),
        actions: [
          TextButton(
            onPressed: () => Navigator.of(dialogContext).pop(false),
            child: const Text('Batal'),
          ),
          FilledButton(
            onPressed: () => Navigator.of(dialogContext).pop(true),
            child: const Text('Hapus'),
          ),
        ],
      ),
    );

    if (!mounted || setuju != true || _sibuk) return;
    setState(() => _sibuk = true);

    try {
      await widget.service.hapusKontaminan(temuan.id);
      if (mounted) {
        setState(() => _temuan.removeWhere((item) => item.id == temuan.id));
      }
    } catch (error) {
      if (mounted) {
        _tampilkanPesan(error is ApiException ? error.message : 'Temuan gagal dihapus.');
      }
    } finally {
      if (mounted) setState(() => _sibuk = false);
    }
  }

  String _ringkasan(TemuanKontaminan item) {
    final satuan = item.satuan == 'ug/kg' ? 'µg/kg' : item.satuan;
    return [
      item.statusLabel,
      if (item.nilai != null) '${angkaRapi(item.nilai!)} $satuan',
      if (item.batasDeteksi != null)
        'Batas deteksi ${angkaRapi(item.batasDeteksi!)} $satuan',
      if (item.metode.isNotEmpty) 'Metode ${item.metode}',
      if (item.catatan.isNotEmpty) item.catatan,
    ].join('\n');
  }

  @override
  Widget build(BuildContext context) {
    return PopScope(
      canPop: !_sibuk,
      child: Scaffold(
        appBar: AppBar(title: const Text('Temuan kontaminan')),
        body: ListView(
          padding: const EdgeInsets.all(20),
          children: [
            Text(widget.detail.hasil.namaLahanTampilan),
            if (widget.bolehKelola) ...[
              const SizedBox(height: 12),
              FilledButton.icon(
                onPressed: _sibuk ? null : () => _bukaForm(),
                icon: const Icon(Icons.add),
                label: const Text('Tambah temuan'),
              ),
            ],
            if (_sibuk) const LinearProgressIndicator(),
            if (_temuan.isEmpty)
              const Padding(
                padding: EdgeInsets.symmetric(vertical: 20),
                child: Text('Belum ada temuan kontaminan yang dicatat.'),
              ),
            for (final item in _temuan)
              ListTile(
                title: Text(item.nama),
                subtitle: Text(_ringkasan(item)),
                trailing: widget.bolehKelola
                    ? Row(
                        mainAxisSize: MainAxisSize.min,
                        children: [
                          IconButton(
                            tooltip: 'Ubah ${item.nama}',
                            onPressed: _sibuk ? null : () => _bukaForm(item),
                            icon: const Icon(Icons.edit_outlined),
                          ),
                          IconButton(
                            tooltip: 'Hapus ${item.nama}',
                            onPressed: _sibuk ? null : () => _hapus(item),
                            icon: const Icon(Icons.delete_outline),
                          ),
                        ],
                      )
                    : null,
              ),
          ],
        ),
      ),
    );
  }
}

class _FormKontaminan extends StatefulWidget {
  const _FormKontaminan({
    required this.pilihan,
    required this.awal,
    required this.simpan,
  });

  final Map<int, String> pilihan;
  final TemuanKontaminan? awal;
  final Future<TemuanKontaminan> Function(Map<String, Object?>) simpan;

  @override
  State<_FormKontaminan> createState() => _FormKontaminanState();
}

class _FormKontaminanState extends State<_FormKontaminan> {
  final _form = GlobalKey<FormState>();
  final _data = <String, Object?>{};
  late String _status = widget.awal?.status ?? 'tidak_terdeteksi';
  bool _menyimpan = false;
  String? _error;

  Future<void> _simpan() async {
    final form = _form.currentState!;
    if (_menyimpan || !form.validate()) return;
    form.save();

    setState(() {
      _menyimpan = true;
      _error = null;
    });

    try {
      final temuan = await widget.simpan({
        ..._data,
        'status': _status,
        if (_status == 'tidak_terdeteksi') 'nilai': null,
      });
      if (mounted) Navigator.of(context).pop(temuan);
    } catch (error) {
      if (!mounted) return;
      setState(() {
        _menyimpan = false;
        _error = error is ApiException ? error.message : 'Temuan gagal disimpan.';
      });
    }
  }

  Widget _kolom(
    String field,
    String label,
    String? awal, {
    bool angka = false,
    bool wajib = false,
  }) {
    return Padding(
      padding: const EdgeInsets.only(top: 12),
      child: TextFormField(
        key: ValueKey(field),
        initialValue: awal,
        enabled: !_menyimpan,
        decoration: InputDecoration(labelText: label),
        keyboardType: angka
            ? const TextInputType.numberWithOptions(decimal: true)
            : TextInputType.text,
        validator: (input) {
          final nilai = (input ?? '').trim().replaceAll(',', '.');
          if (nilai.isEmpty) return wajib ? 'Isi nilai pengukuran.' : null;
          if (!angka) return null;
          final angkaInput = double.tryParse(nilai);
          if (angkaInput == null || !angkaInput.isFinite || angkaInput < 0) {
            return 'Masukkan angka nol atau lebih.';
          }
          return null;
        },
        onSaved: (input) {
          final nilai = (input ?? '').trim();
          _data[field] = angka
              ? (nilai.isEmpty ? null : nilai.replaceAll(',', '.'))
              : nilai;
        },
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final awal = widget.awal;
    return PopScope(
      canPop: !_menyimpan,
      child: AlertDialog(
        title: Text(awal == null ? 'Tambah temuan' : 'Ubah temuan'),
        content: SingleChildScrollView(
          child: SizedBox(
            width: 360,
            child: Form(
              key: _form,
              child: Column(
                mainAxisSize: MainAxisSize.min,
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: [
                  DropdownButtonFormField<int>(
                    initialValue: widget.pilihan.containsKey(awal?.jenisId)
                        ? awal?.jenisId
                        : null,
                    isExpanded: true,
                    decoration: const InputDecoration(labelText: 'Kontaminan'),
                    items: [
                      for (final pilihan in widget.pilihan.entries)
                        DropdownMenuItem(
                          value: pilihan.key,
                          child: Text(pilihan.value, overflow: TextOverflow.ellipsis),
                        ),
                    ],
                    onChanged: _menyimpan ? null : (_) {},
                    validator: (id) => id == null ? 'Pilih kontaminan.' : null,
                    onSaved: (id) => _data['kontaminan'] = id,
                  ),
                  const SizedBox(height: 12),
                  DropdownButtonFormField<String>(
                    initialValue: _status,
                    decoration: const InputDecoration(labelText: 'Status'),
                    items: const [
                      DropdownMenuItem(
                        value: 'tidak_terdeteksi',
                        child: Text('Tidak terdeteksi'),
                      ),
                      DropdownMenuItem(
                        value: 'terdeteksi',
                        child: Text('Terdeteksi'),
                      ),
                    ],
                    onChanged: _menyimpan
                        ? null
                        : (status) => setState(() => _status = status!),
                  ),
                  if (_status == 'terdeteksi')
                    _kolom('nilai', 'Nilai', awal?.nilai, angka: true, wajib: true),
                  _kolom('batas_deteksi', 'Batas deteksi', awal?.batasDeteksi, angka: true),
                  const SizedBox(height: 12),
                  DropdownButtonFormField<String>(
                    initialValue: awal?.satuan ?? '',
                    decoration: const InputDecoration(labelText: 'Satuan'),
                    items: const [
                      DropdownMenuItem(value: '', child: Text('Belum diisi')),
                      DropdownMenuItem(value: 'mg/kg', child: Text('mg/kg')),
                      DropdownMenuItem(value: 'ug/kg', child: Text('µg/kg')),
                    ],
                    onChanged: _menyimpan ? null : (_) {},
                    onSaved: (satuan) => _data['satuan'] = satuan ?? '',
                  ),
                  _kolom('metode', 'Metode (opsional)', awal?.metode),
                  _kolom('catatan', 'Catatan (opsional)', awal?.catatan),
                  if (_error != null) ...[
                    const SizedBox(height: 12),
                    Text(
                      _error!,
                      style: TextStyle(color: Theme.of(context).colorScheme.error),
                    ),
                  ],
                ],
              ),
            ),
          ),
        ),
        actions: [
          TextButton(
            onPressed: _menyimpan ? null : () => Navigator.of(context).pop(),
            child: const Text('Batal'),
          ),
          FilledButton(
            onPressed: _menyimpan ? null : _simpan,
            child: Text(_menyimpan ? 'Menyimpan…' : 'Simpan'),
          ),
        ],
      ),
    );
  }
}