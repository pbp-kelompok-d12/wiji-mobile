import 'package:material_ui/material_ui.dart';
import 'package:wiji_mobile/core/widgets/pilihan_segmen.dart';
import 'package:wiji_mobile/features/home/menu.dart';
import 'package:wiji_mobile/features/home/widgets/module_scaffold.dart';

/// Tab Tanaman punya pemilik: rekomendasi dan rencana (Modul E) plus katalog
/// (Modul D), dipilih lewat segmen di bawah judul.
class TanamanTab extends StatefulWidget {
  const TanamanTab({super.key});

  static const bagian = [
    WijiMenu.rekomendasi,
    WijiMenu.rencana,
    WijiMenu.katalog,
  ];

  @override
  State<TanamanTab> createState() => _TanamanTabState();
}

class _TanamanTabState extends State<TanamanTab> {
  var _aktif = TanamanTab.bagian.first;
  final _pernahDibuka = <WijiMenu>{};

  @override
  Widget build(BuildContext context) {
    _pernahDibuka.add(_aktif);
    return SisipanJudul(
      sisipan: PilihanSegmen<WijiMenu>(
        pilihan: [for (final menu in TanamanTab.bagian) (menu, menu.label)],
        terpilih: _aktif,
        onPilih: (menu) => setState(() => _aktif = menu),
      ),
      child: IndexedStack(
        index: TanamanTab.bagian.indexOf(_aktif),
        children: [
          for (final menu in TanamanTab.bagian)
            TickerMode(
              enabled: menu == _aktif,
              child: ExcludeFocus(
                excluding: menu != _aktif,
                child: _pernahDibuka.contains(menu)
                    ? menu.buildPage()
                    : const SizedBox.shrink(),
              ),
            ),
        ],
      ),
    );
  }
}
