import 'package:material_ui/material_ui.dart';
import 'package:provider/provider.dart';
import 'package:wiji_mobile/core/api/api_client.dart';
import 'package:wiji_mobile/core/theme/wiji_colors.dart';
import 'package:wiji_mobile/core/theme/wiji_theme.dart';
import 'package:wiji_mobile/core/widgets/bar_atas.dart';
import 'package:wiji_mobile/features/auth/sesi.dart';
import 'package:wiji_mobile/features/lahan/models/lahan.dart';
import 'package:wiji_mobile/features/lahan/services/lahan_service.dart';

class TambahLahanScreen extends StatefulWidget {
  const TambahLahanScreen({super.key, this.lahan, this.service});

  final Lahan? lahan;
  final LahanService? service;

  @override
  State<TambahLahanScreen> createState() => _TambahLahanScreenState();
}

class _TambahLahanScreenState extends State<TambahLahanScreen> {
  static const _penggunaan = [
    ('sawah', 'Sawah'),
    ('kebun', 'Kebun'),
    ('pekarangan', 'Pekarangan'),
    ('ladang', 'Ladang'),
    ('tambak', 'Tambak'),
    ('lainnya', 'Lainnya'),
  ];

  late final LahanService _service;
  late final TextEditingController _nama;
  late final TextEditingController _luas;
  final _formKey = GlobalKey<FormState>();

  String _alamat = '';
  double? _latitude;
  double? _longitude;
  String? _penggunaanTerpilih;
  List<TujuanPengelolaan> _tujuan = const [];
  final Set<int> _tujuanTerpilih = {};
  bool _memuatTujuan = true;
  bool _menyimpan = false;
  String? _errorTujuan;
  String? _errorSimpan;
  String? _errorPenggunaan;

  bool get _modeEdit => widget.lahan != null;

  @override
  void initState() {
    super.initState();
    final awal = widget.lahan;
    _service = widget.service ?? LahanService(api: context.read<Sesi>().api);
    _nama = TextEditingController(text: awal?.nama ?? '');
    _luas = TextEditingController(
      text: awal == null || awal.luasM2 == null
          ? ''
          : awal.labelLuas.replaceFirst(' m²', ''),
    );
    _alamat = awal?.alamat ?? '';
    _latitude = awal?.latitude;
    _longitude = awal?.longitude;
    _penggunaanTerpilih = awal?.penggunaan.isNotEmpty == true
        ? awal!.penggunaan
        : null;
    _tujuanTerpilih.addAll([
      for (final tujuan in awal?.tujuan ?? const <TujuanPengelolaan>[])
        if (tujuan.id != null) tujuan.id!,
    ]);
    _muatTujuan();
  }

  @override
  void dispose() {
    _nama.dispose();
    _luas.dispose();
    super.dispose();
  }

  Future<void> _muatTujuan() async {
    try {
      final data = await _service.tujuanPengelolaan();
      if (!mounted) return;
      setState(() {
        _tujuan = data;
        _memuatTujuan = false;
        if (_tujuanTerpilih.isEmpty && widget.lahan != null) {
          for (final pilihan in data) {
            if (widget.lahan!.tujuan.any(
              (tujuan) => tujuan.nama == pilihan.nama,
            )) {
              final id = pilihan.id;
              if (id != null) _tujuanTerpilih.add(id);
            }
          }
        }
      });
    } on ApiException catch (error) {
      if (!mounted) return;
      setState(() {
        _memuatTujuan = false;
        _errorTujuan = error.message;
      });
    } catch (_) {
      if (!mounted) return;
      setState(() {
        _memuatTujuan = false;
        _errorTujuan = 'Pilihan tujuan pengelolaan belum bisa dimuat.';
      });
    }
  }

  Future<void> _simpan() async {
    FocusScope.of(context).unfocus();
    if (!_formKey.currentState!.validate()) return;

    if (_penggunaanTerpilih == null) {
      setState(() => _errorPenggunaan = 'Pilih penggunaan lahan.');
      return;
    }

    setState(() {
      _menyimpan = true;
      _errorSimpan = null;
      _errorPenggunaan = null;
    });

    final data = <String, dynamic>{
      'nama': _nama.text.trim(),
      'alamat': _alamat.isEmpty ? null : _alamat,
      'latitude': _latitude,
      'longitude': _longitude,
      'luas_m2': _parseLuas(_luas.text),
      'penggunaan': _penggunaanTerpilih,
      'kondisi': widget.lahan?.kondisi ?? '',
      'tujuan': _tujuanTerpilih.toList(),
    };

    try {
      if (_modeEdit) {
        await _service.ubah(widget.lahan!.id, data);
      } else {
        await _service.tambah(data);
      }
      if (mounted) Navigator.of(context).pop(true);
    } on ApiException catch (error) {
      if (!mounted) return;
      setState(() {
        _menyimpan = false;
        _errorSimpan = error.message;
      });
    } catch (_) {
      if (!mounted) return;
      setState(() {
        _menyimpan = false;
        _errorSimpan = _modeEdit
            ? 'Perubahan lahan belum bisa disimpan. Coba lagi.'
            : 'Lahan belum bisa disimpan. Coba lagi.';
      });
    }
  }

