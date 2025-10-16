// lib/features/auth/welcome_screen.dart
import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:iconsax/iconsax.dart';
import 'package:provider/provider.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'sign_in_screen.dart';
import 'sign_up_screen.dart';
import '../../core/widgets/glass_card.dart';
import '../../core/widgets/gradient_button.dart';
import '../../theme/colors.dart';
import '../../providers/auth_provider.dart';
import '../../theme/theme_cubit.dart';

class WelcomeScreen extends StatelessWidget {
  const WelcomeScreen({super.key});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: Theme.of(context).scaffoldBackgroundColor,
      body: Stack(
        children: [
          // Background with gradient and particles
          _buildBackground(context),
          
          // Content
          SafeArea(
            child: Padding(
              padding: const EdgeInsets.all(20),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  const SizedBox(height: 12),
                  Row(
                    children: [
                      const Spacer(),
                      BlocBuilder<ThemeCubit, ThemeState>(
                        builder: (context, state) {
                          return IconButton(
                            tooltip: 'Toggle Theme',
                            onPressed: () => context.read<ThemeCubit>().toggleTheme(),
                            icon: Icon(
                              state.themeMode == ThemeMode.dark ? Iconsax.sun_1 : Iconsax.moon,
                              color: AppColors.textPrimary,
                            ),
                            style: IconButton.styleFrom(
                              backgroundColor: AppColors.surfaceCard.withOpacity(0.6),
                              padding: const EdgeInsets.all(12),
                            ),
                          );
                        },
                      ),
                    ],
                  ),
                  
                  // Logo and Title
                  _buildHeader(),
                  
                  const SizedBox(height: 16),
                  
                  // Feature Highlights
                  _buildFeatureHighlights(),
                  
                  const SizedBox(height: 24),
                  
                  // Action Buttons
                  _buildActionButtons(context),
                  
                  const SizedBox(height: 20),
                ],
              ),
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildBackground(BuildContext context) {
    return Positioned.fill(
      child: Container(
        decoration: BoxDecoration(
          gradient: RadialGradient(
            colors: [
              AppColors.primaryBlue.withOpacity(0.12),
              Theme.of(context).scaffoldBackgroundColor,
            ],
            center: Alignment.topRight,
            radius: 1.5,
          ),
        ),
        child: CustomPaint(
          painter: _ParticlePainter(),
        ),
      ),
    );
  }

  Widget _buildHeader() {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        GlassCard(
          padding: const EdgeInsets.all(20),
          child: Column(
            children: [
              Container(
                width: 80,
                height: 80,
                decoration: const BoxDecoration(
                  gradient: Gradients.neonGradient,
                  shape: BoxShape.circle,
                ),
                child: const Icon(Iconsax.cpu, color: Colors.white, size: 40),
              ),
              const SizedBox(height: 20),
              Text(
                'Welcome to Dagverse',
                style: GoogleFonts.poppins(
                  fontSize: 32,
                  fontWeight: FontWeight.w700,
                  color: AppColors.textPrimary,
                  height: 1.2,
                ),
                textAlign: TextAlign.center,
              ),
              const SizedBox(height: 8),
              Text(
                'Your Universe of AI Innovation',
                style: GoogleFonts.inter(
                  fontSize: 16,
                  color: AppColors.primaryBlue,
                  fontWeight: FontWeight.w500,
                ),
                textAlign: TextAlign.center,
              ),
            ],
          ),
        ),
      ],
    );
  }

