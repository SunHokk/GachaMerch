import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:animate_do/animate_do.dart';
import '../../providers/auth_provider.dart';
import '../../theme/app_theme.dart';
import '../../utils/validators.dart';
import '../../widgets/common_widgets.dart';
import '../user/user_home_screen.dart';
import '../admin/admin_home_screen.dart';
import 'register_screen.dart';

class LoginScreen extends StatefulWidget {
  final String role;
  const LoginScreen({super.key, required this.role});

  @override
  State<LoginScreen> createState() => _LoginScreenState();
}

class _LoginScreenState extends State<LoginScreen> {
  final _formKey       = GlobalKey<FormState>();
  final _emailCtrl     = TextEditingController();
  final _passwordCtrl  = TextEditingController();
  bool _obscurePassword = true;

  bool get _isAdmin => widget.role == 'admin';

  @override
  void dispose() {
    _emailCtrl.dispose();
    _passwordCtrl.dispose();
    super.dispose();
  }

  Future<void> _handleLogin() async {
    if (!_formKey.currentState!.validate()) return;
    final auth = context.read<AuthProvider>();
    final success = await auth.login(
      _emailCtrl.text.trim(),
      _passwordCtrl.text,
    );
    if (success && mounted) {
      // Verify role matches portal
      if (auth.isAdmin && !_isAdmin) {
        await auth.logout();
        _showError('This portal is for users only. Please use the Admin portal.');
        return;
      }
      if (!auth.isAdmin && _isAdmin) {
        await auth.logout();
        _showError('This portal is for administrators only.');
        return;
      }
      _navigateHome(auth.isAdmin);
    }
  }

  Future<void> _handleGoogleLogin() async {
    if (_isAdmin) {
      _showError('Google Sign-In is only available for user accounts.');
      return;
    }
    final auth = context.read<AuthProvider>();
    final success = await auth.signInWithGoogle();
    if (success && mounted) _navigateHome(false);
  }

  void _navigateHome(bool isAdmin) {
    Navigator.pushAndRemoveUntil(
      context,
      MaterialPageRoute(
        builder: (_) => isAdmin ? const AdminHomeScreen() : const UserHomeScreen(),
      ),
      (_) => false,
    );
  }

