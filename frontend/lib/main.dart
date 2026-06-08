// lib/main.dart

import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:provider/provider.dart';

import 'providers/auth_provider.dart';
import 'providers/resource_provider.dart';
import 'providers/cart_provider.dart';
import 'screens/login_screen.dart';
import 'screens/home_screen.dart';

void main() async {
  WidgetsFlutterBinding.ensureInitialized();

  await SystemChrome.setPreferredOrientations([
    DeviceOrientation.portraitUp,
    DeviceOrientation.portraitDown,
  ]);

  SystemChrome.setSystemUIOverlayStyle(
    const SystemUiOverlayStyle(
      statusBarColor: Colors.transparent,
      statusBarIconBrightness: Brightness.light,
    ),
  );

  runApp(
    MultiProvider(
      providers: [
        ChangeNotifierProvider(create: (_) => AuthProvider()),
        ChangeNotifierProvider(create: (_) => ResourceProvider()),
        ChangeNotifierProvider(create: (_) => CartProvider()),
      ],
      child: const HonkaiStarRetailApp(),
    ),
  );
}

class HonkaiStarRetailApp extends StatelessWidget {
  const HonkaiStarRetailApp({super.key});

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      title: 'Honkai Star Retail',
      debugShowCheckedModeBanner: false,
      theme: _buildTheme(),
      home: const SplashRouter(),
    );
  }

  ThemeData _buildTheme() {
    const Color primaryColor = Color(0xFF7B61FF);
    const Color secondaryColor = Color(0xFF00D4FF);
    const Color backgroundColor = Color(0xFF0A0E1A);
    const Color surfaceColor = Color(0xFF141829);
    const Color onSurfaceColor = Color(0xFFE8EAFF);
    const Color accentGold = Color(0xFFFFD166);

    return ThemeData(
      useMaterial3: true,

      colorScheme: const ColorScheme.dark(
        primary: primaryColor,
        secondary: secondaryColor,
        tertiary: accentGold,
        surface: surfaceColor,
        onPrimary: Colors.white,
        onSecondary: backgroundColor,
        onSurface: onSurfaceColor,
        error: Color(0xFFFF6B6B),
        onError: Colors.white,
      ),

      scaffoldBackgroundColor: backgroundColor,
      fontFamily: 'Rajdhani',

      appBarTheme: const AppBarTheme(
        backgroundColor: surfaceColor,
        foregroundColor: onSurfaceColor,
        elevation: 0,
        centerTitle: true,
        titleTextStyle: TextStyle(
          fontFamily: 'Rajdhani',
          fontSize: 20,
          fontWeight: FontWeight.w700,
          color: onSurfaceColor,
          letterSpacing: 1.5,
        ),
        iconTheme: IconThemeData(color: secondaryColor),
      ),

      textTheme: const TextTheme(
        displayLarge: TextStyle(
          fontFamily: 'Rajdhani',
          color: onSurfaceColor,
          fontWeight: FontWeight.w700,
          letterSpacing: 2,
        ),
        displayMedium: TextStyle(
          fontFamily: 'Rajdhani',
          color: onSurfaceColor,
          fontWeight: FontWeight.w700,
          letterSpacing: 1.5,
        ),
        titleLarge: TextStyle(
          fontFamily: 'Rajdhani',
          color: onSurfaceColor,
          fontWeight: FontWeight.w600,
          letterSpacing: 1.2,
        ),
        titleMedium: TextStyle(
          fontFamily: 'Rajdhani',
          color: onSurfaceColor,
          fontWeight: FontWeight.w500,
        ),
        bodyLarge: TextStyle(fontFamily: 'Rajdhani', color: onSurfaceColor),
        bodyMedium: TextStyle(fontFamily: 'Rajdhani', color: Color(0xFFB0B8D8)),
        labelLarge: TextStyle(
          fontFamily: 'Rajdhani',
          color: Colors.white,
          fontWeight: FontWeight.w700,
          letterSpacing: 1.5,
        ),
      ),

      elevatedButtonTheme: ElevatedButtonThemeData(
        style: ElevatedButton.styleFrom(
          backgroundColor: primaryColor,
          foregroundColor: Colors.white,
          shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(8)),
          padding: const EdgeInsets.symmetric(horizontal: 24, vertical: 14),
          textStyle: const TextStyle(
            fontFamily: 'Rajdhani',
            fontWeight: FontWeight.w700,
            letterSpacing: 1.5,
            fontSize: 15,
          ),
        ),
      ),

      inputDecorationTheme: InputDecorationTheme(
        filled: true,
        fillColor: const Color(0xFF1C2240),
        border: OutlineInputBorder(
          borderRadius: BorderRadius.circular(8),
          borderSide: const BorderSide(color: Color(0xFF2D3561)),
        ),
        enabledBorder: OutlineInputBorder(
          borderRadius: BorderRadius.circular(8),
          borderSide: const BorderSide(color: Color(0xFF2D3561)),
        ),
        focusedBorder: OutlineInputBorder(
          borderRadius: BorderRadius.circular(8),
          borderSide: const BorderSide(color: primaryColor, width: 2),
        ),
        errorBorder: OutlineInputBorder(
          borderRadius: BorderRadius.circular(8),
          borderSide: const BorderSide(color: Color(0xFFFF6B6B)),
        ),
        focusedErrorBorder: OutlineInputBorder(
          borderRadius: BorderRadius.circular(8),
          borderSide: const BorderSide(color: Color(0xFFFF6B6B), width: 2),
        ),
        labelStyle: const TextStyle(
          color: Color(0xFF7880A8),
          fontFamily: 'Rajdhani',
        ),
        hintStyle: const TextStyle(
          color: Color(0xFF4A5078),
          fontFamily: 'Rajdhani',
        ),
        prefixIconColor: secondaryColor,
        errorStyle: const TextStyle(
          color: Color(0xFFFF6B6B),
          fontFamily: 'Rajdhani',
        ),
      ),

      cardTheme: CardThemeData(
        color: surfaceColor,
        elevation: 4,
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(12),
          side: const BorderSide(color: Color(0xFF1E2440), width: 1),
        ),
      ),

      floatingActionButtonTheme: const FloatingActionButtonThemeData(
        backgroundColor: primaryColor,
        foregroundColor: Colors.white,
      ),

      bottomNavigationBarTheme: const BottomNavigationBarThemeData(
        backgroundColor: surfaceColor,
        selectedItemColor: primaryColor,
        unselectedItemColor: Color(0xFF4A5078),
        type: BottomNavigationBarType.fixed,
        elevation: 8,
      ),

      chipTheme: ChipThemeData(
        backgroundColor: const Color(0xFF1C2240),
        selectedColor: primaryColor.withOpacity(0.3),
        labelStyle: const TextStyle(
          color: onSurfaceColor,
          fontFamily: 'Rajdhani',
        ),
        side: const BorderSide(color: Color(0xFF2D3561)),
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(6)),
      ),

      dividerTheme: const DividerThemeData(
        color: Color(0xFF1E2440),
        thickness: 1,
      ),
    );
  }
}