  double? _parseLuas(String nilai) {
    final teks = nilai.trim().replaceAll(' ', '');
    if (teks.isEmpty) return null;
    final formatIndonesia = teks.contains(',')
        ? teks.replaceAll('.', '').replaceAll(',', '.')
        : teks.replaceAll('.', '');
    return double.tryParse(formatIndonesia);
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: WijiColors.paper,
      body: SafeArea(
        bottom: false,
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            BarAtas(label: _modeEdit ? 'EDIT LAHAN' : 'LAHAN BARU'),
            Padding(
              padding: const EdgeInsets.fromLTRB(
                WijiSpacing.lg,
                WijiSpacing.md,
                WijiSpacing.lg,
                WijiSpacing.sm,
              ),
              child: Text.rich(
                TextSpan(
                  text: _modeEdit ? 'Edit ' : 'Tambah ',
                  children: [
                    TextSpan(text: 'lahan.', style: WijiFont.miring()),
                  ],
                ),
                style: WijiFont.display(30, tinggi: 1.1),
              ),
            ),
            Expanded(
              child: Form(
                key: _formKey,
                child: ListView(
                  padding: const EdgeInsets.fromLTRB(
                    WijiSpacing.lg,
                    WijiSpacing.sm,
                    WijiSpacing.lg,
                    WijiSpacing.lg,
                  ),
                  children: [
                    _label('Nama lahan'),
                    TextFormField(
                      controller: _nama,
                      textCapitalization: TextCapitalization.words,
                      textInputAction: TextInputAction.next,
                      decoration: const InputDecoration(
                        hintText: 'Contoh: Kebun Lereng Cibodas',
                        isDense: true,
                      ),
                      validator: (value) =>
                          value == null || value.trim().isEmpty
                          ? 'Nama lahan wajib diisi.'
                          : null,
                    ),
                    const SizedBox(height: WijiSpacing.md),
                    _label('Lokasi'),
                    _KartuLokasi(
                      alamat: _alamat,
                      koordinat: _labelKoordinat,
                    ),
                    const SizedBox(height: WijiSpacing.md),
                    _label('Penggunaan'),
                    Wrap(
                      spacing: WijiSpacing.sm,
                      runSpacing: WijiSpacing.sm,
                      children: [
                        for (final (kode, nama) in _penggunaan)
                          ChoiceChip(
                            label: Text(nama),
                            selected: _penggunaanTerpilih == kode,
                            onSelected: (_) {
                              setState(() {
                                _penggunaanTerpilih = kode;
                                _errorPenggunaan = null;
                              });
                            },
                          ),
                      ],
                    ),
                    if (_errorPenggunaan != null) ...[
                      const SizedBox(height: WijiSpacing.xs),
                      Text(
                        _errorPenggunaan!,
                        style: TextStyle(
                          color: Theme.of(context).colorScheme.error,
                          fontSize: 12,
                        ),
                      ),
                    ],
                    const SizedBox(height: WijiSpacing.md),
                    _label('Luas'),
                    TextFormField(
                      controller: _luas,
                      keyboardType: const TextInputType.numberWithOptions(
                        decimal: true,
                      ),
                      decoration: const InputDecoration(
                        hintText: 'Contoh: 1.200',
                        suffixText: 'm²',
                        isDense: true,
                      ),
                      validator: (value) {
                        if (value == null || value.trim().isEmpty) return null;
                        final luas = _parseLuas(value);
                        if (luas == null || luas <= 0) {
                          return 'Masukkan luas lebih dari 0 m².';
                        }
                        return null;
                      },
                    ),
                    const SizedBox(height: WijiSpacing.md),
                    _label('Tujuan pengelolaan'),
                    _pilihanTujuan(),
                    if (_errorSimpan != null) ...[
                      const SizedBox(height: WijiSpacing.md),
                      Text(
                        _errorSimpan!,
                        style: TextStyle(
                          color: Theme.of(context).colorScheme.error,
                          fontWeight: FontWeight.w600,
                        ),
                      ),
                    ],
                  ],
                ),
              ),
            ),
            SafeArea(
              top: false,
              child: Padding(
                padding: const EdgeInsets.fromLTRB(
                  WijiSpacing.lg,
                  WijiSpacing.sm,
                  WijiSpacing.lg,
                  WijiSpacing.md,
                ),
                child: SizedBox(
                  height: 56,
                  child: FilledButton(
                    onPressed: _menyimpan ? null : _simpan,
                    style: FilledButton.styleFrom(
                      padding: const EdgeInsets.symmetric(
                        horizontal: WijiSpacing.sm,
                      ),
                    ),
                    child: Row(
                      children: [
                        Container(
                          width: 40,
                          height: 40,
                          decoration: const BoxDecoration(
                            color: WijiColors.leaf,
                            shape: BoxShape.circle,
                          ),
                          child: _menyimpan
                              ? const Padding(
                                  padding: EdgeInsets.all(10),
                                  child: CircularProgressIndicator(
                                    strokeWidth: 2,
                                    color: WijiColors.forest,
                                  ),
                                )
                              : const Icon(
                                  Icons.chevron_right,
                                  color: WijiColors.forest,
                                ),
                        ),
                        const Expanded(
                          child: Text(
                            'Simpan lahan',
                            textAlign: TextAlign.center,
                          ),
                        ),
                        const SizedBox(width: 40),
                      ],
                    ),
                  ),
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }

  String get _labelKoordinat {
    final latitude = _latitude;
    final longitude = _longitude;
    if (latitude == null || longitude == null) {
      return 'Koordinat belum tersedia';
    }
    return '${_angkaPendek(latitude)} · ${_angkaPendek(longitude)}';
  }

  String _angkaPendek(double angka) =>
      angka.toStringAsFixed(2).replaceAll('.', ',');

  Widget _pilihanTujuan() {
    if (_memuatTujuan) {
      return const Padding(
        padding: EdgeInsets.symmetric(vertical: WijiSpacing.sm),
        child: LinearProgressIndicator(),
      );
    }
    if (_errorTujuan != null) {
      return Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            _errorTujuan!,
            style: const TextStyle(color: WijiColors.inkSoft, fontSize: 13),
          ),
          TextButton.icon(
            onPressed: () {
              setState(() {
                _memuatTujuan = true;
                _errorTujuan = null;
              });
              _muatTujuan();
            },
            icon: const Icon(Icons.refresh),
            label: const Text('Coba lagi'),
          ),
        ],
      );
    }
    if (_tujuan.isEmpty) {
      return const Text(
        'Belum ada pilihan tujuan pengelolaan.',
        style: TextStyle(color: WijiColors.inkSoft, fontSize: 13),
      );
    }

    return Wrap(
      spacing: WijiSpacing.sm,
      runSpacing: WijiSpacing.sm,
      children: [
        for (final tujuan in _tujuan)
          if (tujuan.id != null)
            FilterChip(
              label: Text(tujuan.nama),
              selected: _tujuanTerpilih.contains(tujuan.id),
              onSelected: (terpilih) {
                setState(() {
                  if (terpilih) {
                    _tujuanTerpilih.add(tujuan.id!);
                  } else {
                    _tujuanTerpilih.remove(tujuan.id);
                  }
                });
              },
            ),
      ],
    );
  }

  Widget _label(String text) {
    return Padding(
      padding: const EdgeInsets.only(bottom: WijiSpacing.xs),
      child: Text(
        text,
        style: const TextStyle(fontWeight: FontWeight.w700, fontSize: 13),
      ),
    );
  }
}

class _KartuLokasi extends StatelessWidget {
  const _KartuLokasi({
    required this.alamat,
    required this.koordinat,
  });

