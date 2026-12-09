import 'package:material_ui/material_ui.dart';
import 'package:provider/provider.dart';
import 'package:wiji_mobile/core/api/api_client.dart';
import 'package:wiji_mobile/core/theme/wiji_colors.dart';
import 'package:wiji_mobile/core/theme/wiji_theme.dart';
import 'package:wiji_mobile/features/auth/screens/daftar_screen.dart';
import 'package:wiji_mobile/features/auth/sesi.dart';
import 'package:wiji_mobile/features/auth/widgets/auth_layout.dart';
import 'package:wiji_mobile/features/katalog/screens/katalog_screen.dart';

/// Halaman masuk. Habis berhasil nggak perlu pindah halaman sendiri,
/// `GerbangSesi` otomatis ganti ke beranda.
class MasukScreen extends StatefulWidget {
  const MasukScreen({super.key});

  @override
  State<MasukScreen> createState() => _MasukScreenState();
}

class _MasukScreenState extends State<MasukScreen> {
  final _formKey = GlobalKey<FormState>();
  final _username = TextEditingController();
  final _password = TextEditingController();
  bool _loading = false;
  bool _sembunyikanPassword = true;
  String? _error;

  @override
  void dispose() {
    _username.dispose();
    _password.dispose();
    super.dispose();
  }

  Future<void> _kirim() async {
    if (!_formKey.currentState!.validate()) return;
    final sesi = context.read<Sesi>();
    setState(() {
      _loading = true;
      _error = null;
    });
    try {
      await sesi.masuk(
        username: _username.text.trim(),
        password: _password.text,
      );
    } on ApiException catch (e) {
      if (mounted) setState(() => _error = e.message);
    } finally {
      if (mounted) setState(() => _loading = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    final textTheme = Theme.of(context).textTheme;

    return AuthLayout(
      gambar: 'assets/images/tanah.jpg',
      judul: 'Lanjutkan merawat',
      judulMiring: 'lahanmu.',
      child: Form(
        key: _formKey,
        child: AutofillGroup(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              Text('Masuk', style: WijiFont.display(26)),
              const SizedBox(height: WijiSpacing.lg),
              TextFormField(
                controller: _username,
                decoration: const InputDecoration(labelText: 'Nama pengguna'),
                autofillHints: const [AutofillHints.username],
                textInputAction: TextInputAction.next,
                autocorrect: false,
                validator: (v) => (v == null || v.trim().isEmpty)
                    ? 'Nama pengguna wajib diisi.'
                    : null,
              ),
              const SizedBox(height: WijiSpacing.md),
              TextFormField(
                controller: _password,
                obscureText: _sembunyikanPassword,
                decoration: InputDecoration(
                  labelText: 'Kata sandi',
                  suffixIcon: IconButton(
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
                  ),
                ),
                autofillHints: const [AutofillHints.password],
                textInputAction: TextInputAction.done,
                onFieldSubmitted: (_) => _kirim(),
                validator: (v) =>
                    (v == null || v.isEmpty) ? 'Kata sandi wajib diisi.' : null,
              ),
              if (_error != null) ...[
                const SizedBox(height: WijiSpacing.md),
                PesanErrorForm(_error!),
              ],
              const SizedBox(height: WijiSpacing.lg),
              TombolKirim(label: 'Masuk', loading: _loading, onPressed: _kirim),
              const SizedBox(height: WijiSpacing.md),
              Wrap(
                alignment: WrapAlignment.center,
                crossAxisAlignment: WrapCrossAlignment.center,
                children: [
                  Text(
                    'Belum punya akun?',
                    style: textTheme.bodyMedium?.copyWith(
                      color: WijiColors.inkSoft,
                    ),
                  ),
                  TextButton(
                    onPressed: _loading
                        ? null
                        : () => Navigator.of(context).push(
                            MaterialPageRoute<void>(
                              builder: (_) => const DaftarScreen(),
                            ),
                          ),
                    style: TextButton.styleFrom(
                      foregroundColor: WijiColors.moss,
                    ),
                    child: const Text(
                      'Daftar',
                      style: TextStyle(fontWeight: FontWeight.w700),
                    ),
                  ),
                ],
              ),
              const SizedBox(height: WijiSpacing.sm),
              OutlinedButton.icon(
                onPressed: _loading
                    ? null
                    : () => Navigator.of(context).push(
                        MaterialPageRoute<void>(
                          builder: (_) => const KatalogScreen(),
                        ),
                      ),
                icon: const Icon(Icons.local_florist_outlined),
                label: const Text('Lihat katalog tanpa masuk'),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