class SplashRouter extends StatefulWidget {
  const SplashRouter({super.key});

  @override
  State<SplashRouter> createState() => _SplashRouterState();
}

class _SplashRouterState extends State<SplashRouter>
    with SingleTickerProviderStateMixin {
  late AnimationController _ctrl;
  late Animation<double> _opacity;

  @override
  void initState() {
    super.initState();
    _ctrl = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 1200),
    );
    _opacity = CurvedAnimation(parent: _ctrl, curve: Curves.easeIn);
    _ctrl.forward();
    _checkAuth();
  }

  Future<void> _checkAuth() async {
    await Future.delayed(const Duration(milliseconds: 1800));
    if (!mounted) return;

    final auth = context.read<AuthProvider>();
    await auth.tryAutoLogin();

    if (!mounted) return;
    Navigator.of(context).pushReplacement(
      MaterialPageRoute(
        builder: (_) =>
            auth.isLoggedIn ? const HomeScreen() : const LoginScreen(),
      ),
    );
  }

  @override
  void dispose() {
    _ctrl.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: const Color(0xFF0A0E1A),
      body: FadeTransition(
        opacity: _opacity,
        child: Center(
          child: Column(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              Container(
                width: 100,
                height: 100,
                decoration: BoxDecoration(
                  shape: BoxShape.circle,
                  gradient: const RadialGradient(
                    colors: [Color(0xFF7B61FF), Color(0xFF0A0E1A)],
                  ),
                  boxShadow: [
                    BoxShadow(
                      color: const Color(0xFF7B61FF).withOpacity(0.6),
                      blurRadius: 40,
                    ),
                  ],
                ),
                child: const Icon(
                  Icons.star_rounded,
                  color: Colors.white,
                  size: 56,
                ),
              ),
              const SizedBox(height: 24),
              const Text(
                'HONKAI STAR',
                style: TextStyle(
                  color: Color(0xFFE8EAFF),
                  fontSize: 28,
                  fontWeight: FontWeight.w700,
                  letterSpacing: 6,
                ),
              ),
              const Text(
                'R E T A I L',
                style: TextStyle(
                  color: Color(0xFF00D4FF),
                  fontSize: 14,
                  letterSpacing: 10,
                  fontWeight: FontWeight.w500,
                ),
              ),
              const SizedBox(height: 48),
              const CircularProgressIndicator(
                valueColor: AlwaysStoppedAnimation<Color>(Color(0xFF7B61FF)),
                strokeWidth: 2,
              ),
            ],
          ),
        ),
      ),
    );
  }
}