  Widget _buildFeatureHighlights() {
    final features = [
      {'icon': Iconsax.cpu, 'text': 'AI-Powered Solutions'},
      {'icon': Iconsax.security_safe, 'text': 'Secure & Private'},
      {'icon': Iconsax.cloud_add, 'text': 'Cloud Integrated'},
      {'icon': Iconsax.chart, 'text': 'Real-time Analytics'},
    ];

    return GlassCard(
      padding: const EdgeInsets.all(20),
      child: Column(
        children: [
          Text(
            'Why Join Dagverse?',
            style: GoogleFonts.poppins(
              fontSize: 20,
              fontWeight: FontWeight.w600,
              color: AppColors.textPrimary,
            ),
          ),
          const SizedBox(height: 16),
          GridView.builder(
            shrinkWrap: true,
            physics: const NeverScrollableScrollPhysics(),
            gridDelegate: const SliverGridDelegateWithFixedCrossAxisCount(
              crossAxisCount: 2,
              crossAxisSpacing: 12,
              mainAxisSpacing: 12,
              childAspectRatio: 2.5,
            ),
            itemCount: features.length,
            itemBuilder: (context, index) {
              final feature = features[index];
              return Container(
                padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 8),
                decoration: BoxDecoration(
                  color: AppColors.primaryBlue.withOpacity(0.1),
                  borderRadius: BorderRadius.circular(10),
                  border: Border.all(
                    color: AppColors.primaryBlue.withOpacity(0.3),
                  ),
                ),
                child: Row(
                  children: [
                    Icon(
                      feature['icon'] as IconData,
                      color: AppColors.primaryBlue,
                      size: 16,
                    ),
                    const SizedBox(width: 8),
                    Expanded(
                      child: Text(
                        feature['text'] as String,
                        style: GoogleFonts.inter(
                          color: AppColors.textPrimary,
                          fontSize: 12,
                          fontWeight: FontWeight.w500,
                        ),
                        maxLines: 1,
                        overflow: TextOverflow.ellipsis,
                      ),
                    ),
                  ],
                ),
              );
            },
          ),
        ],
      ),
    );
  }

  Widget _buildActionButtons(BuildContext context) {
    return Column(
      children: [
        GradientButton(
          text: 'Create Account',
          onPressed: () {
            Navigator.push(
              context,
              MaterialPageRoute(builder: (context) => const SignUpScreen()),
            );
          },
          width: double.infinity,
        ),
        const SizedBox(height: 16),
        ElevatedButton(
          onPressed: () {
            Navigator.push(
              context,
              MaterialPageRoute(builder: (context) => const SignInScreen()),
            );
          },
          style: ElevatedButton.styleFrom(
            backgroundColor: Colors.transparent,
            foregroundColor: AppColors.textPrimary,
            shape: RoundedRectangleBorder(
              borderRadius: BorderRadius.circular(12),
              side: BorderSide(color: AppColors.primaryBlue.withOpacity(0.3)),
            ),
            padding: const EdgeInsets.symmetric(vertical: 16),
          ),
          child: SizedBox(
            width: double.infinity,
            child: Center(
              child: Text(
                'Sign In',
                style: GoogleFonts.inter(
                  fontWeight: FontWeight.w600,
                  fontSize: 16,
                ),
              ),
            ),
          ),
        ),
        const SizedBox(height: 16),
        _buildGoogleSignInButton(context),
        const SizedBox(height: 20),
        Text(
          'By continuing, you agree to our Terms of Service and Privacy Policy',
          style: GoogleFonts.inter(
            color: AppColors.textSecondary,
            fontSize: 12,
          ),
          textAlign: TextAlign.center,
        ),
      ],
    );
  }

  Widget _buildGoogleSignInButton(BuildContext context) {
    return OutlinedButton(
      onPressed: () async {
        // Trigger Google Sign-In via provider and navigate on success
        final scaffold = ScaffoldMessenger.of(context);
        try {
          // Defer provider lookup until pressed to avoid unnecessary rebuilds
          final provider = Provider.of<AuthProvider>(context, listen: false);
          final ok = await provider.signInWithGoogle();
          if (ok && context.mounted) {
            Navigator.pushReplacementNamed(context, '/home');
          } else {
            final message = provider.error ?? 'Google sign-in failed. Please try again.';
            scaffold.showSnackBar(
              SnackBar(content: Text(message)),
            );
          }
        } catch (e) {
          scaffold.showSnackBar(
            SnackBar(content: Text(e.toString())),
          );
        }
      },
      style: OutlinedButton.styleFrom(
        backgroundColor: AppColors.surfaceCard.withOpacity(0.6),
        foregroundColor: AppColors.textPrimary,
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(12),
        ),
        side: BorderSide(color: AppColors.primaryBlue.withOpacity(0.3)),
        padding: const EdgeInsets.symmetric(vertical: 16),
      ),
      child: SizedBox(
        width: double.infinity,
        child: Row(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            const Icon(Iconsax.gallery, size: 20, color: Colors.white),
            const SizedBox(width: 12),
            Text(
              'Continue with Google',
              style: GoogleFonts.inter(
                fontWeight: FontWeight.w600,
                fontSize: 16,
              ),
            ),
          ],
        ),
      ),
    );
  }
}

class _ParticlePainter extends CustomPainter {
  @override
  void paint(Canvas canvas, Size size) {
    final paint = Paint()
      ..color = AppColors.primaryBlue.withOpacity(0.05)
      ..style = PaintingStyle.fill;

    for (int i = 0; i < 15; i++) {
      final x = size.width * (i / 15) * 0.8;
      final y = size.height * 0.3 + (size.height * 0.4 * (i % 3) / 3);
      final radius = 2 + (i % 3).toDouble();
      
      canvas.drawCircle(Offset(x, y), radius, paint);
    }
  }

  @override
  bool shouldRepaint(covariant CustomPainter oldDelegate) => false;
}