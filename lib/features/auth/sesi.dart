import 'package:material_ui/material_ui.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:wiji_mobile/core/api/api_client.dart';
import 'package:wiji_mobile/features/auth/models/akun.dart';

enum StatusSesi {
  /// Baru dibuka, lagi ngecek token yang kesimpen. Layar pembuka tampil.
  ngecek,

  /// Ada token kesimpen tapi server nggak bisa dihubungi. Layar pembuka nampilin tombol coba lagi.
  gagal,
  belumMasuk,
  sudahMasuk,
}

/// Nyimpen siapa yang lagi login. Dipasang di atas `MaterialApp` pakai Provider
/// (kayak Tutorial 09), jadi halaman mana pun bisa baca `context.watch<Sesi>()`.
///
/// Token disimpen di HP (shared_preferences), jadi habis aplikasi ditutup
/// nggak perlu masuk lagi.
class Sesi extends ChangeNotifier {
  Sesi({ApiClient? api, this.jedaPembuka = const Duration(milliseconds: 900)})
    : _api = api ?? ApiClient.instance;

  static const _kunciToken = 'wiji_token';

  final ApiClient _api;

  /// Lama minimal layar pembuka tampil, biar nggak cuma kedip sekejap.
  final Duration jedaPembuka;

  StatusSesi _status = StatusSesi.ngecek;
  Akun? _akun;
  String? _pesanGagal;

  /// Client API yang udah bawa token login. Halaman lain ambil dari sini
  /// (`context.read<Sesi>().api`), jadi pas test gampang diganti server palsu.
  ApiClient get api => _api;

  StatusSesi get status => _status;
  Akun? get akun => _akun;
  String? get pesanGagal => _pesanGagal;

  /// Dipanggil pas aplikasi dibuka: kalau ada token kesimpen, cek ke server masih berlaku nggak.
  Future<void> pulihkan() async {
    _ganti(StatusSesi.ngecek);
    await Future.wait([_cekTokenTersimpan(), Future.delayed(jedaPembuka)]);
    notifyListeners();
  }

  Future<void> _cekTokenTersimpan() async {
    final prefs = await SharedPreferences.getInstance();
    final token = prefs.getString(_kunciToken);
    if (token == null) {
      _status = StatusSesi.belumMasuk;
      return;
    }

    _api.token = token;
    try {
      final data = await _api.get('auth/me/');
      _akun = Akun.fromJson(Map<String, dynamic>.from(data as Map));
      _status = StatusSesi.sudahMasuk;
    } on ApiException catch (e) {
      if (e.statusCode == 401 || e.statusCode == 403) {
        // Token udah nggak berlaku (misalnya udah keluar di HP lain), jadi masuk lagi aja.
        await _buangToken();
        _status = StatusSesi.belumMasuk;
      } else {
        // Offline atau server lagi down. Token-nya jangan dibuang, nanti dicoba lagi.
        _pesanGagal = e.message;
        _status = StatusSesi.gagal;
      }
    }
  }

  Future<void> masuk({
    required String username,
    required String password,
  }) async {
    final data = await _api.post(
      'auth/login/',
      body: {'username': username, 'password': password},
    );
    await _simpan(data);
  }

  /// Daftar akun pemilik lahan. Habis berhasil langsung dianggap udah masuk.
  Future<void> daftar({
    required String nama,
    required String username,
    required String email,
    required String password,
    required String ulangiPassword,
  }) async {
    final data = await _api.post(
      'auth/register/',
      body: {
        'first_name': nama,
        'username': username,
        'email': email,
        'password1': password,
        'password2': ulangiPassword,
      },
    );
    await _simpan(data);
  }

  Future<void> keluar() async {
    try {
      await _api.post('auth/logout/');
    } on ApiException {
      // Gagal ngabarin server (misalnya offline) nggak apa-apa, token di HP tetap dibuang.
    }
    await _buangToken();
    _akun = null;
    _ganti(StatusSesi.belumMasuk);
  }

  Future<void> _simpan(dynamic data) async {
    final json = Map<String, dynamic>.from(data as Map);
    final token = json['token'] as String;
    _api.token = token;
    _akun = Akun.fromJson(Map<String, dynamic>.from(json['akun'] as Map));
    final prefs = await SharedPreferences.getInstance();
    await prefs.setString(_kunciToken, token);
    _ganti(StatusSesi.sudahMasuk);
  }

  Future<void> _buangToken() async {
    _api.token = null;
    final prefs = await SharedPreferences.getInstance();
    await prefs.remove(_kunciToken);
  }

  void _ganti(StatusSesi status) {
    _status = status;
    _pesanGagal = null;
    notifyListeners();
  }
}