  final String alamat;
  final String koordinat;

  @override
  Widget build(BuildContext context) {
    return DecoratedBox(
      decoration: const BoxDecoration(
        color: WijiColors.white,
        borderRadius: BorderRadius.all(Radius.circular(20)),
      ),
      child: Column(
        children: [
          Container(
            height: 92,
            decoration: const BoxDecoration(
              color: WijiColors.paperDeep,
              borderRadius: BorderRadius.vertical(top: Radius.circular(20)),
            ),
            child: const Center(
              child: Column(
                mainAxisSize: MainAxisSize.min,
                children: [
                  Icon(Icons.map_outlined, color: WijiColors.inkSoft, size: 25),
                  SizedBox(height: WijiSpacing.xs),
                  Text(
                    'Peta belum tersedia',
                    style: TextStyle(
                      color: WijiColors.inkSoft,
                      fontSize: 13,
                      fontWeight: FontWeight.w600,
                    ),
                  ),
                ],
              ),
            ),
          ),
          Padding(
            padding: const EdgeInsets.fromLTRB(
              WijiSpacing.md,
              WijiSpacing.sm,
              WijiSpacing.sm,
              WijiSpacing.sm,
            ),
            child: Row(
              children: [
                const Icon(
                  Icons.location_on_outlined,
                  color: WijiColors.clay,
                  size: 20,
                ),
                const SizedBox(width: WijiSpacing.sm),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        alamat.isEmpty ? 'Lokasi belum dipilih' : alamat,
                        maxLines: 1,
                        overflow: TextOverflow.ellipsis,
                        style: const TextStyle(
                          fontWeight: FontWeight.w700,
                          fontSize: 14,
                        ),
                      ),
                      const SizedBox(height: 2),
                      Text(
                        koordinat,
                        style: const TextStyle(
                          color: WijiColors.inkSoft,
                          fontSize: 12,
                        ),
                      ),
                    ],
                  ),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}
