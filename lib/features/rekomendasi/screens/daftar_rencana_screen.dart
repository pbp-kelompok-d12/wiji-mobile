import 'package:material_ui/material_ui.dart';
import 'package:provider/provider.dart';
import 'package:wiji_mobile/core/api/api_client.dart';
import 'package:wiji_mobile/core/theme/wiji_colors.dart';
import 'package:wiji_mobile/core/theme/wiji_theme.dart';
import 'package:wiji_mobile/core/widgets/state_views.dart';
import 'package:wiji_mobile/features/auth/sesi.dart';
import 'package:wiji_mobile/features/home/menu.dart';
import 'package:wiji_mobile/features/home/widgets/module_scaffold.dart';
import 'package:wiji_mobile/features/rekomendasi/models/rekomendasi_data.dart';
import 'package:wiji_mobile/features/rekomendasi/screens/detail_rencana_screen.dart';
import 'package:wiji_mobile/features/rekomendasi/services/rekomendasi_service.dart';

class DaftarRencanaScreen extends StatefulWidget {
  const DaftarRencanaScreen({super.key, this.service});

  final RekomendasiService? service;

  @override
  State<DaftarRencanaScreen> createState() => _DaftarRencanaScreenState();
}

class _DaftarRencanaScreenState extends State<DaftarRencanaScreen> {
  late final RekomendasiService _service;
  List<RencanaTanam> _rencana = [];
  StatusRencana? _filter;
  bool _tabAktif = false;
  bool _memuat = false;
  bool _sudahMemuat = false;
  String? _error;

