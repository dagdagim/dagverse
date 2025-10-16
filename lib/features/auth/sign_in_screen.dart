// lib/features/auth/sign_in_screen.dart
import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:iconsax/iconsax.dart';
import 'package:provider/provider.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import '../../core/widgets/glass_card.dart';
import '../../core/widgets/gradient_button.dart';
import '../../providers/auth_provider.dart';
import '../../theme/colors.dart';
import '../../theme/theme_cubit.dart';
import 'sign_up_screen.dart';

class SignInScreen extends StatefulWidget {
  const SignInScreen({super.key});

  @override
  State<SignInScreen> createState() => _SignInScreenState();
}

class _SignInScreenState extends State<SignInScreen> {
  final _formKey = GlobalKey<FormState>();
  final _emailController = TextEditingController();
  final _passwordController = TextEditingController();
  
  bool _obscurePassword = true;
  bool _rememberMe = false;

  @override
  void dispose() {
    _emailController.dispose();
    _passwordController.dispose();
    super.dispose();
  }

  Widget _buildEmailField() {
    return TextFormField(
      controller: _emailController,
      keyboardType: TextInputType.emailAddress,
      style: GoogleFonts.inter(color: AppColors.textPrimary),
      decoration: InputDecoration(
        labelText: 'Email Address',
        labelStyle: GoogleFonts.inter(color: AppColors.textSecondary),
        prefixIcon: const Icon(Iconsax.sms, color: AppColors.primaryBlue),
        border: OutlineInputBorder(
          borderRadius: BorderRadius.circular(12),
          borderSide: BorderSide(color: AppColors.primaryBlue.withOpacity(0.3)),
        ),
      ),
      validator: (value) {
        if (value == null || value.isEmpty) {
          return 'Please enter your email address';
        }
        final emailRegex = RegExp(r'^[\w\.-]+@([\w-]+\.)+[A-Za-z]{2,}$');
        if (!emailRegex.hasMatch(value)) {
          return 'Please enter a valid email address';
        }
        return null;
      },
    );
  }

