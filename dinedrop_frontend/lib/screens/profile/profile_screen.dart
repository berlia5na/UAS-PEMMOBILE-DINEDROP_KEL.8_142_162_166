import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../../core/theme/app_theme.dart';
import '../../providers/auth_provider.dart';
import '../auth/login_screen.dart';

class ProfileScreen extends StatelessWidget {
  const ProfileScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final auth = context.watch<AuthProvider>();
    final customer = auth.customer;

    return Scaffold(
      backgroundColor: AppTheme.bgDark,
      appBar: AppBar(
        title: const Text('Profil'),
        backgroundColor: AppTheme.bgDeep,
      ),
      body: SingleChildScrollView(
        padding: const EdgeInsets.all(20),
        child: Column(
          children: [
            // ── Avatar ───────────────────────────────────────────────
            const SizedBox(height: 10),
            Center(
              child: Stack(
                children: [
                  Container(
                    width: 96,
                    height: 96,
                    decoration: BoxDecoration(
                      shape: BoxShape.circle,
                      gradient: AppTheme.primaryGradient,
                      boxShadow: [
                        BoxShadow(
                          color: AppTheme.maroon.withOpacity(0.4),
                          blurRadius: 20,
                          spreadRadius: 2,
                        ),
                      ],
                    ),
                    child: Center(
                      child: Text(
                        _initials(customer?.nama ?? 'DineDrop'),
                        style: const TextStyle(
                          fontSize: 32,
                          fontWeight: FontWeight.w800,
                          color: Colors.white,
                        ),
                      ),
                    ),
                  ),
                ],
              ),
            ),
            const SizedBox(height: 16),
            Text(
              customer?.nama ?? '-',
              style: AppTheme.h2,
            ),
            Text(customer?.email ?? '-', style: AppTheme.bodyMuted),
            const SizedBox(height: 6),
            StatusBadge(status: customer?.status ?? 'aktif'),

            const SizedBox(height: 28),

            // ── Info Card ─────────────────────────────────────────────
            Container(
              decoration: AppTheme.cardDecoration(),
              child: Column(
                children: [
                  _infoTile(Icons.person_rounded, 'Nama Lengkap', customer?.nama ?? '-'),
                  Divider(height: 1, color: AppTheme.divider),
                  _infoTile(Icons.email_rounded, 'Email', customer?.email ?? '-'),
                  Divider(height: 1, color: AppTheme.divider),
                  _infoTile(Icons.phone_rounded, 'No. HP', customer?.noHp ?? 'Belum diisi'),
                  Divider(height: 1, color: AppTheme.divider),
                  _infoTile(
                    Icons.wc_rounded,
                    'Gender',
                    customer?.gender == 'L'
                        ? 'Laki-laki'
                        : customer?.gender == 'P'
                            ? 'Perempuan'
                            : 'Belum diisi',
                  ),
                  Divider(height: 1, color: AppTheme.divider),
                  _infoTile(
                    Icons.cake_rounded,
                    'Tanggal Lahir',
                    customer?.tanggalLahir ?? 'Belum diisi',
                  ),
                ],
              ),
            ),

            const SizedBox(height: 20),

            // ── App Info ──────────────────────────────────────────────
            Container(
              decoration: AppTheme.cardDecoration(),
              child: Column(
                children: [
                  _infoTile(Icons.info_outline_rounded, 'Versi Aplikasi', '1.0.0'),
                  Divider(height: 1, color: AppTheme.divider),
                  _infoTile(Icons.restaurant_rounded, 'DineDrop', 'Reserve Your Perfect Dining'),
                ],
              ),
            ),

            const SizedBox(height: 28),

            // ── Logout ────────────────────────────────────────────────
            SizedBox(
              width: double.infinity,
              child: OutlinedButton.icon(
                onPressed: () => _confirmLogout(context, auth),
                icon: const Icon(Icons.logout_rounded, color: AppTheme.danger),
                label: Text(
                  'Keluar',
                  style: AppTheme.buttonText.copyWith(color: AppTheme.danger),
                ),
                style: OutlinedButton.styleFrom(
                  padding: const EdgeInsets.symmetric(vertical: 14),
                  side: BorderSide(color: AppTheme.danger.withOpacity(0.5)),
                  shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
                ),
              ),
            ),

            const SizedBox(height: 40),
          ],
        ),
      ),
    );
  }

  Widget _infoTile(IconData icon, String label, String value) => Padding(
    padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 14),
    child: Row(
      children: [
        Icon(icon, size: 20, color: AppTheme.goldDim),
        const SizedBox(width: 14),
        Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(label, style: AppTheme.caption),
            Text(value, style: AppTheme.body.copyWith(fontWeight: FontWeight.w500)),
          ],
        ),
      ],
    ),
  );

  String _initials(String name) {
    final parts = name.trim().split(' ');
    if (parts.length >= 2) return '${parts[0][0]}${parts[1][0]}'.toUpperCase();
    if (parts.isNotEmpty && parts[0].isNotEmpty) return parts[0][0].toUpperCase();
    return 'D';
  }

  void _confirmLogout(BuildContext context, AuthProvider auth) {
    showDialog(
      context: context,
      builder: (_) => AlertDialog(
        title: const Text('Keluar?'),
        content: Text('Kamu yakin ingin keluar dari akun ini?', style: AppTheme.bodyMuted),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context),
            child: Text('Batal', style: TextStyle(color: Colors.white60)),
          ),
          TextButton(
            onPressed: () async {
              Navigator.pop(context);
              await auth.logout();
              if (context.mounted) {
                Navigator.of(context).pushAndRemoveUntil(
                  MaterialPageRoute(builder: (_) => const LoginScreen()),
                  (_) => false,
                );
              }
            },
            child: Text('Keluar', style: TextStyle(color: AppTheme.danger)),
          ),
        ],
      ),
    );
  }
}
