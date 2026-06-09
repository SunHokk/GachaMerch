import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:provider/provider.dart';
import 'providers/auth_provider.dart';
import 'providers/cart_provider.dart';
import 'screens/auth/portal_screen.dart';
import 'screens/user/user_home_screen.dart';
import 'screens/admin/admin_home_screen.dart';
import 'theme/app_theme.dart';

void main() async {
  WidgetsFlutterBinding.ensureInitialized();

  // Lock to portrait mode
  await SystemChrome.setPreferredOrientations([
    DeviceOrientation.portraitUp,
    DeviceOrientation.portraitDown,
  ]);

  // Style the system UI to match the dark theme
  SystemChrome.setSystemUIOverlayStyle(const SystemUiOverlayStyle(
    statusBarColor: Colors.transparent,
    statusBarIconBrightness: Brightness.light,
    systemNavigationBarColor: AppTheme.primaryMid,
    systemNavigationBarIconBrightness: Brightness.light,
  ));

  runApp(const HonkaiStarRetailApp());
}

class HonkaiStarRetailApp extends StatelessWidget {
  const HonkaiStarRetailApp({super.key});

  @override
  Widget build(BuildContext context) {
    return MultiProvider(
      providers: [
        ChangeNotifierProvider(create: (_) => AuthProvider()),
        ChangeNotifierProvider(create: (_) => CartProvider()),
      ],
      child: MaterialApp(
        title: 'Honkai Star Retail',
        debugShowCheckedModeBanner: false,
        theme: AppTheme.darkTheme,
        home: const _AppEntryPoint(),
      ),
    );
  }
}

// ── Entry point: restore session or show portal ────────────────────────────
class _AppEntryPoint extends StatefulWidget {
  const _AppEntryPoint();

  @override
  State<_AppEntryPoint> createState() => _AppEntryPointState();
}

class _AppEntryPointState extends State<_AppEntryPoint> {
  bool _sessionChecked = false;

  @override
  void initState() {
    super.initState();
    _restoreSession();
  }

  Future<void> _restoreSession() async {
    final auth = context.read<AuthProvider>();
    await auth.loadSavedSession();
    if (mounted) setState(() => _sessionChecked = true);
  }

  @override
  Widget build(BuildContext context) {
    if (!_sessionChecked) {
      // Splash while checking saved session
      return Scaffold(
        backgroundColor: AppTheme.primaryDark,
        body: Center(
          child: Column(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              Container(
                width: 80,
                height: 80,
                decoration: BoxDecoration(
                  shape: BoxShape.circle,
                  gradient: AppTheme.goldGradient,
                  boxShadow: [
                    BoxShadow(
                      color: AppTheme.accentGold.withOpacity(0.4),
                      blurRadius: 24,
                      spreadRadius: 4,
                    ),
                  ],
                ),
                child: const Icon(
                  Icons.rocket_launch_rounded,
                  color: AppTheme.primaryDark,
                  size: 40,
                ),
              ),
              const SizedBox(height: 24),
              const Text('HONKAI STAR RETAIL', style: AppTheme.displayTitle),
              const SizedBox(height: 32),
              const CircularProgressIndicator(color: AppTheme.accentGold),
            ],
          ),
        ),
      );
    }

    // Route based on saved session
    final auth = context.watch<AuthProvider>();
    if (auth.isLoggedIn) {
      return auth.isAdmin ? const AdminHomeScreen() : const UserHomeScreen();
    }
    return const PortalScreen();
  }
}