import 'package:flutter/material.dart';
import 'package:animate_do/animate_do.dart';
import '../../theme/app_theme.dart';
import 'login_screen.dart';

class PortalScreen extends StatelessWidget {
  const PortalScreen({super.key});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: Container(
        decoration: BoxDecoration(gradient: AppTheme.backgroundGradient),
        child: SafeArea(
          child: Stack(
            children: [
              // Background star particles effect
              ..._buildStarParticles(),

              // Main content
              Padding(
                padding: const EdgeInsets.symmetric(horizontal: 28),
                child: Column(
                  children: [
                    const SizedBox(height: 60),

                    // Logo / title block
                    FadeInDown(
                      duration: const Duration(milliseconds: 800),
                      child: Column(
                        children: [
                          // Astral Express icon
                          Container(
                            width: 100,
                            height: 100,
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
                              size: 52,
                            ),
                          ),
                          const SizedBox(height: 24),
                          const Text(
                            'HONKAI STAR',
                            style: AppTheme.displayTitle,
                            textAlign: TextAlign.center,
                          ),
                          Text(
                            'RETAIL',
                            style: AppTheme.displayTitle.copyWith(
                              fontSize: 36,
                              letterSpacing: 8,
                            ),
                            textAlign: TextAlign.center,
                          ),
                          const SizedBox(height: 12),
                          Text(
                            'Your galactic shopping destination',
                            style: AppTheme.bodyText.copyWith(
                              color: AppTheme.textSecondary,
                              letterSpacing: 1.0,
                            ),
                            textAlign: TextAlign.center,
                          ),
                        ],
                      ),
                    ),

                    const Spacer(),

                    // Portal selection
                    FadeInUp(
                      duration: const Duration(milliseconds: 800),
                      delay: const Duration(milliseconds: 300),
                      child: Column(
                        children: [
                          Text(
                            'SELECT YOUR ROLE',
                            style: AppTheme.captionText.copyWith(
                              letterSpacing: 3,
                              color: AppTheme.accentGold,
                            ),
                          ),
                          const SizedBox(height: 20),

                          // User portal card
                          _PortalCard(
                            title: 'TRAILBLAZER',
                            subtitle: 'Browse & purchase galactic resources and light cones',
                            icon: Icons.person_rounded,
                            gradient: const LinearGradient(
                              colors: [Color(0xFF1A2A4A), Color(0xFF162032)],
                              begin: Alignment.topLeft,
                              end: Alignment.bottomRight,
                            ),
                            accentColor: AppTheme.accentBlue,
                            onTap: () => Navigator.push(
                              context,
                              MaterialPageRoute(
                                builder: (_) => const LoginScreen(role: 'user'),
                              ),
                            ),
                          ),

                          const SizedBox(height: 16),

                          // Admin portal card
                          _PortalCard(
                            title: 'ADMINISTRATOR',
                            subtitle: 'Manage store inventory, resources and light cones',
                            icon: Icons.admin_panel_settings_rounded,
                            gradient: const LinearGradient(
                              colors: [Color(0xFF2A1A1A), Color(0xFF321616)],
                              begin: Alignment.topLeft,
                              end: Alignment.bottomRight,
                            ),
                            accentColor: AppTheme.accentGold,
                            onTap: () => Navigator.push(
                              context,
                              MaterialPageRoute(
                                builder: (_) => const LoginScreen(role: 'admin'),
                              ),
                            ),
                          ),
                        ],
                      ),
                    ),

                    const SizedBox(height: 40),

                    // Footer
                    FadeIn(
                      delay: const Duration(milliseconds: 600),
                      child: Text(
                        '© 2024 Honkai Star Retail · Inspired by Honkai: Star Rail',
                        style: AppTheme.captionText.copyWith(
                          color: AppTheme.textSecondary.withOpacity(0.4),
                        ),
                        textAlign: TextAlign.center,
                      ),
                    ),

                    const SizedBox(height: 20),
                  ],
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }

  List<Widget> _buildStarParticles() {
    const positions = [
      Offset(0.1, 0.05), Offset(0.9, 0.1),  Offset(0.3, 0.15),
      Offset(0.7, 0.08), Offset(0.5, 0.02), Offset(0.85, 0.25),
      Offset(0.15, 0.3), Offset(0.6, 0.2),  Offset(0.4, 0.35),
      Offset(0.95, 0.4),
    ];
    return positions.map((pos) {
      return Positioned(
        left:  pos.dx * 400,
        top:   pos.dy * 800,
        child: Container(
          width:  2,
          height: 2,
          decoration: BoxDecoration(
            color:  AppTheme.accentGold.withOpacity(0.5),
            shape:  BoxShape.circle,
            boxShadow: [
              BoxShadow(
                color:      AppTheme.accentGold.withOpacity(0.3),
                blurRadius: 4,
              ),
            ],
          ),
        ),
      );
    }).toList();
  }
}

class _PortalCard extends StatefulWidget {
  final String title;
  final String subtitle;
  final IconData icon;
  final LinearGradient gradient;
  final Color accentColor;
  final VoidCallback onTap;

  const _PortalCard({
    required this.title,
    required this.subtitle,
    required this.icon,
    required this.gradient,
    required this.accentColor,
    required this.onTap,
  });

  @override
  State<_PortalCard> createState() => _PortalCardState();
}

class _PortalCardState extends State<_PortalCard> {
  bool _isPressed = false;

  @override
  Widget build(BuildContext context) {
    return GestureDetector(
      onTapDown: (_) => setState(() => _isPressed = true),
      onTapUp: (_) {
        setState(() => _isPressed = false);
        widget.onTap();
      },
      onTapCancel: () => setState(() => _isPressed = false),
      child: AnimatedScale(
        scale: _isPressed ? 0.97 : 1.0,
        duration: const Duration(milliseconds: 100),
        child: Container(
          padding: const EdgeInsets.all(20),
          decoration: BoxDecoration(
            gradient: widget.gradient,
            borderRadius: BorderRadius.circular(16),
            border: Border.all(
              color: widget.accentColor.withOpacity(0.4),
              width: 1.5,
            ),
            boxShadow: [
              BoxShadow(
                color: widget.accentColor.withOpacity(0.1),
                blurRadius: 16,
                offset: const Offset(0, 4),
              ),
            ],
          ),
          child: Row(
            children: [
              Container(
                width: 56,
                height: 56,
                decoration: BoxDecoration(
                  color: widget.accentColor.withOpacity(0.15),
                  borderRadius: BorderRadius.circular(12),
                  border: Border.all(color: widget.accentColor.withOpacity(0.4)),
                ),
                child: Icon(widget.icon, color: widget.accentColor, size: 28),
              ),
              const SizedBox(width: 16),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(widget.title,
                        style: AppTheme.sectionTitle
                            .copyWith(color: widget.accentColor, fontSize: 16)),
                    const SizedBox(height: 4),
                    Text(widget.subtitle, style: AppTheme.captionText),
                  ],
                ),
              ),
              Icon(Icons.arrow_forward_ios_rounded,
                  color: widget.accentColor.withOpacity(0.6), size: 16),
            ],
          ),
        ),
      ),
    );
  }
}