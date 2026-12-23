import 'package:flutter/material.dart';

import 'package:saber/core/app_router.dart';
import 'package:saber/core/theme.dart';
import 'package:saber/models.dart';
import 'package:saber/services/repositories.dart';
import 'package:saber/services/repository_scope.dart';
import 'widgets/admin_login_panel_brand.dart';
import 'widgets/admin_login_panel_form.dart';

/// Layar masuk khusus panel admin web.
///
/// Sesuai desain Stitch "Login Web Admin": panel brand di kiri, form di kanan.
class AdminLoginPage extends StatefulWidget {
  const AdminLoginPage({super.key});

  @override
  State<AdminLoginPage> createState() => _AdminLoginPageState();
}

class _AdminLoginPageState extends State<AdminLoginPage> {
  final TextEditingController _email = TextEditingController();
  final TextEditingController _sandi = TextEditingController();

  bool _sandiTerlihat = false;
  bool _ingat = true;
  bool _mengirim = false;
  String? _galat;

  @override
  void dispose() {
    _email.dispose();
    _sandi.dispose();
    super.dispose();
  }

  Future<void> _masuk() async {
    final String email = _email.text.trim();
    if (email.isEmpty || _sandi.text.isEmpty) {
      setState(() => _galat = 'Email dan kata sandi wajib diisi');
      return;
    }
    setState(() {
      _mengirim = true;
      _galat = null;
    });
    try {
      final Profile profil =
          await SaberScope.of(context).masuk(email: email, sandi: _sandi.text);
      if (!mounted) return;
      if (profil.role != UserRole.admin) {
        await SaberScope.of(context).keluar();
        if (!mounted) return;
        setState(() {
          _galat = 'Akun ini bukan admin. Masuk lewat aplikasi SaBer.';
          _mengirim = false;
        });
        return;
      }
      Navigator.of(context).pushReplacementNamed(SaberRoutes.admin);
    } on AuthException catch (e) {
      if (mounted) setState(() => _galat = e.pesan);
    } catch (_) {
      if (mounted) setState(() => _galat = 'Gagal masuk. Coba lagi.');
    } finally {
      if (mounted) setState(() => _mengirim = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: SaberColors.surface,
      body: Row(
        children: [
          const Expanded(flex: 5, child: LoginPanelBrand()),
          Expanded(flex: 4, child: LoginPanelForm(
            email: _email,
            sandi: _sandi,
            sandiTerlihat: _sandiTerlihat,
            ingat: _ingat,
            galat: _galat,
            mengirim: _mengirim,
            onToggleSandi: () =>
                setState(() => _sandiTerlihat = !_sandiTerlihat),
            onIngat: (bool v) => setState(() => _ingat = v),
            onMasuk: _masuk,
          )),
        ],
      ),
    );
  }
}