  @override
  Widget build(BuildContext context) {
    final authProvider = Provider.of<AuthProvider>(context);

    return Scaffold(
      backgroundColor: Theme.of(context).scaffoldBackgroundColor,
      body: SafeArea(
        child: SingleChildScrollView(
          padding: const EdgeInsets.all(20),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              // Back Button and Title
              _buildHeader(),
              const SizedBox(height: 30),
              // Sign In Form
              GlassCard(
                padding: const EdgeInsets.all(24),
                child: Form(
                  key: _formKey,
                  child: Column(
                    children: [
                      _buildEmailField(),
                      const SizedBox(height: 16),
                      _buildPasswordField(),
                      const SizedBox(height: 16),
                      // Remember Me & Forgot Password
                      _buildRememberForgotRow(),
                      const SizedBox(height: 24),
                      // Error Message
                      if (authProvider.error != null)
                        _buildErrorWidget(authProvider.error!),
                      const SizedBox(height: 16),
                      // Sign In Button
                      _buildSignInButton(authProvider),
                      const SizedBox(height: 20),
                      // Divider
                      _buildDivider(),
                      const SizedBox(height: 20),
                      // Google Sign In
                      _buildGoogleSignInButton(authProvider),
                      const SizedBox(height: 20),
                      // Sign Up Link
                      _buildSignUpLink(),
                    ],
                  ),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }

  Widget _buildHeader() {
    return Row(
      children: [
        IconButton(
          icon: const Icon(Iconsax.arrow_left_2),
          onPressed: () => Navigator.pop(context),
          style: IconButton.styleFrom(
            backgroundColor: AppColors.surfaceCard.withOpacity(0.6),
            padding: const EdgeInsets.all(12),
          ),
        ),
        const SizedBox(width: 16),
        Text(
          'Welcome Back',
          style: GoogleFonts.poppins(
            fontSize: 28,
            fontWeight: FontWeight.w700,
            color: AppColors.textPrimary,
          ),
        ),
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
    );
  }

  Widget _buildPasswordField() {
    return TextFormField(
      controller: _passwordController,
      obscureText: _obscurePassword,
      style: GoogleFonts.inter(color: AppColors.textPrimary),
      decoration: InputDecoration(
        labelText: 'Password',
        labelStyle: GoogleFonts.inter(color: AppColors.textSecondary),
        prefixIcon: const Icon(Iconsax.lock, color: AppColors.primaryBlue),
        suffixIcon: IconButton(
          icon: Icon(
            _obscurePassword ? Iconsax.eye : Iconsax.eye_slash,
            color: AppColors.textSecondary,
          ),
          onPressed: () {
            setState(() {
              _obscurePassword = !_obscurePassword;
            });
          },
        ),
        border: OutlineInputBorder(
          borderRadius: BorderRadius.circular(12),
          borderSide: BorderSide(color: AppColors.primaryBlue.withOpacity(0.3)),
        ),
      ),
      validator: (value) {
        if (value == null || value.isEmpty) {
          return 'Please enter your password';
        }
        return null;
      },
    );
  }

  Widget _buildRememberForgotRow() {
    return Row(
      children: [
        Checkbox(
          value: _rememberMe,
          onChanged: (value) {
            setState(() {
              _rememberMe = value ?? false;
            });
          },
          activeColor: AppColors.primaryBlue,
          checkColor: Colors.white,
        ),
        Text(
          'Remember me',
          style: GoogleFonts.inter(color: AppColors.textSecondary),
        ),
        const Spacer(),
        GestureDetector(
          onTap: _showForgotPasswordDialog,
          child: Text(
            'Forgot Password?',
            style: GoogleFonts.inter(
              color: AppColors.primaryBlue,
              fontWeight: FontWeight.w600,
            ),
          ),
        ),
      ],
    );
  }

  Widget _buildErrorWidget(String error) {
    return Container(
      width: double.infinity,
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: AppColors.accentRed.withOpacity(0.1),
        borderRadius: BorderRadius.circular(12),
        border: Border.all(color: AppColors.accentRed.withOpacity(0.3)),
      ),
      child: Row(
        children: [
          const Icon(Iconsax.warning_2, color: AppColors.accentRed, size: 20),
          const SizedBox(width: 12),
          Expanded(
            child: Text(
              error,
              style: GoogleFonts.inter(
                color: AppColors.accentRed,
                fontSize: 14,
              ),
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildSignInButton(AuthProvider authProvider) {
    return GradientButton(
      text: 'Sign In',
      onPressed: authProvider.isLoading ? null : _submitForm,
      isLoading: authProvider.isLoading,
      width: double.infinity,
    );
  }

  Widget _buildDivider() {
    return Row(
      children: [
        Expanded(
          child: Container(
            height: 1,
            color: AppColors.textSecondary.withOpacity(0.3),
          ),
        ),
        Padding(
          padding: const EdgeInsets.symmetric(horizontal: 16),
          child: Text(
            'OR',
            style: GoogleFonts.inter(
              color: AppColors.textSecondary,
              fontWeight: FontWeight.w500,
            ),
          ),
        ),
        Expanded(
          child: Container(
            height: 1,
            color: AppColors.textSecondary.withOpacity(0.3),
          ),
        ),
      ],
    );
  }

  Widget _buildGoogleSignInButton(AuthProvider authProvider) {
    return OutlinedButton(
      onPressed: authProvider.isLoading ? null : _signInWithGoogle,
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
            Container(
              width: 20,
              height: 20,
              decoration: BoxDecoration(
                borderRadius: BorderRadius.circular(4),
                color: Colors.white,
              ),
              child: const Icon(
                Iconsax.gallery,
                color: Colors.red,
                size: 16,
              ),
            ),
            const SizedBox(width: 12),
            Text(
              'Sign in with Google',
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

  Widget _buildSignUpLink() {
    return Row(
      mainAxisAlignment: MainAxisAlignment.center,
      children: [
        Text(
          'Don\'t have an account? ',
          style: GoogleFonts.inter(
            color: AppColors.textSecondary,
          ),
        ),
        GestureDetector(
          onTap: () {
            Navigator.pushReplacement(
              context,
              MaterialPageRoute(builder: (context) => const SignUpScreen()),
            );
          },
          child: Text(
            'Sign Up',
            style: GoogleFonts.inter(
              color: AppColors.primaryBlue,
              fontWeight: FontWeight.w600,
            ),
          ),
        ),
      ],
    );
  }

  void _submitForm() async {
    if (_formKey.currentState!.validate()) {
      final authProvider = context.read<AuthProvider>();
      final navigator = Navigator.of(context);

      final success = await authProvider.signInWithEmail(
        email: _emailController.text.trim(),
        password: _passwordController.text,
      );
      if (!mounted) return;
      if (success) {
        navigator.pushReplacementNamed('/home');
      }
    }
  }

  void _signInWithGoogle() async {
    final authProvider = context.read<AuthProvider>();
    final navigator = Navigator.of(context);

    final success = await authProvider.signInWithGoogle();
    if (!mounted) return;
    if (success) {
      navigator.pushReplacementNamed('/home');
    }
  }

  void _showForgotPasswordDialog() {
    final parentContext = context;
    final emailController = TextEditingController(text: _emailController.text.trim());
    bool isSubmitting = false;
    showDialog(
      context: parentContext,
      builder: (dialogContext) {
        return StatefulBuilder(
          builder: (innerContext, setStateDialog) {
            final messenger = ScaffoldMessenger.maybeOf(parentContext) ?? ScaffoldMessenger.of(innerContext);
            final navigator = Navigator.of(innerContext);
            final provider = parentContext.read<AuthProvider>();
            Future<void> submit() async {
              final value = emailController.text.trim();
              final emailRegex = RegExp(r'^[\w\.-]+@([\w-]+\.)+[A-Za-z]{2,}$');
              if (value.isEmpty || !emailRegex.hasMatch(value)) {
                messenger.showSnackBar(
                  SnackBar(
                    content: Text('Please enter a valid email address', style: GoogleFonts.inter()),
                    backgroundColor: AppColors.accentRed,
                  ),
                );
                return;
              }
              setStateDialog(() => isSubmitting = true);
              await provider.resetPassword(value);
              setStateDialog(() => isSubmitting = false);
              if (provider.error == null && dialogContext.mounted) {
                navigator.pop();
                messenger.showSnackBar(
                  SnackBar(
                    content: Text('Password reset link sent to $value', style: GoogleFonts.inter()),
                    backgroundColor: AppColors.accentGreen,
                  ),
                );
              } else {
                messenger.showSnackBar(
                  SnackBar(
                    content: Text(provider.error ?? 'Failed to send reset email', style: GoogleFonts.inter()),
                    backgroundColor: AppColors.accentRed,
                  ),
                );
              }
            }

            return AlertDialog(
              backgroundColor: AppColors.surfaceCard,
              shape: RoundedRectangleBorder(
                borderRadius: BorderRadius.circular(20),
              ),
              title: Text(
                'Reset Password',
                style: GoogleFonts.poppins(
                  color: AppColors.textPrimary,
                ),
              ),
              content: Column(
                mainAxisSize: MainAxisSize.min,
                children: [
                  Text(
                    'Enter your email address and we\'ll send you a link to reset your password.',
                    style: GoogleFonts.inter(
                      color: AppColors.textSecondary,
                    ),
                  ),
                  const SizedBox(height: 16),
                  TextFormField(
                    controller: emailController,
                    keyboardType: TextInputType.emailAddress,
                    decoration: InputDecoration(
                      labelText: 'Email Address',
                      labelStyle: GoogleFonts.inter(color: AppColors.textSecondary),
                      border: OutlineInputBorder(
                        borderRadius: BorderRadius.circular(12),
                      ),
                    ),
                  ),
                ],
              ),
              actions: [
                TextButton(
                  onPressed: () => Navigator.of(innerContext).pop(),
                  child: Text(
                    'Cancel',
                    style: GoogleFonts.inter(color: AppColors.textSecondary),
                  ),
                ),
                GradientButton(
                  text: isSubmitting ? 'Sending...' : 'Send Link',
                  onPressed: isSubmitting ? null : submit,
                  width: 120,
                ),
              ],
            );
          },
        );
      },
    );
  }
}