  void _showError(String msg) {
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        content: Text(msg, style: AppTheme.bodyText.copyWith(color: AppTheme.errorRed)),
        backgroundColor: AppTheme.surfaceCard,
        behavior: SnackBarBehavior.floating,
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final auth = context.watch<AuthProvider>();

    return Scaffold(
      body: Container(
        decoration: BoxDecoration(gradient: AppTheme.backgroundGradient),
        child: SafeArea(
          child: SingleChildScrollView(
            padding: const EdgeInsets.symmetric(horizontal: 28),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                const SizedBox(height: 20),

                // Back button
                FadeInLeft(
                  child: IconButton(
                    onPressed: () => Navigator.pop(context),
                    icon: const Icon(Icons.arrow_back_ios_rounded,
                        color: AppTheme.accentGold),
                    padding: EdgeInsets.zero,
                  ),
                ),

                const SizedBox(height: 20),

                // Header
                FadeInDown(
                  duration: const Duration(milliseconds: 600),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Container(
                        padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 6),
                        decoration: BoxDecoration(
                          color: (_isAdmin ? AppTheme.accentGold : AppTheme.accentBlue)
                              .withOpacity(0.15),
                          borderRadius: BorderRadius.circular(6),
                          border: Border.all(
                            color: (_isAdmin ? AppTheme.accentGold : AppTheme.accentBlue)
                                .withOpacity(0.4),
                          ),
                        ),
                        child: Text(
                          _isAdmin ? '⚙ ADMINISTRATOR' : '✦ TRAILBLAZER',
                          style: AppTheme.captionText.copyWith(
                            color: _isAdmin ? AppTheme.accentGold : AppTheme.accentBlue,
                            letterSpacing: 2,
                          ),
                        ),
                      ),
                      const SizedBox(height: 16),
                      const Text('Welcome\nBack,', style: AppTheme.displayTitle),
                      Text(
                        'Sign in to continue your journey',
                        style: AppTheme.bodyText,
                      ),
                    ],
                  ),
                ),

                const SizedBox(height: 40),

                // Error message
                if (auth.errorMessage != null)
                  FadeIn(
                    child: Padding(
                      padding: const EdgeInsets.only(bottom: 16),
                      child: ErrorMessageBox(message: auth.errorMessage!),
                    ),
                  ),

                // Form
                FadeInUp(
                  duration: const Duration(milliseconds: 600),
                  delay: const Duration(milliseconds: 200),
                  child: Form(
                    key: _formKey,
                    child: Column(
                      children: [
                        // Email
                        TextFormField(
                          controller: _emailCtrl,
                          keyboardType: TextInputType.emailAddress,
                          style: AppTheme.bodyText.copyWith(color: AppTheme.textPrimary),
                          decoration: const InputDecoration(
                            labelText: 'Email Address',
                            prefixIcon: Icon(Icons.email_outlined),
                          ),
                          validator: Validators.validateEmail,
                          onChanged: (_) => auth.clearError(),
                        ),
                        const SizedBox(height: 16),

                        // Password
                        TextFormField(
                          controller: _passwordCtrl,
                          obscureText: _obscurePassword,
                          style: AppTheme.bodyText.copyWith(color: AppTheme.textPrimary),
                          decoration: InputDecoration(
                            labelText: 'Password',
                            prefixIcon: const Icon(Icons.lock_outline_rounded),
                            suffixIcon: IconButton(
                              icon: Icon(
                                _obscurePassword
                                    ? Icons.visibility_outlined
                                    : Icons.visibility_off_outlined,
                              ),
                              onPressed: () =>
                                  setState(() => _obscurePassword = !_obscurePassword),
                            ),
                          ),
                          validator: Validators.validatePassword,
                          onChanged: (_) => auth.clearError(),
                        ),
                        const SizedBox(height: 28),

                        // Login button
                        GoldButton(
                          label: 'SIGN IN',
                          onPressed: _handleLogin,
                          isLoading: auth.isLoading,
                          icon: Icons.login_rounded,
                        ),

                        // Google sign-in (user only)
                        if (!_isAdmin) ...[
                          const SizedBox(height: 16),
                          _buildDivider(),
                          const SizedBox(height: 16),
                          _buildGoogleButton(auth.isLoading),
                        ],
                      ],
                    ),
                  ),
                ),

                // Register link (user only)
                if (!_isAdmin) ...[
                  const SizedBox(height: 32),
                  FadeInUp(
                    delay: const Duration(milliseconds: 400),
                    child: Row(
                      mainAxisAlignment: MainAxisAlignment.center,
                      children: [
                        Text("Don't have an account? ",
                            style: AppTheme.bodyText),
                        GestureDetector(
                          onTap: () => Navigator.push(
                            context,
                            MaterialPageRoute(
                                builder: (_) => const RegisterScreen()),
                          ),
                          child: Text(
                            'Register',
                            style: AppTheme.bodyText.copyWith(
                              color: AppTheme.accentGold,
                              fontWeight: FontWeight.w700,
                            ),
                          ),
                        ),
                      ],
                    ),
                  ),
                ],

                const SizedBox(height: 40),
              ],
            ),
          ),
        ),
      ),
    );
  }

  Widget _buildDivider() {
    return Row(
      children: [
        const Expanded(child: Divider(color: AppTheme.surfaceDivider)),
        Padding(
          padding: const EdgeInsets.symmetric(horizontal: 12),
          child: Text('OR', style: AppTheme.captionText),
        ),
        const Expanded(child: Divider(color: AppTheme.surfaceDivider)),
      ],
    );
  }

  Widget _buildGoogleButton(bool isLoading) {
    return SizedBox(
      width: double.infinity,
      height: 50,
      child: OutlinedButton(
        onPressed: isLoading ? null : _handleGoogleLogin,
        style: OutlinedButton.styleFrom(
          side: const BorderSide(color: AppTheme.surfaceDivider),
          shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(8)),
        ),
        child: Row(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            // Google 'G' icon using colored text
            RichText(
              text: const TextSpan(
                style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold),
                children: [
                  TextSpan(text: 'G', style: TextStyle(color: Color(0xFF4285F4))),
                ],
              ),
            ),
            const SizedBox(width: 12),
            Text(
              'Continue with Google',
              style: AppTheme.bodyText.copyWith(color: AppTheme.textPrimary),
            ),
          ],
        ),
      ),
    );
  }
}