  @override
  void initState() {
    super.initState();
    _service =
        widget.service ?? RekomendasiService(api: context.read<Sesi>().api);
  }

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    final aktif = TickerMode.valuesOf(context).enabled;
    final baruDibuka = aktif && !_tabAktif;
    _tabAktif = aktif;
    if (baruDibuka) _muat();
  }

  Future<void> _muat() async {
    if (_memuat) return;
    setState(() {
      _memuat = true;
      _error = null;
    });
    try {
      final hasil = await _service.daftar();
      if (!mounted) return;
      setState(() {
        _rencana = hasil;
        _memuat = false;
        _sudahMemuat = true;
      });
    } catch (error) {
      if (!mounted) return;
      setState(() {
        _memuat = false;
        _sudahMemuat = true;
        _error = error is ApiException
            ? error.message
            : 'Daftar rencana belum bisa dimuat.';
      });
    }
  }

  Future<void> _bukaDetail(RencanaTanam rencana) async {
    await Navigator.of(context).push<bool>(
      MaterialPageRoute<bool>(
        builder: (_) =>
            DetailRencanaScreen(rencanaId: rencana.id, service: _service),
      ),
    );
    if (mounted) await _muat();
  }

  @override
  Widget build(BuildContext context) => ModuleScaffold(
    menu: WijiMenu.rencana,
    actions: [
      IconButton(
        tooltip: 'Muat ulang rencana',
        onPressed: _memuat ? null : _muat,
        icon: const Icon(Icons.refresh),
      ),
    ],
    body: _isiHalaman(),
  );

  Widget _isiHalaman() {
    if (_memuat && !_sudahMemuat) {
      return const LoadingView(message: 'Memuat rencana tanam…');
    }
    if (_error != null && _rencana.isEmpty) {
      return ErrorView(message: _error!, onRetry: _muat);
    }
    if (_rencana.isEmpty) {
      return EmptyView(
        icon: Icons.event_note_outlined,
        title: 'Belum ada rencana tanam',
        message: 'Simpan tanaman dari halaman rekomendasi untuk mulai mengatur rencana.',
        action: const Text('Buka tab Rekomendasi untuk memilih tanaman.'),
      );
    }

    final rencanaTampil = _filter == null
        ? _rencana
        : _rencana.where((item) => item.status == _filter).toList();

    return RefreshIndicator(
      onRefresh: _muat,
      child: ListView(
        padding: const EdgeInsets.fromLTRB(20, 0, 20, 24),
        children: [
          Text(
            '${_rencana.length} rencana tanam',
            style: Theme.of(context).textTheme.bodySmall
                ?.copyWith(color: WijiColors.inkSoft),
          ),
          const SizedBox(height: WijiSpacing.sm),
          SingleChildScrollView(
            scrollDirection: Axis.horizontal,
            child: Row(
              children: [
                _filterChip(null, 'Semua'),
                for (final status in StatusRencana.values)
                  _filterChip(status, status.label),
              ],
            ),
          ),
          const SizedBox(height: WijiSpacing.md),
          if (_error != null) ...[
            Text(_error!, style: const TextStyle(color: WijiColors.brick)),
            const SizedBox(height: WijiSpacing.sm),
          ],
          if (rencanaTampil.isEmpty)
            const Padding(
              padding: EdgeInsets.only(top: 36),
              child: EmptyView(
                icon: Icons.filter_list_off,
                title: 'Belum ada rencana di status ini',
                message: 'Pilih status lain untuk melihat rencana tanam.',
              ),
            ),
          for (final rencana in rencanaTampil) ...[
            _kartu(rencana),
            const SizedBox(height: WijiSpacing.sm),
          ],
        ],
      ),
    );
  }

  Widget _filterChip(StatusRencana? status, String label) => Padding(
    padding: const EdgeInsets.only(right: WijiSpacing.xs),
    child: ChoiceChip(
      label: Text(label),
      selected: _filter == status,
      selectedColor: WijiColors.leaf,
      onSelected: (_) => setState(() => _filter = status),
    ),
  );

  Widget _kartu(RencanaTanam item) => Card(
    clipBehavior: Clip.antiAlias,
    child: InkWell(
      onTap: () => _bukaDetail(item),
      child: Padding(
        padding: const EdgeInsets.all(WijiSpacing.md),
        child: Row(
          children: [
            Container(
              width: 48,
              height: 48,
              decoration: BoxDecoration(
                color: item.status == StatusRencana.selesai
                    ? WijiColors.leaf
                    : WijiColors.sand,
                borderRadius: BorderRadius.circular(16),
              ),
              child: Icon(
                Icons.eco_outlined,
                color: item.status == StatusRencana.selesai
                    ? WijiColors.mossDeep
                    : WijiColors.clayDeep,
              ),
            ),
            const SizedBox(width: WijiSpacing.md),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    item.tanaman.nama,
                    style: const TextStyle(fontWeight: FontWeight.w800),
                  ),
                  const SizedBox(height: 2),
                  Text(
                    item.namaLahan,
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                    style: Theme.of(context).textTheme.bodySmall,
                  ),
                  const SizedBox(height: 3),
                  Text(
                    '${item.jumlahBibit == null ? 'Bibit belum diatur' : '${item.jumlahBibit} bibit'}'
                    ' · ${item.luasTanamM2 == null ? 'Luas belum diatur' : '${_formatAngka(item.luasTanamM2!)} m²'}',
                    style: Theme.of(context).textTheme.bodySmall
                        ?.copyWith(color: WijiColors.inkSoft),
                  ),
                ],
              ),
            ),
            const SizedBox(width: WijiSpacing.xs),
            _lencanaStatus(item),
          ],
        ),
      ),
    ),
  );

  Widget _lencanaStatus(RencanaTanam item) {
    final warna = switch (item.status) {
      StatusRencana.direncanakan => (WijiColors.sand, WijiColors.clayDeep),
      StatusRencana.berjalan => (WijiColors.sun, WijiColors.sunDeep),
      StatusRencana.selesai => (WijiColors.leaf, WijiColors.mossDeep),
    };
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 9, vertical: 5),
      decoration: ShapeDecoration(
        color: warna.$1,
        shape: const StadiumBorder(),
      ),
      child: Text(
        item.statusLabel.isEmpty ? item.status.label : item.statusLabel,
        style: TextStyle(
          fontSize: 10,
          fontWeight: FontWeight.w700,
          color: warna.$2,
        ),
      ),
    );
  }

  String _formatAngka(double value) => value == value.roundToDouble()
      ? value.toInt().toString()
      : value.toStringAsFixed(2);
}
