import 'package:material_ui/material_ui.dart';
import 'package:wiji_mobile/core/api/api_client.dart';
import 'package:wiji_mobile/features/hasil/models/detail_hasil.dart';
import 'package:wiji_mobile/features/hasil/services/hasil_service.dart';

class KelolaUnsurHaraScreen extends StatefulWidget {
  const KelolaUnsurHaraScreen({
    super.key,
    required this.detail,
    required this.service,
  });

  final DetailHasil detail;
  final HasilService service;

  @override
  State<KelolaUnsurHaraScreen> createState() => _KelolaUnsurHaraScreenState();
}

class _KelolaUnsurHaraScreenState extends State<KelolaUnsurHaraScreen> {
  static const _satuan = ['%', 'mg/kg', 'cmol(+)/kg'];

  late final _daftar = [...widget.detail.unsurHara];
  bool _menghapus = false;

  Future<void> _bukaForm([PengukuranUnsurHara? pengukuran]) async {
    final form = GlobalKey<FormState>();
    final data = <String, String>{};
    var menyimpan = false;
    String? pesanError;

    final tersimpan = await showDialog<PengukuranUnsurHara>(
      context: context,
      barrierDismissible: false,
      builder: (dialogContext) => StatefulBuilder(
        builder: (context, setDialogState) => PopScope(
          canPop: !menyimpan,
          child: AlertDialog(
            title: Text(
              pengukuran == null ? 'Tambah pengukuran' : 'Ubah pengukuran',
            ),
            content: SingleChildScrollView(
              child: SizedBox(
                width: 360,
                child: Form(
                  key: form,
                  child: Column(
                    mainAxisSize: MainAxisSize.min,
                    crossAxisAlignment: CrossAxisAlignment.stretch,
                    children: [
                      TextFormField(
                        initialValue: pengukuran?.nama,
                        enabled: !menyimpan,
                        decoration: const InputDecoration(labelText: 'Nama unsur'),
                        validator: (input) => (input ?? '').trim().isEmpty
                            ? 'Isi nama unsur.'
                            : null,
                        onSaved: (input) => data['nama_unsur'] = input!.trim(),
                      ),
                      const SizedBox(height: 12),
                      TextFormField(
                        initialValue: pengukuran?.nilai.toString(),
                        enabled: !menyimpan,
                        decoration: const InputDecoration(labelText: 'Nilai'),
                        keyboardType: const TextInputType.numberWithOptions(
                          decimal: true,
                        ),
                        validator: (input) {
                          final angka = double.tryParse(
                            (input ?? '').trim().replaceAll(',', '.'),
                          );
                          if (angka == null || !angka.isFinite || angka < 0) {
                            return 'Masukkan angka nol atau lebih.';
                          }
                          return null;
                        },
                        onSaved: (input) =>
                            data['nilai'] = input!.trim().replaceAll(',', '.'),
                      ),
                      const SizedBox(height: 12),
                      DropdownButtonFormField<String>(
                        initialValue: _satuan.contains(pengukuran?.satuan)
                            ? pengukuran?.satuan
                            : null,
                        isExpanded: true,
                        decoration: const InputDecoration(labelText: 'Satuan'),
                        items: [
                          for (final satuan in _satuan)
                            DropdownMenuItem(value: satuan, child: Text(satuan)),
                        ],
                        onChanged: menyimpan ? null : (_) {},
                        validator: (input) =>
                            input == null ? 'Pilih satuan.' : null,
                        onSaved: (input) => data['satuan'] = input!,
                      ),
                      const SizedBox(height: 12),
                      TextFormField(
                        initialValue: pengukuran?.metode,
                        enabled: !menyimpan,
                        decoration: const InputDecoration(
                          labelText: 'Metode (opsional)',
                        ),
                        onSaved: (input) => data['metode'] = (input ?? '').trim(),
                      ),
                      if (pesanError != null) ...[
                        const SizedBox(height: 12),
                        Text(
                          pesanError!,
                          style: TextStyle(
                            color: Theme.of(context).colorScheme.error,
                          ),
                        ),
                      ],
                    ],
                  ),
                ),
              ),
            ),
            actions: [
              TextButton(
                onPressed: menyimpan
                    ? null
                    : () => Navigator.of(dialogContext).pop(),
                child: const Text('Batal'),
              ),
              FilledButton(
                onPressed: menyimpan
                    ? null
                    : () async {
                        final state = form.currentState!;
                        if (!state.validate()) return;
                        state.save();

                        setDialogState(() {
                          menyimpan = true;
                          pesanError = null;
                        });

                        try {
                          final hasil = await widget.service.simpanUnsurHara(
                            hasilId: widget.detail.hasil.id,
                            pengukuranId: pengukuran?.id,
                            data: data,
                          );
                          if (dialogContext.mounted) {
                            Navigator.of(dialogContext).pop(hasil);
                          }
                        } catch (error) {
                          if (!dialogContext.mounted) return;
                          setDialogState(() {
                            menyimpan = false;
                            pesanError = error is ApiException
                                ? error.message
                                : 'Pengukuran gagal disimpan. Coba lagi.';
                          });
                        }
                      },
                child: Text(menyimpan ? 'Menyimpan…' : 'Simpan'),
              ),
            ],
          ),
        ),
      ),
    );

    if (!mounted || tersimpan == null) return;
    setState(() {
      final index = _daftar.indexWhere((item) => item.id == tersimpan.id);
      if (index < 0) {
        _daftar.add(tersimpan);
      } else {
        _daftar[index] = tersimpan;
      }
    });
  }

