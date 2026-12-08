typedef JsonMap = Map<String, dynamic>;

int _requiredInt(Object? value, String field) {
  final result = value is int ? value : int.tryParse(value?.toString() ?? '');
  if (result == null) throw FormatException('Field $field tidak valid.');
  return result;
}

String _text(Object? value, [String fallback = '']) =>
    value == null ? fallback : value.toString();

double? _double(Object? value) =>
    value == null ? null : double.tryParse(value.toString());

DateTime? _date(Object? value) =>
    value == null ? null : DateTime.tryParse(value.toString());

JsonMap _map(Object? value) =>
    value is Map ? Map<String, dynamic>.from(value) : <String, dynamic>{};

List<String> _strings(Object? value) => [
  if (value is List)
    for (final item in value)
      if (item != null) item.toString(),
];

enum StatusRencana {
  direncanakan('direncanakan', 'Rencana'),
  berjalan('berjalan', 'Berjalan'),
  selesai('selesai', 'Selesai');

  const StatusRencana(this.nilaiApi, this.label);

  final String nilaiApi;
  final String label;

  static StatusRencana dariApi(Object? value) => switch (value) {
    'berjalan' => StatusRencana.berjalan,
    'selesai' => StatusRencana.selesai,
    _ => StatusRencana.direncanakan,
  };
}

class TanamanRekomendasi {
  const TanamanRekomendasi({
    required this.id,
    required this.nama,
    this.namaLatin = '',
    this.fungsi = '',
    this.deskripsi = '',
    this.kondisiPertumbuhan = '',
    this.kontaminanDitangani = '',
    this.risikoPenggunaan = '',
    this.sumberPenelitian = '',
  });

  final int id;
  final String nama;
  final String namaLatin;
  final String fungsi;
  final String deskripsi;
  final String kondisiPertumbuhan;
  final String kontaminanDitangani;
  final String risikoPenggunaan;
  final String sumberPenelitian;

  factory TanamanRekomendasi.fromJson(JsonMap json) => TanamanRekomendasi(
    id: _requiredInt(json['id'], 'tanaman.id'),
    nama: _text(json['nama'], 'Tanaman'),
    namaLatin: _text(json['nama_latin'] ?? json['nama_ilmiah']),
    fungsi: _text(json['fungsi']),
    deskripsi: _text(json['deskripsi']),
    kondisiPertumbuhan: _text(
      json['kondisi_pertumbuhan'] ?? json['kondisi_tumbuh'],
    ),
    kontaminanDitangani: _text(json['kontaminan_ditangani']),
    risikoPenggunaan: _text(json['risiko_penggunaan'] ?? json['risiko']),
    sumberPenelitian: _text(json['sumber_penelitian']),
  );
}

class KandidatRekomendasi {
  const KandidatRekomendasi({
    required this.tanaman,
    required this.skor,
    required this.alasan,
    required this.kelengkapanData,
    this.dataLingkungan = const {},
  });

  final TanamanRekomendasi tanaman;
  final int skor;
  final List<String> alasan;
  final int kelengkapanData;
  final JsonMap dataLingkungan;

  factory KandidatRekomendasi.fromJson(JsonMap json) => KandidatRekomendasi(
    tanaman: TanamanRekomendasi.fromJson(_map(json['tanaman'])),
    skor: _requiredInt(json['skor'], 'skor'),
    alasan: _strings(json['alasan']),
    kelengkapanData: _requiredInt(json['kelengkapan_data'], 'kelengkapan_data'),
    dataLingkungan: _map(json['data_lingkungan']),
  );
}

class TanamanDiblokir {
  const TanamanDiblokir({required this.tanaman, required this.alasan});

  final TanamanRekomendasi tanaman;
  final String alasan;

  factory TanamanDiblokir.fromJson(JsonMap json) => TanamanDiblokir(
    tanaman: TanamanRekomendasi.fromJson(_map(json['tanaman'])),
    alasan: _text(json['alasan']),
  );
}

class HasilRekomendasi {
  const HasilRekomendasi({
    required this.lahanId,
    required this.namaLahan,
    required this.luasLahanM2,
    required this.hasilId,
    required this.tanggalPemeriksaan,
    required this.tujuanId,
    required this.namaTujuan,
    required this.kandidat,
    required this.diblokir,
    required this.kelengkapanData,
    required this.risikoTinggi,
    required this.temuanRisiko,
    required this.dataLingkungan,
  });

  final String lahanId;
  final String namaLahan;
  final double? luasLahanM2;
  final int hasilId;
  final DateTime? tanggalPemeriksaan;
  final int tujuanId;
  final String namaTujuan;
  final List<KandidatRekomendasi> kandidat;
  final List<TanamanDiblokir> diblokir;
  final int kelengkapanData;
  final bool risikoTinggi;
  final JsonMap? temuanRisiko;
  final JsonMap dataLingkungan;

