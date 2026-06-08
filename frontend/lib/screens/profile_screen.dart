// lib/screens/profile_screen.dart

import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:provider/provider.dart';

import '../providers/auth_provider.dart';
import '../services/api_service.dart';
import 'login_screen.dart';

class ProfileScreen extends StatelessWidget {
  const ProfileScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final auth   = context.watch<AuthProvider>();
    final colors = Theme.of(context).colorScheme;
    final token  = ApiService.token ?? '-';

    return Scaffold(
      appBar: AppBar(title: const Text('PROFIL')),
      body: SingleChildScrollView(
        padding: const EdgeInsets.all(20),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [

            // ── Avatar & Info ──────────────────────────
            Center(
              child: Column(
                children: [
                  Container(
                    width : 90,
                    height: 90,
                    decoration: BoxDecoration(
                      shape   : BoxShape.circle,
                      gradient: RadialGradient(
                        colors: [
                          colors.primary,
                          colors.primary.withOpacity(0.2),
                        ],
                      ),
                      boxShadow: [
                        BoxShadow(
                          color     : colors.primary.withOpacity(0.4),
                          blurRadius: 20,
                        ),
                      ],
                    ),
                    child: Center(
                      child: Text(
                        (auth.user?.username ?? 'U')[0].toUpperCase(),
                        style: const TextStyle(
                          color     : Colors.white,
                          fontSize  : 36,
                          fontWeight: FontWeight.w700,
                        ),
                      ),
                    ),
                  ),
                  const SizedBox(height: 12),
                  Text(
                    auth.user?.username ?? '-',
                    style: Theme.of(context).textTheme.titleLarge,
                  ),
                  const SizedBox(height: 4),
                  Container(
                    padding: const EdgeInsets.symmetric(
                        horizontal: 12, vertical: 4),
                    decoration: BoxDecoration(
                      color       : auth.isAdmin
                          ? const Color(0xFFFFD166).withOpacity(0.15)
                          : colors.primary.withOpacity(0.15),
                      borderRadius: BorderRadius.circular(20),
                      border: Border.all(
                        color: auth.isAdmin
                            ? const Color(0xFFFFD166)
                            : colors.primary,
                      ),
                    ),
                    child: Text(
                      auth.isAdmin ? '👑 ADMIN' : '🚀 USER',
                      style: TextStyle(
                        color: auth.isAdmin
                            ? const Color(0xFFFFD166)
                            : colors.primary,
                        fontWeight: FontWeight.w700,
                        fontSize  : 12,
                      ),
                    ),
                  ),
                ],
              ),
            ),
            const SizedBox(height: 28),

            // ── Info Card ──────────────────────────────
            _SectionLabel('INFORMASI AKUN'),
            const SizedBox(height: 8),
            _InfoCard(children: [
              _InfoRow(
                icon : Icons.person_outline,
                label: 'Username',
                value: auth.user?.username ?? '-',
              ),
              const Divider(color: Color(0xFF1E2440)),
              _InfoRow(
                icon : Icons.email_outlined,
                label: 'Email',
                value: auth.user?.email ?? '-',
              ),
              const Divider(color: Color(0xFF1E2440)),
              _InfoRow(
                icon : Icons.shield_outlined,
                label: 'Role',
                value: auth.user?.role.toUpperCase() ?? '-',
              ),
            ]),
            const SizedBox(height: 20),

            // ── Bearer Token Card ──────────────────────
            _SectionLabel('BEARER TOKEN'),
            const SizedBox(height: 4),
            Text(
              'Token ini digunakan untuk autentikasi setiap request ke API.',
              style: const TextStyle(
                color  : Color(0xFF7880A8),
                fontSize: 12,
              ),
            ),
            const SizedBox(height: 8),
            Container(
              width      : double.infinity,
              padding    : const EdgeInsets.all(16),
              decoration : BoxDecoration(
                color       : const Color(0xFF0D1230),
                borderRadius: BorderRadius.circular(12),
                border      : Border.all(color: colors.primary.withOpacity(0.4)),
                boxShadow   : [
                  BoxShadow(
                    color     : colors.primary.withOpacity(0.1),
                    blurRadius: 12,
                  ),
                ],
              ),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Row(
                    children: [
                      Icon(Icons.key_rounded,
                          color: colors.secondary, size: 18),
                      const SizedBox(width: 8),
                      Text(
                        'Access Token',
                        style: TextStyle(
                          color      : colors.secondary,
                          fontSize   : 11,
                          letterSpacing: 1.5,
                          fontWeight : FontWeight.w700,
                        ),
                      ),
                      const Spacer(),
                      // Tombol copy
                      GestureDetector(
                        onTap: () {
                          Clipboard.setData(ClipboardData(text: token));
                          ScaffoldMessenger.of(context).showSnackBar(
                            const SnackBar(
                              content        : Text('✅ Token disalin!'),
                              backgroundColor: Color(0xFF2ECC71),
                              duration       : Duration(seconds: 2),
                            ),
                          );
                        },
                        child: Container(
                          padding: const EdgeInsets.symmetric(
                              horizontal: 10, vertical: 4),
                          decoration: BoxDecoration(
                            color       : colors.primary.withOpacity(0.15),
                            borderRadius: BorderRadius.circular(6),
                            border      : Border.all(
                                color: colors.primary.withOpacity(0.4)),
                          ),
                          child: Row(
                            children: [
                              Icon(Icons.copy_rounded,
                                  color: colors.primary, size: 12),
                              const SizedBox(width: 4),
                              Text(
                                'Copy',
                                style: TextStyle(
                                  color   : colors.primary,
                                  fontSize: 11,
                                  fontWeight: FontWeight.w600,
                                ),
                              ),
                            ],
                          ),
                        ),
                      ),
                    ],
                  ),
                  const SizedBox(height: 12),

                  // Token value
                  Container(
                    width  : double.infinity,
                    padding: const EdgeInsets.all(12),
                    decoration: BoxDecoration(
                      color       : const Color(0xFF141829),
                      borderRadius: BorderRadius.circular(8),
                      border      : Border.all(color: const Color(0xFF2D3561)),
                    ),
                    child: Text(
                      token,
                      style: TextStyle(
                        color      : colors.tertiary,
                        fontSize   : 13,
                        fontFamily : 'monospace',
                        fontWeight : FontWeight.w600,
                        letterSpacing: 1,
                      ),
                    ),
                  ),
                  const SizedBox(height: 8),

                  // Info panjang token
                  Row(
                    children: [
                      Icon(Icons.info_outline,
                          color: const Color(0xFF4A5078), size: 12),
                      const SizedBox(width: 4),
                      Text(
                        'Panjang: ${token.length} karakter | Alphanumeric',
                        style: const TextStyle(
                          color  : Color(0xFF4A5078),
                          fontSize: 11,
                        ),
                      ),
                    ],
                  ),
                ],
              ),
            ),
            const SizedBox(height: 20),

            // ── Cara Penggunaan Token ──────────────────
            _SectionLabel('CARA PENGGUNAAN TOKEN'),
            const SizedBox(height: 8),
            Container(
              width      : double.infinity,
              padding    : const EdgeInsets.all(14),
              decoration : BoxDecoration(
                color       : const Color(0xFF0D1230),
                borderRadius: BorderRadius.circular(12),
                border      : Border.all(color: const Color(0xFF2D3561)),
              ),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    'Header untuk setiap request:',
                    style: const TextStyle(
                      color    : Color(0xFF7880A8),
                      fontSize : 12,
                    ),
                  ),
                  const SizedBox(height: 8),
                  Container(
                    padding: const EdgeInsets.all(10),
                    decoration: BoxDecoration(
                      color       : const Color(0xFF141829),
                      borderRadius: BorderRadius.circular(6),
                    ),
                    child: Text(
                      'Authorization: Bearer $token',
                      style: const TextStyle(
                        color    : Color(0xFF2ECC71),
                        fontSize : 11,
                        fontFamily: 'monospace',
                      ),
                    ),
                  ),
                ],
              ),
            ),
            const SizedBox(height: 28),

            // ── Tombol Logout ──────────────────────────
            SizedBox(
              width: double.infinity,
              child: OutlinedButton.icon(
                onPressed: () async {
                  await context.read<AuthProvider>().logout();
                  if (!context.mounted) return;
                  Navigator.of(context).pushAndRemoveUntil(
                    MaterialPageRoute(
                        builder: (_) => const LoginScreen()),
                    (_) => false,
                  );
                },
                style: OutlinedButton.styleFrom(
                  padding        : const EdgeInsets.symmetric(vertical: 14),
                  foregroundColor: const Color(0xFFFF6B6B),
                  side           : const BorderSide(color: Color(0xFFFF6B6B)),
                  shape          : RoundedRectangleBorder(
                    borderRadius: BorderRadius.circular(8),
                  ),
                ),
                icon : const Icon(Icons.logout_rounded),
                label: const Text(
                  'LOGOUT',
                  style: TextStyle(fontWeight: FontWeight.w700),
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}

// ── Widgets helper ────────────────────────────────────────────

class _SectionLabel extends StatelessWidget {
  final String text;
  const _SectionLabel(this.text);

  @override
  Widget build(BuildContext context) => Text(
        text,
        style: TextStyle(
          color        : Theme.of(context).colorScheme.secondary,
          fontSize     : 11,
          letterSpacing: 2,
          fontWeight   : FontWeight.w700,
        ),
      );
}

class _InfoCard extends StatelessWidget {
  final List<Widget> children;
  const _InfoCard({required this.children});

  @override
  Widget build(BuildContext context) => Container(
        decoration: BoxDecoration(
          color       : const Color(0xFF141829),
          borderRadius: BorderRadius.circular(12),
          border      : Border.all(color: const Color(0xFF1E2440)),
        ),
        child: Padding(
          padding : const EdgeInsets.all(4),
          child   : Column(children: children),
        ),
      );
}

class _InfoRow extends StatelessWidget {
  final IconData icon;
  final String   label;
  final String   value;
  const _InfoRow(
      {required this.icon, required this.label, required this.value});

  @override
  Widget build(BuildContext context) => Padding(
        padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 12),
        child: Row(
          children: [
            Icon(icon, color: const Color(0xFF4A5078), size: 18),
            const SizedBox(width: 12),
            Text(
              label,
              style: const TextStyle(
                color  : Color(0xFF7880A8),
                fontSize: 13,
              ),
            ),
            const Spacer(),
            Text(
              value,
              style: const TextStyle(
                color     : Color(0xFFE8EAFF),
                fontWeight: FontWeight.w600,
                fontSize  : 13,
              ),
            ),
          ],
        ),
      );
}