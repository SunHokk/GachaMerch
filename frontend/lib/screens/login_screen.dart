// lib/screens/login_screen.dart

import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import '../providers/auth_provider.dart';
import 'home_screen.dart';

class LoginScreen extends StatefulWidget {
  const LoginScreen({super.key});

  @override
  State<LoginScreen> createState() => _LoginScreenState();
}

class _LoginScreenState extends State<LoginScreen>
    with SingleTickerProviderStateMixin {
  late TabController _tabController;

  // Login
  final _loginKey = GlobalKey<FormState>();
  final _loginEmail = TextEditingController();
  final _loginPassword = TextEditingController();
  bool _loginPassHide = true;

  // Register
  final _regKey = GlobalKey<FormState>();
  final _regUsername = TextEditingController();
  final _regEmail = TextEditingController();
  final _regPassword = TextEditingController();
  final _regConfirm = TextEditingController();
  bool _regPassHide = true;

  @override
  void initState() {
    super.initState();
    _tabController = TabController(length: 2, vsync: this);
  }

  @override
  void dispose() {
    _tabController.dispose();
    _loginEmail.dispose();
    _loginPassword.dispose();
    _regUsername.dispose();
    _regEmail.dispose();
    _regPassword.dispose();
    _regConfirm.dispose();
    super.dispose();
  }

  // ── Validasi 1: format email ─────────────────────────────
  String? _validateEmail(String? v) {
    if (v == null || v.trim().isEmpty) return 'Email wajib diisi.';
    final regex = RegExp(r'^[^\s@]+@[^\s@]+\.[^\s@]+$');
    if (!regex.hasMatch(v.trim())) return 'Format email tidak valid.';
    return null;
  }

  // ── Validasi 2: panjang password ─────────────────────────
  String? _validatePassword(String? v) {
    if (v == null || v.isEmpty) return 'Password wajib diisi.';
    if (v.length < 8) return 'Password minimal 8 karakter.';
    return null;
  }

  // ── Validasi 3: username ─────────────────────────────────
  String? _validateUsername(String? v) {
    if (v == null || v.trim().isEmpty) return 'Username wajib diisi.';
    if (v.trim().length < 3) return 'Username minimal 3 karakter.';
    return null;
  }

  // ── Login biasa ──────────────────────────────────────────
  Future<void> _doLogin() async {
    if (!_loginKey.currentState!.validate()) return;
    final auth = context.read<AuthProvider>();
    final ok = await auth.login(
      _loginEmail.text.trim(),
      _loginPassword.text,
    );
    if (!mounted) return;
    if (ok) {
      Navigator.of(context).pushReplacement(
        MaterialPageRoute(builder: (_) => const HomeScreen()),
      );
    } else {
      _showSnack(auth.errorMessage ?? 'Login gagal.', isError: true);
    }
  }

  // ── Register ─────────────────────────────────────────────
  Future<void> _doRegister() async {
    if (!_regKey.currentState!.validate()) return;
    if (_regPassword.text != _regConfirm.text) {
      _showSnack('Password tidak cocok.', isError: true);
      return;
    }
    final auth = context.read<AuthProvider>();
    final ok = await auth.register(
      _regUsername.text.trim(),
      _regEmail.text.trim(),
      _regPassword.text,
    );
    if (!mounted) return;
    if (ok) {
      _showSnack('Registrasi berhasil! Silakan login.');
      _tabController.animateTo(0);
    } else {
      _showSnack(auth.errorMessage ?? 'Registrasi gagal.', isError: true);
    }
  }

  // ── Google OAuth (simulasi) ───────────────────────────────
  // Mengirim data ke endpoint /api/auth/google di backend
  // Backend akan generate bearer token dan return ke Flutter
  Future<void> _doGoogleSignIn() async {
    // Tampilkan dialog pilih akun Google (simulasi)
    final selected = await showDialog<Map<String, String>>(
      context: context,
      builder: (_) => _GoogleAccountPickerDialog(),
    );

    if (selected == null || !mounted) return;

    final auth = context.read<AuthProvider>();
    final ok = await auth.loginWithGoogle(
      googleId: selected['google_id']!,
      email: selected['email']!,
      username: selected['username']!,
    );

    if (!mounted) return;
    if (ok) {
      Navigator.of(context).pushReplacement(
        MaterialPageRoute(builder: (_) => const HomeScreen()),
      );
    } else {
      _showSnack(auth.errorMessage ?? 'Google login gagal.', isError: true);
    }
  }

  void _showSnack(String msg, {bool isError = false}) {
    ScaffoldMessenger.of(context).showSnackBar(SnackBar(
      content: Text(msg),
      backgroundColor:
          isError ? const Color(0xFFFF6B6B) : const Color(0xFF2ECC71),
      duration: const Duration(seconds: 3),
    ));
  }

  @override
  Widget build(BuildContext context) {
    final colors = Theme.of(context).colorScheme;

    return Scaffold(
      body: Stack(
        children: [
          // ── Background ──────────────────────────────────
          Container(
            decoration: const BoxDecoration(
              gradient: LinearGradient(
                begin: Alignment.topLeft,
                end: Alignment.bottomRight,
                colors: [
                  Color(0xFF0A0E1A),
                  Color(0xFF0D1230),
                  Color(0xFF0A0E1A),
                ],
              ),
            ),
          ),

          // ── Dekorasi lingkaran ──────────────────────────
          Positioned(
            top: 80,
            right: 20,
            child: Container(
              width: 100,
              height: 100,
              decoration: BoxDecoration(
                shape: BoxShape.circle,
                color: colors.primary.withOpacity(0.06),
              ),
            ),
          ),
          Positioned(
            bottom: 120,
            left: 10,
            child: Container(
              width: 70,
              height: 70,
              decoration: BoxDecoration(
                shape: BoxShape.circle,
                color: colors.secondary.withOpacity(0.06),
              ),
            ),
          ),

          SafeArea(
            child: SingleChildScrollView(
              padding: const EdgeInsets.symmetric(horizontal: 24),
              child: Column(
                children: [
                  const SizedBox(height: 36),

                  // ── Logo ──────────────────────────────
                  Container(
                    width: 80,
                    height: 80,
                    decoration: BoxDecoration(
                      shape: BoxShape.circle,
                      gradient: RadialGradient(
                        colors: [
                          colors.primary,
                          colors.primary.withOpacity(0.1),
                        ],
                      ),
                      boxShadow: [
                        BoxShadow(
                          color: colors.primary.withOpacity(0.5),
                          blurRadius: 30,
                          spreadRadius: 5,
                        ),
                      ],
                    ),
                    child: const Icon(
                      Icons.star_rounded,
                      color: Colors.white,
                      size: 44,
                    ),
                  ),
                  const SizedBox(height: 16),

                  Text(
                    'HONKAI STAR RETAIL',
                    style: Theme.of(context)
                        .textTheme
                        .titleLarge
                        ?.copyWith(letterSpacing: 2, fontSize: 20),
                  ),
                  const SizedBox(height: 4),
                  Text(
                    'Galactic Commerce Hub',
                    style: TextStyle(
                      color: colors.secondary,
                      letterSpacing: 1,
                      fontSize: 13,
                    ),
                  ),
                  const SizedBox(height: 28),

                  // ── Tab Bar ───────────────────────────
                  Container(
                    decoration: BoxDecoration(
                      color: colors.surface,
                      borderRadius: BorderRadius.circular(10),
                      border: Border.all(color: const Color(0xFF1E2440)),
                    ),
                    child: TabBar(
                      controller: _tabController,
                      labelColor: colors.primary,
                      unselectedLabelColor: const Color(0xFF4A5078),
                      dividerColor: Colors.transparent,
                      indicator: BoxDecoration(
                        color: colors.primary.withOpacity(0.15),
                        borderRadius: BorderRadius.circular(8),
                        border: Border.all(color: colors.primary),
                      ),
                      tabs: const [
                        Tab(text: 'LOGIN'),
                        Tab(text: 'REGISTER'),
                      ],
                    ),
                  ),
                  const SizedBox(height: 24),

                  // ── Tab Views ────────────────────────
                  SizedBox(
                    height: 560,
                    child: TabBarView(
                      controller: _tabController,
                      children: [
                        // ════ LOGIN FORM ════════════════
                        Form(
                          key: _loginKey,
                          child: Column(
                            children: [
                              // Email
                              TextFormField(
                                controller: _loginEmail,
                                keyboardType: TextInputType.emailAddress,
                                decoration: const InputDecoration(
                                  labelText: 'Email',
                                  prefixIcon: Icon(Icons.email_outlined),
                                  hintText: 'contoh@email.com',
                                ),
                                validator: _validateEmail,
                              ),
                              const SizedBox(height: 16),

                              // Password
                              TextFormField(
                                controller: _loginPassword,
                                obscureText: _loginPassHide,
                                decoration: InputDecoration(
                                  labelText: 'Password',
                                  prefixIcon: const Icon(Icons.lock_outline),
                                  suffixIcon: IconButton(
                                    icon: Icon(
                                      _loginPassHide
                                          ? Icons.visibility_off
                                          : Icons.visibility,
                                      color: const Color(0xFF4A5078),
                                    ),
                                    onPressed: () => setState(
                                        () => _loginPassHide = !_loginPassHide),
                                  ),
                                ),
                                validator: _validatePassword,
                              ),
                              const SizedBox(height: 20),

                              // Tombol Login
                              SizedBox(
                                width: double.infinity,
                                child: ElevatedButton(
                                  onPressed: _doLogin,
                                  child: const Text('MASUK'),
                                ),
                              ),
                              const SizedBox(height: 20),

                              // Divider OR
                              Row(children: [
                                const Expanded(child: Divider()),
                                Padding(
                                  padding: const EdgeInsets.symmetric(
                                      horizontal: 12),
                                  child: Text(
                                    'ATAU',
                                    style: TextStyle(
                                      color: colors.onSurface.withOpacity(0.4),
                                      fontSize: 11,
                                    ),
                                  ),
                                ),
                                const Expanded(child: Divider()),
                              ]),
                              const SizedBox(height: 20),

                              // ── Tombol Google Sign-In ──
                              SizedBox(
                                width: double.infinity,
                                child: OutlinedButton(
                                  onPressed: _doGoogleSignIn,
                                  style: OutlinedButton.styleFrom(
                                    padding: const EdgeInsets.symmetric(
                                        vertical: 14),
                                    side: const BorderSide(
                                        color: Color(0xFF2D3561)),
                                    foregroundColor: const Color(0xFFE8EAFF),
                                    shape: RoundedRectangleBorder(
                                      borderRadius: BorderRadius.circular(8),
                                    ),
                                  ),
                                  child: Row(
                                    mainAxisAlignment: MainAxisAlignment.center,
                                    children: [
                                      // Logo G
                                      Container(
                                        width: 26,
                                        height: 26,
                                        decoration: const BoxDecoration(
                                          shape: BoxShape.circle,
                                          color: Colors.white,
                                        ),
                                        child: const Center(
                                          child: Text(
                                            'G',
                                            style: TextStyle(
                                              color: Color(0xFF4285F4),
                                              fontWeight: FontWeight.w900,
                                              fontSize: 15,
                                            ),
                                          ),
                                        ),
                                      ),
                                      const SizedBox(width: 12),
                                      const Text(
                                        'Masuk dengan Google',
                                        style: TextStyle(
                                          fontSize: 14,
                                          fontWeight: FontWeight.w600,
                                        ),
                                      ),
                                    ],
                                  ),
                                ),
                              ),
                            ],
                          ),
                        ),

                        // ════ REGISTER FORM ═════════════
                        Form(
                          key: _regKey,
                          child: Column(
                            children: [
                              TextFormField(
                                controller: _regUsername,
                                decoration: const InputDecoration(
                                  labelText: 'Username',
                                  prefixIcon: Icon(Icons.person_outline),
                                ),
                                validator: _validateUsername,
                              ),
                              const SizedBox(height: 12),
                              TextFormField(
                                controller: _regEmail,
                                keyboardType: TextInputType.emailAddress,
                                decoration: const InputDecoration(
                                  labelText: 'Email',
                                  prefixIcon: Icon(Icons.email_outlined),
                                ),
                                validator: _validateEmail,
                              ),
                              const SizedBox(height: 12),
                              TextFormField(
                                controller: _regPassword,
                                obscureText: _regPassHide,
                                decoration: InputDecoration(
                                  labelText: 'Password',
                                  prefixIcon: const Icon(Icons.lock_outline),
                                  helperText: 'Minimal 8 karakter',
                                  helperStyle:
                                      const TextStyle(color: Color(0xFF7880A8)),
                                  suffixIcon: IconButton(
                                    icon: Icon(
                                      _regPassHide
                                          ? Icons.visibility_off
                                          : Icons.visibility,
                                      color: const Color(0xFF4A5078),
                                    ),
                                    onPressed: () => setState(
                                        () => _regPassHide = !_regPassHide),
                                  ),
                                ),
                                validator: _validatePassword,
                              ),
                              const SizedBox(height: 12),
                              TextFormField(
                                controller: _regConfirm,
                                obscureText: true,
                                decoration: const InputDecoration(
                                  labelText: 'Konfirmasi Password',
                                  prefixIcon: Icon(Icons.lock_outline),
                                ),
                                validator: (v) {
                                  if (v == null || v.isEmpty) {
                                    return 'Konfirmasi password wajib diisi.';
                                  }
                                  return null;
                                },
                              ),
                              const SizedBox(height: 20),
                              SizedBox(
                                width: double.infinity,
                                child: ElevatedButton(
                                  onPressed: _doRegister,
                                  child: const Text('DAFTAR'),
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
            ),
          ),

          // ── Loading overlay ──────────────────────────────
          Consumer<AuthProvider>(
            builder: (_, auth, __) => auth.isLoading
                ? Container(
                    color: Colors.black54,
                    child: const Center(
                      child: CircularProgressIndicator(
                        valueColor: AlwaysStoppedAnimation(Color(0xFF7B61FF)),
                      ),
                    ),
                  )
                : const SizedBox.shrink(),
          ),
        ],
      ),
    );
  }
}

// ============================================================
//  Dialog pilih akun Google (simulasi OAuth flow)
// ============================================================
class _GoogleAccountPickerDialog extends StatelessWidget {
  // Akun Google simulasi — seperti tampilan Google Account Picker asli
  final List<Map<String, String>> _accounts = const [
    {
      'google_id': 'google_108234567890123456789',
      'email': 'trailblazer.hsr@gmail.com',
      'username': 'Trailblazer HSR',
      'avatar': 'T',
      'color': '7B61FF',
    },
    {
      'google_id': 'google_209876543210987654321',
      'email': 'stellaron.hunter@gmail.com',
      'username': 'Stellaron Hunter',
      'avatar': 'S',
      'color': '00D4FF',
    },
    {
      'google_id': 'google_312345098765432109876',
      'email': 'march.seventh@gmail.com',
      'username': 'March Seventh',
      'avatar': 'M',
      'color': 'FF6B6B',
    },
  ];

  const _GoogleAccountPickerDialog();

  @override
  Widget build(BuildContext context) {
    return Dialog(
      backgroundColor: const Color(0xFF1C2240),
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(16),
        side: const BorderSide(color: Color(0xFF2D3561)),
      ),
      child: Padding(
        padding: const EdgeInsets.all(20),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            // Header
            Row(
              children: [
                Container(
                  width: 32,
                  height: 32,
                  decoration: const BoxDecoration(
                    shape: BoxShape.circle,
                    color: Colors.white,
                  ),
                  child: const Center(
                    child: Text(
                      'G',
                      style: TextStyle(
                        color: Color(0xFF4285F4),
                        fontWeight: FontWeight.w900,
                        fontSize: 18,
                      ),
                    ),
                  ),
                ),
                const SizedBox(width: 12),
                const Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      'Sign in with Google',
                      style: TextStyle(
                        color: Colors.white,
                        fontWeight: FontWeight.w700,
                        fontSize: 15,
                      ),
                    ),
                    Text(
                      'Choose an account',
                      style: TextStyle(
                        color: Color(0xFF7880A8),
                        fontSize: 11,
                      ),
                    ),
                  ],
                ),
              ],
            ),
            const SizedBox(height: 16),
            const Divider(color: Color(0xFF2D3561)),
            const SizedBox(height: 8),

            // Daftar akun
            ...(_accounts.map((acc) {
              final color = Color(
                int.parse('FF${acc['color']}', radix: 16),
              );
              return InkWell(
                onTap: () => Navigator.pop(context, acc),
                borderRadius: BorderRadius.circular(8),
                child: Padding(
                  padding:
                      const EdgeInsets.symmetric(vertical: 10, horizontal: 8),
                  child: Row(
                    children: [
                      // Avatar
                      Container(
                        width: 44,
                        height: 44,
                        decoration: BoxDecoration(
                          shape: BoxShape.circle,
                          color: color.withOpacity(0.2),
                          border: Border.all(color: color, width: 2),
                        ),
                        child: Center(
                          child: Text(
                            acc['avatar']!,
                            style: TextStyle(
                              color: color,
                              fontWeight: FontWeight.w700,
                              fontSize: 18,
                            ),
                          ),
                        ),
                      ),
                      const SizedBox(width: 12),

                      // Info akun
                      Expanded(
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Text(
                              acc['username']!,
                              style: const TextStyle(
                                color: Color(0xFFE8EAFF),
                                fontWeight: FontWeight.w600,
                                fontSize: 14,
                              ),
                            ),
                            Text(
                              acc['email']!,
                              style: const TextStyle(
                                color: Color(0xFF7880A8),
                                fontSize: 12,
                              ),
                            ),
                          ],
                        ),
                      ),

                      const Icon(
                        Icons.arrow_forward_ios_rounded,
                        color: Color(0xFF4A5078),
                        size: 14,
                      ),
                    ],
                  ),
                ),
              );
            })),

            const SizedBox(height: 8),
            const Divider(color: Color(0xFF2D3561)),
            const SizedBox(height: 8),

            // Tombol batal
            SizedBox(
              width: double.infinity,
              child: TextButton(
                onPressed: () => Navigator.pop(context, null),
                child: const Text(
                  'Batal',
                  style: TextStyle(color: Color(0xFF7880A8)),
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}