  String get ringkasanRisiko =>
      _text(temuanRisiko?['temuan'], 'Data kontaminan perlu ditinjau.');

  String get alasanRisiko => _text(
    temuanRisiko?['alasan'],
    'Minta penilaian pihak kompeten sebelum menanam.',
  );

  String get sumberRisiko => _text(temuanRisiko?['sumber']);

  factory HasilRekomendasi.fromJson(JsonMap json) {
    final lahan = _map(json['lahan']);
    final hasil = _map(json['hasil']);
    final tujuan = _map(json['tujuan']);
    final risk = json['temuan_risiko'];
    final candidates = json['rekomendasi'];
    final blocked = json['diblokir'];
    return HasilRekomendasi(
      lahanId: _text(lahan['id']),
      namaLahan: _text(lahan['nama'], 'Lahan'),
      luasLahanM2: _double(lahan['luas_m2']),
      hasilId: _requiredInt(hasil['id'], 'hasil.id'),
      tanggalPemeriksaan: _date(hasil['tanggal_pemeriksaan']),
      tujuanId: _requiredInt(tujuan['id'], 'tujuan.id'),
      namaTujuan: _text(tujuan['nama'], 'Tujuan pengelolaan'),
      kandidat: candidates is List
          ? candidates
                .map((item) => KandidatRekomendasi.fromJson(_map(item)))
                .toList()
          : const [],
      diblokir: blocked is List
          ? blocked.map((item) => TanamanDiblokir.fromJson(_map(item))).toList()
          : const [],
      kelengkapanData: _requiredInt(
        json['kelengkapan_data'],
        'kelengkapan_data',
      ),
      risikoTinggi: json['risiko_tinggi'] == true,
      temuanRisiko: risk is Map ? JsonMap.from(risk) : null,
      dataLingkungan: _map(json['data_lingkungan']),
    );
  }
}

class RencanaTanam {
  const RencanaTanam({
    required this.id,
    required this.lahanId,
    required this.namaLahan,
    required this.luasLahanM2,
    required this.rekomendasiId,
    required this.tanaman,
    required this.namaTujuan,
    required this.skor,
    required this.alasan,
    required this.kelengkapanData,
    required this.luasTanamM2,
    required this.jumlahBibit,
    required this.tanggalTanam,
    required this.catatan,
    required this.status,
    required this.statusLabel,
    this.hasilId,
    this.tanggalPemeriksaan,
    this.inputSnapshot = const {},
  });

  final int id;
  final String lahanId;
  final String namaLahan;
  final double? luasLahanM2;
  final int rekomendasiId;
  final TanamanRekomendasi tanaman;
  final String namaTujuan;
  final int skor;
  final List<String> alasan;
  final int kelengkapanData;
  final double? luasTanamM2;
  final int? jumlahBibit;
  final DateTime? tanggalTanam;
  final String catatan;
  final StatusRencana status;
  final String statusLabel;
  final int? hasilId;
  final DateTime? tanggalPemeriksaan;
  final JsonMap inputSnapshot;

  factory RencanaTanam.fromJson(JsonMap json) {
    final lahan = _map(json['lahan']);
    final rekomendasi = _map(json['rekomendasi']);
    final tanaman = _map(rekomendasi['tanaman']);
    final tujuan = _map(rekomendasi['tujuan']);
    final hasil = _map(rekomendasi['hasil_pemeriksaan']);
    return RencanaTanam(
      id: _requiredInt(json['id'], 'rencana.id'),
      lahanId: _text(lahan['id']),
      namaLahan: _text(lahan['nama'], 'Lahan'),
      luasLahanM2: _double(lahan['luas_m2']),
      rekomendasiId: _requiredInt(rekomendasi['id'], 'rekomendasi.id'),
      tanaman: TanamanRekomendasi.fromJson(tanaman),
      namaTujuan: _text(tujuan['nama'], 'Tujuan pengelolaan'),
      skor: _requiredInt(rekomendasi['skor'], 'rekomendasi.skor'),
      alasan: _strings(rekomendasi['alasan']),
      kelengkapanData: _requiredInt(
        rekomendasi['kelengkapan_data'],
        'rekomendasi.kelengkapan_data',
      ),
      luasTanamM2: _double(json['luas_tanam_m2']),
      jumlahBibit: json['jumlah_bibit'] == null
          ? null
          : _requiredInt(json['jumlah_bibit'], 'jumlah_bibit'),
      tanggalTanam: _date(json['tanggal_tanam']),
      catatan: _text(json['catatan']),
      status: StatusRencana.dariApi(json['status']),
      statusLabel: _text(json['status_label']),
      hasilId: hasil['id'] == null
          ? null
          : _requiredInt(hasil['id'], 'hasil.id'),
      tanggalPemeriksaan: _date(hasil['tanggal_pemeriksaan']),
      inputSnapshot: _map(rekomendasi['input_snapshot']),
    );
  }
}
