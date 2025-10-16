// lib/features/profile/profile_screen.dart
import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:iconsax/iconsax.dart';
import 'package:provider/provider.dart';
import 'package:url_launcher/url_launcher.dart';
import '../../providers/auth_provider.dart';
import '../../core/widgets/glass_card.dart';
import '../../core/widgets/gradient_button.dart';
import '../../theme/colors.dart';

class ProfileScreen extends StatefulWidget {
  const ProfileScreen({super.key});

  @override
  State<ProfileScreen> createState() => _ProfileScreenState();
}

class _ProfileScreenState extends State<ProfileScreen> {
  @override
  Widget build(BuildContext context) {
    final authProvider = Provider.of<AuthProvider>(context);
    final user = authProvider.user;

    return Scaffold(
      backgroundColor: AppColors.primaryDark,
      appBar: AppBar(
        title: Text('Profile', style: GoogleFonts.poppins()),
        backgroundColor: Colors.transparent,
        elevation: 0,
        actions: [
          IconButton(
            icon: const Icon(Iconsax.setting_2),
            onPressed: _openSettings,
          ),
        ],
      ),
      body: SingleChildScrollView(
        padding: const EdgeInsets.all(20),
        child: Column(
          children: [
            // Profile Header
            GlassCard(
              padding: const EdgeInsets.all(24),
              child: Column(
                children: [
                  // Avatar
                  Container(
                    width: 100,
                    height: 100,
                    decoration: BoxDecoration(
                      gradient: Gradients.neonGradient,
                      shape: BoxShape.circle,
                      border: Border.all(color: Colors.white, width: 3),
                    ),
                    child: user?.photoURL != null
                        ? CircleAvatar(
                            backgroundImage: NetworkImage(user!.photoURL!),
                          )
                        : const Icon(
                            Iconsax.profile_circle,
                            color: Colors.white,
                            size: 40,
                          ),
                  ),
                  
                  const SizedBox(height: 16),
                  
                  // User Info
                  Text(
                    user?.displayName ?? 'User',
                    style: GoogleFonts.poppins(
                      fontSize: 24,
                      fontWeight: FontWeight.w600,
                      color: AppColors.textPrimary,
                    ),
                  ),
                  
                  Text(
                    user?.email ?? 'user@example.com',
                    style: GoogleFonts.inter(
                      color: AppColors.textSecondary,
                    ),
                  ),
                  
                  const SizedBox(height: 16),
                  
                  // Verification Badge
                  if (user?.isEmailVerified ?? false)
                    Container(
                      padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 6),
                      decoration: BoxDecoration(
                        color: AppColors.accentGreen.withOpacity(0.2),
                        borderRadius: BorderRadius.circular(12),
                        border: Border.all(color: AppColors.accentGreen),
                      ),
                      child: Row(
                        mainAxisSize: MainAxisSize.min,
                        children: [
                          const Icon(Iconsax.verify, size: 16, color: AppColors.accentGreen),
                          const SizedBox(width: 6),
                          Text(
                            'Verified',
                            style: GoogleFonts.inter(
                              color: AppColors.accentGreen,
                              fontSize: 12,
                              fontWeight: FontWeight.w500,
                            ),
                          ),
                        ],
                      ),
                    )
                  else
                    OutlinedButton(
                      onPressed: _verifyEmail,
                      style: OutlinedButton.styleFrom(
                        foregroundColor: AppColors.accentYellow,
                        side: const BorderSide(color: AppColors.accentYellow),
                      ),
                      child: Text('Verify Email', style: GoogleFonts.inter()),
                    ),
                ],
              ),
            ),

            const SizedBox(height: 20),

            // User Stats
            GridView.count(
              shrinkWrap: true,
              crossAxisCount: 2,
              crossAxisSpacing: 16,
              mainAxisSpacing: 16,
              children: [
                _buildStatCard('AI Projects', '12', Iconsax.code),
                _buildStatCard('API Calls', '1.2K', Iconsax.activity),
                _buildStatCard('Models Trained', '8', Iconsax.cpu),
                _buildStatCard('Accuracy', '94%', Iconsax.chart_square),
              ],
            ),

            const SizedBox(height: 20),

            // Quick Actions
            GlassCard(
              padding: const EdgeInsets.all(24),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    'Quick Actions',
                    style: GoogleFonts.poppins(
                      fontSize: 18,
                      fontWeight: FontWeight.w600,
                      color: AppColors.textPrimary,
                    ),
                  ),
                  const SizedBox(height: 16),
                  _buildActionTile(
                    'Edit Profile',
                    Iconsax.profile_add,
                    _editProfile,
                  ),
                  _buildActionTile(
                    'Subscription',
                    Iconsax.crown,
                    _viewSubscription,
                  ),
                  _buildActionTile(
                    'API Keys',
                    Iconsax.key,
                    _manageApiKeys,
                  ),
                  _buildActionTile(
                    'Billing',
                    Iconsax.receipt,
                    _viewBilling,
                  ),
                ],
              ),
            ),

            const SizedBox(height: 20),

            // Support Section
            GlassCard(
              padding: const EdgeInsets.all(24),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    'Support',
                    style: GoogleFonts.poppins(
                      fontSize: 18,
                      fontWeight: FontWeight.w600,
                      color: AppColors.textPrimary,
                    ),
                  ),
                  const SizedBox(height: 16),
                  _buildSupportTile(
                    'Help Center',
                    Iconsax.message_question,
                    _openHelpCenter,
                  ),
                  _buildSupportTile(
                    'Contact Support',
                    Iconsax.headphone,
                    _contactSupport,
                  ),
                  _buildSupportTile(
                    'Documentation',
                    Iconsax.document,
                    _openDocumentation,
                  ),
                ],
              ),
            ),

            const SizedBox(height: 20),

            // Sign Out Button
            GradientButton(
              text: 'Sign Out',
              onPressed: _signOut,
              width: double.infinity,
              gradient: LinearGradient(
                colors: [AppColors.accentRed, Colors.red.shade700],
              ),
            ),

            const SizedBox(height: 20),
          ],
        ),
      ),
    );
  }

  Widget _buildStatCard(String title, String value, IconData icon) {
    return GlassCard(
      padding: const EdgeInsets.all(16),
      child: Column(
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          Icon(icon, color: AppColors.primaryBlue, size: 24),
          const SizedBox(height: 8),
          Text(
            value,
            style: GoogleFonts.poppins(
              color: AppColors.textPrimary,
              fontSize: 20,
              fontWeight: FontWeight.w700,
            ),
          ),
          Text(
            title,
            style: GoogleFonts.inter(
              color: AppColors.textSecondary,
              fontSize: 12,
            ),
            textAlign: TextAlign.center,
          ),
        ],
      ),
    );
  }

  Widget _buildActionTile(String title, IconData icon, VoidCallback onTap) {
    return ListTile(
      leading: Container(
        width: 40,
        height: 40,
        decoration: BoxDecoration(
          color: AppColors.primaryBlue.withOpacity(0.2),
          borderRadius: BorderRadius.circular(10),
          border: Border.all(color: AppColors.primaryBlue.withOpacity(0.3)),
        ),
        child: Icon(icon, color: AppColors.primaryBlue, size: 20),
      ),
      title: Text(
        title,
        style: GoogleFonts.inter(
          color: AppColors.textPrimary,
          fontWeight: FontWeight.w500,
        ),
      ),
      trailing: const Icon(Iconsax.arrow_right_3, size: 16),
      onTap: onTap,
      contentPadding: EdgeInsets.zero,
    );
  }

  Widget _buildSupportTile(String title, IconData icon, VoidCallback onTap) {
    return ListTile(
      leading: Container(
        width: 40,
        height: 40,
        decoration: BoxDecoration(
          color: AppColors.accentGreen.withOpacity(0.2),
          borderRadius: BorderRadius.circular(10),
          border: Border.all(color: AppColors.accentGreen.withOpacity(0.3)),
        ),
        child: Icon(icon, color: AppColors.accentGreen, size: 20),
      ),
      title: Text(
        title,
        style: GoogleFonts.inter(
          color: AppColors.textPrimary,
          fontWeight: FontWeight.w500,
        ),
      ),
      trailing: const Icon(Iconsax.arrow_right_3, size: 16),
      onTap: onTap,
      contentPadding: EdgeInsets.zero,
    );
  }

  void _openSettings() {
    // Navigate to settings
  }

  void _verifyEmail() {
    // Implement email verification
    ScaffoldMessenger.of(context).showSnackBar(
      const SnackBar(
        content: Text('Verification email sent!'),
        backgroundColor: AppColors.accentGreen,
      ),
    );
  }

  void _editProfile() {
    // Navigate to edit profile
  }

  void _viewSubscription() {
    // Navigate to subscription
  }

  void _manageApiKeys() {
    // Navigate to API keys management
  }

  void _viewBilling() {
    // Navigate to billing
  }

  void _openHelpCenter() async {
    const url = 'https://dagverse.com/help';
    if (await canLaunchUrl(Uri.parse(url))) {
      await launchUrl(Uri.parse(url));
    }
  }

  void _contactSupport() {
    // Open contact support
  }

  void _openDocumentation() async {
    const url = 'https://docs.dagverse.com';
    if (await canLaunchUrl(Uri.parse(url))) {
      await launchUrl(Uri.parse(url));
    }
  }

  void _signOut() {
    showDialog(
      context: context,
      builder: (context) => AlertDialog(
        backgroundColor: AppColors.surfaceCard,
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(20)),
        title: Text('Sign Out?', style: GoogleFonts.poppins()),
        content: Text(
          'Are you sure you want to sign out?',
          style: GoogleFonts.inter(color: AppColors.textSecondary),
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context),
            child: Text('Cancel', style: GoogleFonts.inter()),
          ),
          ElevatedButton(
            onPressed: () {
              Navigator.pop(context);
              Provider.of<AuthProvider>(context, listen: false).signOut();
            },
            style: ElevatedButton.styleFrom(
              backgroundColor: AppColors.accentRed,
              foregroundColor: Colors.white,
            ),
            child: Text('Sign Out', style: GoogleFonts.inter()),
          ),
        ],
      ),
    );
  }
}