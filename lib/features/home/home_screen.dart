// lib/features/home/home_screen.dart
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:iconsax/iconsax.dart';
import '../../../theme/theme_cubit.dart';
import '../../../core/widgets/glass_card.dart';
import '../../../core/widgets/gradient_button.dart';
import '../../../theme/colors.dart';
import '../projects/projects_screen.dart';
import '../agents/agents_screen.dart';
import '../about/about_screen.dart';
import '../contact/contact_screen.dart';
import '../chat/chat_screen.dart';
import '../ai/analytics/analytics_screen.dart';

class HomeScreen extends StatefulWidget {
  const HomeScreen({super.key});

  @override
  State<HomeScreen> createState() => _HomeScreenState();
}

class _HomeScreenState extends State<HomeScreen> with SingleTickerProviderStateMixin {
  int _currentIndex = 0;

  final List<Widget> _screens = [
    const HomeDashboard(),
    const ProjectsScreen(),
    const AgentsScreen(),
    const AnalyticsScreen(),
    const AboutScreen(),
    const ContactScreen(),
  ];

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: Theme.of(context).scaffoldBackgroundColor,
      body: AnimatedSwitcher(
        duration: const Duration(milliseconds: 300),
        child: _screens[_currentIndex],
      ),
      bottomNavigationBar: _buildBottomNavBar(),
      floatingActionButton: Padding(
        padding: const EdgeInsets.only(bottom: 72, right: 8),
        child: _buildChatFAB(),
      ),
      floatingActionButtonLocation: FloatingActionButtonLocation.endFloat,
    );
  }

  Widget _buildBottomNavBar() {
    return Container(
      margin: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: AppColors.surfaceCard.withOpacity(0.8),
        borderRadius: BorderRadius.circular(25),
        border: Border.all(
          color: AppColors.primaryBlue.withOpacity(0.3),
          width: 1,
        ),
        boxShadow: [
          BoxShadow(
            color: Colors.black.withOpacity(0.2),
            blurRadius: 20,
            spreadRadius: 2,
          ),
        ],
      ),
      child: Padding(
        padding: const EdgeInsets.symmetric(horizontal: 6, vertical: 4),
        child: SingleChildScrollView(
          scrollDirection: Axis.horizontal,
          physics: const BouncingScrollPhysics(),
          child: Row(
            children: [
              _buildNavItem(Iconsax.home, 'Home', 0),
              const SizedBox(width: 4),
              _buildNavItem(Iconsax.code, 'Projects', 1),
              const SizedBox(width: 4),
              _buildNavItem(Iconsax.cpu, 'AI Agents', 2),
              const SizedBox(width: 4),
              _buildNavItem(Iconsax.chart, 'AI', 3),
              const SizedBox(width: 4),
              _buildNavItem(Iconsax.info_circle, 'About', 4),
              const SizedBox(width: 4),
              _buildNavItem(Iconsax.message, 'Contact', 5),
            ],
          ),
        ),
      ),
    );
  }

  Widget _buildNavItem(IconData icon, String label, int index) {
    final isSelected = _currentIndex == index;
    
    return GestureDetector(
      onTap: () => setState(() => _currentIndex = index),
      child: AnimatedContainer(
        duration: const Duration(milliseconds: 300),
        padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 8),
        decoration: BoxDecoration(
          gradient: isSelected ? Gradients.primaryGradient : null,
          borderRadius: BorderRadius.circular(20),
        ),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            Icon(
              icon,
              color: isSelected ? Colors.white : AppColors.textSecondary,
              size: 20,
            ),
            const SizedBox(height: 4),
            Text(
              label,
              style: GoogleFonts.inter(
                color: isSelected ? Colors.white : AppColors.textSecondary,
                fontSize: 9,
                fontWeight: isSelected ? FontWeight.w600 : FontWeight.w400,
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildChatFAB() {
    return FloatingActionButton.small(
      onPressed: () {
        Navigator.push(
          context,
          MaterialPageRoute(builder: (context) => const ChatScreen()),
        );
      },
      backgroundColor: AppColors.primaryBlue,
      foregroundColor: Colors.white,
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(16),
      ),
      child: const Icon(Iconsax.message_question, size: 22),
    );
  }
}

class HomeDashboard extends StatefulWidget {
  const HomeDashboard({super.key});

  @override
  State<HomeDashboard> createState() => _HomeDashboardState();
}

class _HomeDashboardState extends State<HomeDashboard> with SingleTickerProviderStateMixin {
  late AnimationController _statsController;
  late List<Animation<double>> _statAnimations;

  @override
  void initState() {
    super.initState();
    _statsController = AnimationController(
      duration: const Duration(milliseconds: 1200),
      vsync: this,
    );

    _statAnimations = List.generate(4, (index) {
      return Tween<double>(begin: 0.0, end: 1.0).animate(
        CurvedAnimation(
          parent: _statsController,
          curve: Interval(0.2 + (index * 0.2), 1.0, curve: Curves.easeOut),
        ),
      );
    });

    _statsController.forward();
  }

  @override
  void dispose() {
    _statsController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return AnimatedBuilder(
      animation: _statsController,
      builder: (context, child) {
        return CustomScrollView(
          physics: const BouncingScrollPhysics(),
          slivers: [
            SliverAppBar(
              expandedHeight: 200,
              backgroundColor: Colors.transparent,
              elevation: 0,
              flexibleSpace: FlexibleSpaceBar(
                background: _buildHeader(),
              ),
              actions: [
                IconButton(
                  icon: const Icon(Iconsax.setting_2),
                  onPressed: _showSettings,
                  tooltip: 'Settings',
                ),
                BlocBuilder<ThemeCubit, ThemeState>(
                  builder: (context, state) {
                    return IconButton(
                      icon: Icon(
                        state.themeMode == ThemeMode.dark 
                            ? Iconsax.sun_1 
                            : Iconsax.moon,
                      ),
                      onPressed: () => context.read<ThemeCubit>().toggleTheme(),
                      tooltip: 'Toggle Theme',
                    );
                  },
                ),
              ],
            ),
            SliverToBoxAdapter(
              child: Padding(
                padding: const EdgeInsets.all(20),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    // Stats Grid
                    _buildStatsGrid(),
                    const SizedBox(height: 30),
                    
                    // Quick Actions
                    _buildQuickActions(),
                    const SizedBox(height: 30),
                    
                    // Recent Projects
                    _buildRecentProjects(),
                    const SizedBox(height: 30),
                    
                    // AI Insights
                    _buildAIInsights(),
                    
                    const SizedBox(height: 20),
                  ],
                ),
              ),
            ),
          ],
        );
      },
    );
  }

  Widget _buildHeader() {
    return Container(
      decoration: BoxDecoration(
        gradient: LinearGradient(
          colors: [
            AppColors.primaryBlue.withOpacity(0.1),
            Colors.transparent,
          ],
          begin: Alignment.topCenter,
          end: Alignment.bottomCenter,
        ),
      ),
      child: Padding(
        padding: const EdgeInsets.all(20),
        child: Column(
          mainAxisAlignment: MainAxisAlignment.end,
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            FadeTransition(
              opacity: _statAnimations[0],
              child: SlideTransition(
                position: Tween<Offset>(
                  begin: const Offset(0, 0.5),
                  end: Offset.zero,
                ).animate(_statAnimations[0]),
                child: Text(
                  'Welcome to Dagverse',
                  style: GoogleFonts.poppins(
                    fontSize: 32,
                    fontWeight: FontWeight.w700,
                    color: AppColors.textPrimary,
                    height: 1.2,
                  ),
                ),
              ),
            ),
            const SizedBox(height: 8),
            FadeTransition(
              opacity: _statAnimations[1],
              child: SlideTransition(
                position: Tween<Offset>(
                  begin: const Offset(0, 0.5),
                  end: Offset.zero,
                ).animate(_statAnimations[1]),
                child: Text(
                  'Your Universe of AI Innovation',
                  style: GoogleFonts.inter(
                    fontSize: 16,
                    color: AppColors.primaryBlue,
                    fontWeight: FontWeight.w500,
                    letterSpacing: 0.5,
                  ),
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildStatsGrid() {
    return LayoutBuilder(
      builder: (context, constraints) {
  final isNarrow = constraints.maxWidth < 500;
  final double tileHeight = isNarrow ? 140 : 120;
        return GridView(
          shrinkWrap: true,
          physics: const NeverScrollableScrollPhysics(),
          gridDelegate: SliverGridDelegateWithFixedCrossAxisCount(
            crossAxisCount: 2,
            crossAxisSpacing: 16,
            mainAxisSpacing: 16,
            mainAxisExtent: tileHeight,
          ),
          children: [
            _buildStatCard(
              'AI Projects',
              '24',
              Iconsax.code,
              _statAnimations[0],
              Gradients.primaryGradient,
            ),
            _buildStatCard(
              'Happy Clients',
              '48+',
              Iconsax.people,
              _statAnimations[1],
              Gradients.neonGradient,
            ),
            _buildStatCard(
              'AI Agents',
              '12',
              Iconsax.cpu,
              _statAnimations[2],
              LinearGradient(
                colors: [AppColors.accentPurple, AppColors.accentPurple.withOpacity(0.7)],
              ),
            ),
            _buildStatCard(
              'Success Rate',
              '98%',
              Iconsax.chart_square,
              _statAnimations[3],
              LinearGradient(
                colors: [AppColors.accentGreen, AppColors.accentGreen.withOpacity(0.7)],
              ),
            ),
          ],
        );
      },
    );
  }

  Widget _buildStatCard(String title, String value, IconData icon, Animation<double> animation, Gradient gradient) {
    return ScaleTransition(
      scale: animation,
      child: GlassCard(
  padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 12),
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Container(
              width: 42,
              height: 42,
              decoration: BoxDecoration(
                gradient: gradient,
                shape: BoxShape.circle,
              ),
              child: Icon(icon, color: Colors.white, size: 20),
            ),
            const SizedBox(height: 8),
            AnimatedCountText(
              value: value,
              animation: animation,
            ),
            const SizedBox(height: 2),
            Text(
              title,
              style: GoogleFonts.inter(
                fontSize: 12,
                color: AppColors.textSecondary,
                fontWeight: FontWeight.w500,
              ),
              textAlign: TextAlign.center,
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildQuickActions() {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          'Quick Actions',
          style: GoogleFonts.poppins(
            fontSize: 20,
            fontWeight: FontWeight.w600,
            color: AppColors.textPrimary,
          ),
        ),
        const SizedBox(height: 16),
        LayoutBuilder(
          builder: (context, constraints) {
            final isNarrow = constraints.maxWidth < 500;
            final double tileHeight = isNarrow ? 120 : 110;
            return GridView(
              shrinkWrap: true,
              physics: const NeverScrollableScrollPhysics(),
              gridDelegate: SliverGridDelegateWithFixedCrossAxisCount(
                crossAxisCount: 2,
                crossAxisSpacing: 12,
                mainAxisSpacing: 12,
                mainAxisExtent: tileHeight,
              ),
              children: [
            _buildActionCard(
              'Try AI Demo', 
              Iconsax.play_circle, 
              Colors.green, 
              () {
                _showFeatureComingSoon('AI Demo');
              }
            ),
            _buildActionCard(
              'AI Assistant', 
              Iconsax.message_text, 
              AppColors.primaryBlue, 
              () {
                Navigator.push(
                  context, 
                  MaterialPageRoute(builder: (context) => const ChatScreen())
                );
              }
            ),
            _buildActionCard(
              'View Portfolio', 
              Iconsax.eye, 
              AppColors.accentPurple, 
              () {
                _showFeatureComingSoon('Portfolio');
              }
            ),
            _buildActionCard(
              'Get Quote', 
              Iconsax.calculator, 
              AppColors.accentYellow, 
              () {
                _showFeatureComingSoon('Quote Calculator');
              }
            ),
              ],
            );
          },
        ),
      ],
    );
  }

  Widget _buildActionCard(String title, IconData icon, Color color, VoidCallback onTap) {
    return GestureDetector(
      onTap: onTap,
      child: GlassCard(
        padding: const EdgeInsets.all(16),
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Container(
              width: 40,
              height: 40,
              decoration: BoxDecoration(
                color: color.withOpacity(0.2),
                borderRadius: BorderRadius.circular(10),
                border: Border.all(color: color.withOpacity(0.3)),
              ),
              child: Icon(icon, color: color, size: 20),
            ),
            const SizedBox(height: 8),
            Text(
              title,
              style: GoogleFonts.inter(
                fontSize: 12,
                color: AppColors.textPrimary,
                fontWeight: FontWeight.w500,
              ),
              textAlign: TextAlign.center,
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildRecentProjects() {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Row(
          mainAxisAlignment: MainAxisAlignment.spaceBetween,
          children: [
            Text(
              'Recent Projects',
              style: GoogleFonts.poppins(
                fontSize: 20,
                fontWeight: FontWeight.w600,
                color: AppColors.textPrimary,
              ),
            ),
            TextButton(
              onPressed: () {
                // Navigate to all projects
              },
              child: Text(
                'View All',
                style: GoogleFonts.inter(
                  color: AppColors.primaryBlue,
                  fontWeight: FontWeight.w500,
                ),
              ),
            ),
          ],
        ),
        const SizedBox(height: 16),
        ..._getRecentProjects().asMap().entries.map((entry) {
          final index = entry.key;
          final project = entry.value;
          return _buildProjectItem(project, index);
        }),
      ],
    );
  }

  Widget _buildProjectItem(Map<String, dynamic> project, int index) {
    return GestureDetector(
      onTap: () => _showProjectDetails(project),
      child: GlassCard(
        margin: const EdgeInsets.only(bottom: 12),
        padding: const EdgeInsets.all(16),
        child: Row(
          children: [
            Container(
              width: 50,
              height: 50,
              decoration: BoxDecoration(
                gradient: LinearGradient(
                  colors: [
                    _getCategoryColor(project['category']).withOpacity(0.8),
                    _getCategoryColor(project['category']).withOpacity(0.4),
                  ],
                ),
                borderRadius: BorderRadius.circular(10),
              ),
              child: Icon(
                _getCategoryIcon(project['category']),
                color: Colors.white,
                size: 20,
              ),
            ),
            const SizedBox(width: 12),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    project['title'],
                    style: GoogleFonts.inter(
                      color: AppColors.textPrimary,
                      fontWeight: FontWeight.w600,
                      fontSize: 14,
                    ),
                  ),
                  const SizedBox(height: 4),
                  Text(
                    project['category'],
                    style: GoogleFonts.inter(
                      color: AppColors.textSecondary,
                      fontSize: 12,
                    ),
                  ),
                  const SizedBox(height: 8),
                  LinearProgressIndicator(
                    value: project['progress'] as double,
                    backgroundColor: AppColors.surfaceCard,
                    valueColor: AlwaysStoppedAnimation<Color>(
                      _getCategoryColor(project['category']),
                    ),
                    borderRadius: BorderRadius.circular(10),
                  ),
                ],
              ),
            ),
            const SizedBox(width: 12),
            const Icon(Iconsax.arrow_right_3, color: AppColors.primaryBlue, size: 20),
          ],
        ),
      ),
    );
  }

  Widget _buildAIInsights() {
    return GlassCard(
      padding: const EdgeInsets.all(20),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Container(
                width: 40,
                height: 40,
                decoration: const BoxDecoration(
                  gradient: Gradients.neonGradient,
                  shape: BoxShape.circle,
                ),
                child: const Icon(Iconsax.cpu, color: Colors.white, size: 20),
              ),
              const SizedBox(width: 12),
              Expanded(
                child: Text(
                  'AI Insights',
                  style: GoogleFonts.poppins(
                    fontSize: 18,
                    fontWeight: FontWeight.w600,
                    color: AppColors.textPrimary,
                  ),
                ),
              ),
            ],
          ),
          const SizedBox(height: 16),
          Text(
            'Our AI systems are currently processing over 1.2M requests daily with 99.8% accuracy. New neural network models are being trained for enhanced natural language understanding.',
            style: GoogleFonts.inter(
              color: AppColors.textSecondary,
              fontSize: 14,
              height: 1.5,
            ),
          ),
          const SizedBox(height: 16),
          Row(
            children: [
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      'Active AI Models',
                      style: GoogleFonts.inter(
                        color: AppColors.textSecondary,
                        fontSize: 12,
                      ),
                    ),
                    Text(
                      '24',
                      style: GoogleFonts.poppins(
                        color: AppColors.textPrimary,
                        fontSize: 16,
                        fontWeight: FontWeight.w600,
                      ),
                    ),
                  ],
                ),
              ),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      'Daily Predictions',
                      style: GoogleFonts.inter(
                        color: AppColors.textSecondary,
                        fontSize: 12,
                      ),
                    ),
                    Text(
                      '1.2M+',
                      style: GoogleFonts.poppins(
                        color: AppColors.textPrimary,
                        fontSize: 16,
                        fontWeight: FontWeight.w600,
                      ),
                    ),
                  ],
                ),
              ),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      'Model Accuracy',
                      style: GoogleFonts.inter(
                        color: AppColors.textSecondary,
                        fontSize: 12,
                      ),
                    ),
                    Text(
                      '99.8%',
                      style: GoogleFonts.poppins(
                        color: AppColors.accentGreen,
                        fontSize: 16,
                        fontWeight: FontWeight.w600,
                      ),
                    ),
                  ],
                ),
              ),
            ],
          ),
          const SizedBox(height: 16),
          GradientButton(
            text: 'View AI Analytics',
            onPressed: () => _showFeatureComingSoon('AI Analytics'),
            width: double.infinity,
          ),
        ],
      ),
    );
  }

  void _showProjectDetails(Map<String, dynamic> project) {
    showModalBottomSheet(
      context: context,
      isScrollControlled: true,
      backgroundColor: Colors.transparent,
      builder: (context) => Container(
        margin: const EdgeInsets.all(20),
        decoration: BoxDecoration(
          color: AppColors.surfaceCard,
          borderRadius: BorderRadius.circular(20),
          border: Border.all(color: AppColors.primaryBlue.withOpacity(0.3)),
        ),
        child: Padding(
          padding: const EdgeInsets.all(20),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Row(
                children: [
                  Container(
                    width: 50,
                    height: 50,
                    decoration: BoxDecoration(
                      gradient: LinearGradient(
                        colors: [
                          _getCategoryColor(project['category']).withOpacity(0.8),
                          _getCategoryColor(project['category']).withOpacity(0.4),
                        ],
                      ),
                      borderRadius: BorderRadius.circular(12),
                    ),
                    child: Icon(
                      _getCategoryIcon(project['category']),
                      color: Colors.white,
                      size: 24,
                    ),
                  ),
                  const SizedBox(width: 12),
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          project['title'],
                          style: GoogleFonts.poppins(
                            color: AppColors.textPrimary,
                            fontSize: 18,
                            fontWeight: FontWeight.w600,
                          ),
                        ),
                        Text(
                          project['category'],
                          style: GoogleFonts.inter(
                            color: AppColors.textSecondary,
                            fontSize: 14,
                          ),
                        ),
                      ],
                    ),
                  ),
                ],
              ),
              
              const SizedBox(height: 20),
              
              Text(
                'Description',
                style: GoogleFonts.poppins(
                  color: AppColors.textPrimary,
                  fontSize: 16,
                  fontWeight: FontWeight.w600,
                ),
              ),
              const SizedBox(height: 8),
              Text(
                project['description'],
                style: GoogleFonts.inter(
                  color: AppColors.textSecondary,
                  fontSize: 14,
                ),
              ),
              
              const SizedBox(height: 20),
              
              Row(
                children: [
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          'Progress',
                          style: GoogleFonts.poppins(
                            color: AppColors.textPrimary,
                            fontSize: 14,
                            fontWeight: FontWeight.w600,
                          ),
                        ),
                        const SizedBox(height: 4),
                        Text(
                          '${(project['progress'] * 100).toInt()}% Complete',
                          style: GoogleFonts.inter(
                            color: AppColors.textSecondary,
                            fontSize: 12,
                          ),
                        ),
                      ],
                    ),
                  ),
                  GradientButton(
                    text: 'View Details',
                    onPressed: () {
                      Navigator.pop(context);
                      _showFeatureComingSoon('Project Details');
                    },
                    width: 120,
                  ),
                ],
              ),
              
              const SizedBox(height: 20),
            ],
          ),
        ),
      ),
    );
  }

  void _showFeatureComingSoon(String featureName) {
    showDialog(
      context: context,
      builder: (context) => AlertDialog(
        backgroundColor: AppColors.surfaceCard,
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(20),
        ),
        title: Text(
          'Coming Soon',
          style: GoogleFonts.poppins(
            color: AppColors.textPrimary,
          ),
        ),
        content: Text(
          '$featureName feature is under development and will be available in the next update!',
          style: GoogleFonts.inter(
            color: AppColors.textSecondary,
          ),
        ),
        actions: [
          GradientButton(
            text: 'Got it!',
            onPressed: () => Navigator.pop(context),
            width: 100,
          ),
        ],
      ),
    );
  }

  void _showSettings() {
    showDialog(
      context: context,
      builder: (context) => AlertDialog(
        backgroundColor: AppColors.surfaceCard,
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(20),
        ),
        title: Text(
          'Settings',
          style: GoogleFonts.poppins(
            color: AppColors.textPrimary,
          ),
        ),
        content: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            ListTile(
              leading: const Icon(Iconsax.notification, color: AppColors.primaryBlue),
              title: Text(
                'Push Notifications',
                style: GoogleFonts.inter(color: AppColors.textPrimary),
              ),
              trailing: Switch(
                value: true,
                onChanged: (value) {},
                activeThumbColor: AppColors.primaryBlue,
              ),
            ),
            ListTile(
              leading: const Icon(Iconsax.security, color: AppColors.primaryBlue),
              title: Text(
                'Privacy Settings',
                style: GoogleFonts.inter(color: AppColors.textPrimary),
              ),
              onTap: () => _showFeatureComingSoon('Privacy Settings'),
            ),
            ListTile(
              leading: const Icon(Iconsax.info_circle, color: AppColors.primaryBlue),
              title: Text(
                'About App',
                style: GoogleFonts.inter(color: AppColors.textPrimary),
              ),
              onTap: () => _showFeatureComingSoon('App Information'),
            ),
          ],
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context),
            child: Text(
              'Close',
              style: GoogleFonts.inter(color: AppColors.textSecondary),
            ),
          ),
        ],
      ),
    );
  }

  // Helper Methods
  List<Map<String, dynamic>> _getRecentProjects() {
    return [
      {
        'title': 'AI Chatbot Platform',
        'category': 'AI/ML',
        'description': 'Advanced conversational AI with natural language processing and sentiment analysis for customer service automation.',
        'progress': 0.95,
      },
      {
        'title': 'Mobile Banking App',
        'category': 'Mobile',
        'description': 'Secure mobile banking application with biometric authentication and real-time transaction monitoring.',
        'progress': 0.92,
      },
      {
        'title': 'Predictive Analytics',
        'category': 'Data Science',
        'description': 'Machine learning models for business intelligence and predictive analytics dashboard.',
        'progress': 0.78,
      },
    ];
  }

  Color _getCategoryColor(String category) {
    switch (category) {
      case 'AI/ML':
        return AppColors.accentPurple;
      case 'Mobile':
        return AppColors.primaryBlue;
      case 'Data Science':
        return AppColors.accentGreen;
      case 'Web':
        return AppColors.accentYellow;
      case 'IoT':
        return AppColors.accentRed;
      default:
        return AppColors.primaryBlue;
    }
  }

  IconData _getCategoryIcon(String category) {
    switch (category) {
      case 'AI/ML':
        return Iconsax.cpu;
      case 'Mobile':
        return Iconsax.mobile;
      case 'Data Science':
        return Iconsax.chart;
      case 'Web':
        return Iconsax.global;
      case 'IoT':
        return Iconsax.home_hashtag;
      default:
        return Iconsax.code;
    }
  }
}

class AnimatedCountText extends StatefulWidget {
  final String value;
  final Animation<double> animation;

  const AnimatedCountText({
    super.key,
    required this.value,
    required this.animation,
  });

  @override
  State<AnimatedCountText> createState() => _AnimatedCountTextState();
}

class _AnimatedCountTextState extends State<AnimatedCountText> {
  @override
  Widget build(BuildContext context) {
    return AnimatedBuilder(
      animation: widget.animation,
      builder: (context, child) {
        return Text(
          widget.value,
          style: GoogleFonts.poppins(
            fontSize: 21,
            fontWeight: FontWeight.w700,
            color: AppColors.textPrimary,
          ),
        );
      },
    );
  }
}