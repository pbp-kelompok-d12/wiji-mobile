import 'package:material_ui/material_ui.dart';
import 'package:provider/provider.dart';
import 'package:wiji_mobile/core/api/api_client.dart';
import 'package:wiji_mobile/core/theme/wiji_theme.dart';
import 'package:wiji_mobile/features/auth/sesi.dart';
import 'package:wiji_mobile/features/auth/widgets/auth_layout.dart';

/// Daftar akun pemilik lahan. Aturannya (password, email dobel, dst) dicek
/// server pakai aturan yang sama kayak web, pesannya ditampilin di bawah kolomnya.
class DaftarScreen extends StatefulWidget {
  const DaftarScreen({super.key});

  @override
  State<DaftarScreen> createState() => _DaftarScreenState();
}

class _DaftarScreenState extends State<DaftarScreen> {
  final _formKey = GlobalKey<FormState>();
  final _nama = TextEditingController();
  final _username = TextEditingController();
  final _email = TextEditingController();
  final _password = TextEditingController();
  final _ulangi = TextEditingController();
  bool _loading = false;
  bool _sembunyikanPassword = true;

  /// Pesan dari server per field (nama field-nya sama kayak di API).
  Map<String, String> _errorServer = {};
  String? _errorUmum;

  static const _fieldServer = [
    'first_name',
    'username',
    'email',
    'password1',
    'password2',
  ];

  @override
  void dispose() {
    for (final c in [_nama, _username, _email, _password, _ulangi]) {
      c.dispose();
    }
    super.dispose();
  }

  Future<void> _kirim() async {
    if (!_formKey.currentState!.validate()) return;
    final sesi = context.read<Sesi>();
    final navigator = Navigator.of(context);
    setState(() {
      _loading = true;
      _errorServer = {};
      _errorUmum = null;
    });
    try {
      await sesi.daftar(
        nama: _nama.text.trim(),
        username: _username.text.trim(),
        email: _email.text.trim(),
        password: _password.text,
        ulangiPassword: _ulangi.text,
      );
      // Halaman paling bawah udah jadi beranda, tinggal tutup halaman ini.
      navigator.popUntil((route) => route.isFirst);
    } on ApiException catch (e) {
      if (!mounted) return;
      final perField = {
        for (final field in _fieldServer)
          if (e.pesanField(field) != null) field: e.pesanField(field)!,
      };
      setState(() {
        _errorServer = perField;
        // Error yang nggak nempel ke kolom mana pun (misalnya offline) ditaruh di atas tombol.
        _errorUmum = perField.isEmpty ? e.message : null;
      });
    } finally {
      if (mounted) setState(() => _loading = false);
    }
  }

  Widget _kolom({
    required TextEditingController controller,
    required String label,
    required String fieldServer,
    String? helper,
    TextInputType? keyboardType,
    Iterable<String>? autofillHints,
    bool password = false,
    String? Function(String)? validasiTambahan,
  }) {
    return Padding(
      padding: const EdgeInsets.only(bottom: WijiSpacing.md),
      child: TextFormField(
        controller: controller,
        keyboardType: keyboardType,
        autofillHints: autofillHints,
        obscureText: password && _sembunyikanPassword,
        autocorrect: !password,
        textInputAction: TextInputAction.next,
        forceErrorText: _errorServer[fieldServer],
        // Pesan dari server ilang begitu kolomnya diubah.
        onChanged: (_) {
          if (_errorServer.containsKey(fieldServer)) {
            setState(
              () => _errorServer = {..._errorServer}..remove(fieldServer),
            );
          }
        },
        decoration: InputDecoration(
          labelText: label,
          helperText: helper,
          helperMaxLines: 2,
          errorMaxLines: 3,
          suffixIcon: password
              ? IconButton(
                  tooltip: _sembunyikanPassword
                      ? 'Tampilkan kata sandi'
                      : 'Sembunyikan kata sandi',
                  onPressed: () => setState(
                    () => _sembunyikanPassword = !_sembunyikanPassword,
                  ),
                  icon: Icon(
                    _sembunyikanPassword
                        ? Icons.visibility_outlined
                        : Icons.visibility_off_outlined,
                  ),
                )
              : null,
        ),
        validator: (v) {
          final isi = password ? (v ?? '') : (v ?? '').trim();
          if (isi.isEmpty) return '$label wajib diisi.';
          return validasiTambahan?.call(isi);
        },
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return AuthLayout(
      gambar: 'assets/images/tunas.jpg',
      judul: 'Mulai dari',
      judulMiring: 'satu lahan.',
      tinggiFoto: 240,
      child: Form(
        key: _formKey,
        child: AutofillGroup(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              _kolom(
                controller: _nama,
                label: 'Nama lengkap',
                fieldServer: 'first_name',
                autofillHints: const [AutofillHints.name],
              ),
              _kolom(
                controller: _username,
                label: 'Nama pengguna',
                fieldServer: 'username',
                autofillHints: const [AutofillHints.newUsername],
              ),
              _kolom(
                controller: _email,
                label: 'Email',
                fieldServer: 'email',
                keyboardType: TextInputType.emailAddress,
                autofillHints: const [AutofillHints.email],
                validasiTambahan: (v) =>
                    v.contains('@') ? null : 'Format email belum bener.',
              ),
              _kolom(
                controller: _password,
                label: 'Kata sandi',
                fieldServer: 'password1',
                helper: 'Minimal 8 karakter, campuran huruf dan angka.',
                autofillHints: const [AutofillHints.newPassword],
                password: true,
              ),
              _kolom(
                controller: _ulangi,
                label: 'Ulangi kata sandi',
                fieldServer: 'password2',
                autofillHints: const [AutofillHints.newPassword],
                password: true,
                validasiTambahan: (v) =>
                    v == _password.text ? null : 'Kata sandi tidak sama.',
              ),
              if (_errorUmum != null) ...[
                PesanErrorForm(_errorUmum!),
                const SizedBox(height: WijiSpacing.md),
              ],
              const SizedBox(height: WijiSpacing.sm),
              TombolKirim(
                label: 'Daftar sebagai pemilik lahan',
                loading: _loading,
                onPressed: _kirim,
              ),
            ],
          ),
        ),
      ),
    );
  }
}