  Future<void> _hapus(PengukuranUnsurHara item) async {
    final setuju = await showDialog<bool>(
      context: context,
      builder: (dialogContext) => AlertDialog(
        title: const Text('Hapus pengukuran?'),
        content: Text('Pengukuran ${item.nama} akan dihapus dari hasil ini.'),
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

    if (!mounted || setuju != true || _menghapus) return;
    setState(() => _menghapus = true);

    try {
      await widget.service.hapusUnsurHara(item.id);
      if (mounted) {
        setState(() => _daftar.removeWhere((data) => data.id == item.id));
      }
    } catch (error) {
      if (!mounted) return;
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text(
            error is ApiException ? error.message : 'Pengukuran gagal dihapus.',
          ),
        ),
      );
    } finally {
      if (mounted) setState(() => _menghapus = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    return PopScope(
      canPop: !_menghapus,
      child: Scaffold(
        appBar: AppBar(title: const Text('Unsur hara')),
        body: ListView(
          padding: const EdgeInsets.all(20),
          children: [
            Text(widget.detail.hasil.namaLahanTampilan),
            const SizedBox(height: 12),
            FilledButton.icon(
              onPressed: _menghapus ? null : () => _bukaForm(),
              icon: const Icon(Icons.add),
              label: const Text('Tambah pengukuran'),
            ),
            if (_daftar.isEmpty)
              const Padding(
                padding: EdgeInsets.symmetric(vertical: 20),
                child: Text('Belum ada pengukuran unsur hara.'),
              ),
            for (final item in _daftar)
              ListTile(
                title: Text(item.nama),
                subtitle: Text(
                  '${item.nilai.toString().replaceAll('.', ',')} ${item.satuan}'
                  '${item.metode.isEmpty ? '' : ' · ${item.metode}'}',
                ),
                trailing: Row(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    IconButton(
                      tooltip: 'Ubah ${item.nama}',
                      onPressed: _menghapus ? null : () => _bukaForm(item),
                      icon: const Icon(Icons.edit_outlined),
                    ),
                    IconButton(
                      tooltip: 'Hapus ${item.nama}',
                      onPressed: _menghapus ? null : () => _hapus(item),
                      icon: const Icon(Icons.delete_outline),
                    ),
                  ],
                ),
              ),
          ],
        ),
      ),
    );
  }
}