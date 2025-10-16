// lib/features/projects/projects_screen.dart
import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:iconsax/iconsax.dart';
import 'package:carousel_slider/carousel_slider.dart' as carousel;
import 'package:carousel_slider/carousel_controller.dart' as carctrl;
import '../../core/widgets/glass_card.dart';
import '../../core/widgets/gradient_button.dart';
import '../../data/models/project_model.dart';
import '../../theme/colors.dart';

class ProjectsScreen extends StatefulWidget {
  const ProjectsScreen({super.key});

  @override
  State<ProjectsScreen> createState() => _ProjectsScreenState();
}

class _ProjectsScreenState extends State<ProjectsScreen> with SingleTickerProviderStateMixin {
  late AnimationController _animationController;
  late Animation<double> _fadeAnimation;
  
  final TextEditingController _searchController = TextEditingController();
  String _selectedCategory = 'All';
  final List<String> _categories = ['All', 'AI/ML', 'Mobile', 'Web', 'Data Science', 'IoT'];
  
  int _currentCarouselIndex = 0;
  final carctrl.CarouselSliderController _carouselController = carctrl.CarouselSliderController();

  @override
  void initState() {
    super.initState();
    _initializeAnimations();
  }

  void _initializeAnimations() {
    _animationController = AnimationController(
      duration: const Duration(milliseconds: 1000),
      vsync: this,
    );
    
    _fadeAnimation = Tween<double>(begin: 0.0, end: 1.0).animate(
      CurvedAnimation(
        parent: _animationController,
        curve: Curves.easeInOut,
      ),
    );
    
    _animationController.forward();
  }

  @override
  void dispose() {
    _animationController.dispose();
    _searchController.dispose();
    super.dispose();
  }

  List<ProjectModel> get _filteredProjects {
    final projects = _getSampleProjects();
    if (_selectedCategory == 'All') return projects;
    
    return projects.where((project) => project.category == _selectedCategory).toList();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: Theme.of(context).scaffoldBackgroundColor,
      body: AnimatedBuilder(
        animation: _animationController,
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
                    icon: const Icon(Iconsax.search_normal_1),
                    onPressed: _showSearchDialog,
                  ),
                ],
              ),
              SliverToBoxAdapter(
                child: FadeTransition(
                  opacity: _fadeAnimation,
                  child: _buildFeaturedProjects(),
                ),
              ),
              SliverToBoxAdapter(
                child: FadeTransition(
                  opacity: _fadeAnimation,
                  child: _buildCategoryFilter(),
                ),
              ),
              SliverPadding(
                padding: const EdgeInsets.all(20),
                sliver: _buildProjectsGrid(),
              ),
            ],
          );
        },
      ),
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
            Text(
              'AI Projects Portfolio',
              style: GoogleFonts.poppins(
                fontSize: 28,
                fontWeight: FontWeight.w700,
                color: AppColors.textPrimary,
              ),
            ),
            const SizedBox(height: 8),
            Text(
              'Cutting-edge solutions powered by artificial intelligence',
              style: GoogleFonts.inter(
                fontSize: 14,
                color: AppColors.textSecondary,
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildFeaturedProjects() {
    final featuredProjects = _getSampleProjects().where((p) => p.progress >= 0.9).toList();
    
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Padding(
          padding: const EdgeInsets.symmetric(horizontal: 20),
          child: Text(
            'Featured Projects',
            style: GoogleFonts.poppins(
              fontSize: 20,
              fontWeight: FontWeight.w600,
              color: AppColors.textPrimary,
            ),
          ),
        ),
        const SizedBox(height: 16),
        carousel.CarouselSlider.builder(
          carouselController: _carouselController,
          options: carousel.CarouselOptions(
            height: 200,
            aspectRatio: 16/9,
            viewportFraction: 0.8,
            initialPage: 0,
            enableInfiniteScroll: true,
            reverse: false,
            autoPlay: true,
            autoPlayInterval: const Duration(seconds: 4),
            autoPlayAnimationDuration: const Duration(milliseconds: 800),
            autoPlayCurve: Curves.fastOutSlowIn,
            enlargeCenterPage: true,
            onPageChanged: (index, reason) {
              setState(() => _currentCarouselIndex = index);
            },
            scrollDirection: Axis.horizontal,
          ),
          itemCount: featuredProjects.length,
          itemBuilder: (context, index, realIndex) {
            final project = featuredProjects[index];
            return _buildFeaturedProjectCard(project, index);
          },
        ),
        const SizedBox(height: 16),
        Row(
          mainAxisAlignment: MainAxisAlignment.center,
          children: featuredProjects.asMap().entries.map((entry) {
            return GestureDetector(
              onTap: () => _carouselController.animateToPage(entry.key),
              child: Container(
                width: 8,
                height: 8,
                margin: const EdgeInsets.symmetric(horizontal: 4),
                decoration: BoxDecoration(
                  shape: BoxShape.circle,
                  color: _currentCarouselIndex == entry.key
                      ? AppColors.primaryBlue
                      : AppColors.textSecondary.withOpacity(0.4),
                ),
              ),
            );
          }).toList(),
        ),
        const SizedBox(height: 30),
      ],
    );
  }

  Widget _buildFeaturedProjectCard(ProjectModel project, int index) {
    return AnimatedContainer(
      duration: const Duration(milliseconds: 300),
      margin: const EdgeInsets.symmetric(horizontal: 8),
      child: GlassCard(
        padding: const EdgeInsets.all(0),
        borderRadius: 20,
        child: Stack(
          children: [
            // Background with gradient
            Container(
              decoration: BoxDecoration(
                gradient: LinearGradient(
                  colors: [
                    _getCategoryColor(project.category).withOpacity(0.8),
                    _getCategoryColor(project.category).withOpacity(0.4),
                  ],
                  begin: Alignment.topLeft,
                  end: Alignment.bottomRight,
                ),
                borderRadius: BorderRadius.circular(20),
              ),
            ),
            
            // Content
            Padding(
              padding: const EdgeInsets.all(20),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                mainAxisAlignment: MainAxisAlignment.start,
                children: [
                  // Top row: icon + progress
                  Row(
                    children: [
                      Container(
                        padding: const EdgeInsets.all(8),
                        decoration: BoxDecoration(
                          color: Colors.white.withOpacity(0.2),
                          borderRadius: BorderRadius.circular(12),
                        ),
                        child: Icon(
                          _getCategoryIcon(project.category),
                          color: Colors.white,
                          size: 20,
                        ),
                      ),
                      const Spacer(),
                      Container(
                        padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 6),
                        decoration: BoxDecoration(
                          color: Colors.white.withOpacity(0.2),
                          borderRadius: BorderRadius.circular(12),
                        ),
                        child: Text(
                          '${(project.progress * 100).toInt()}%',
                          style: GoogleFonts.inter(
                            color: Colors.white,
                            fontSize: 12,
                            fontWeight: FontWeight.w600,
                          ),
                        ),
                      ),
                    ],
                  ),

                  const SizedBox(height: 8),

                  // Middle: title + description (flexible)
                  Expanded(
                    child: Column(
                      mainAxisAlignment: MainAxisAlignment.center,
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          project.title,
                          style: GoogleFonts.poppins(
                            color: Colors.white,
                            fontSize: 18,
                            fontWeight: FontWeight.w600,
                          ),
                          maxLines: 1,
                          overflow: TextOverflow.ellipsis,
                        ),
                        const SizedBox(height: 4),
                        Text(
                          project.description,
                          style: GoogleFonts.inter(
                            color: Colors.white.withOpacity(0.8),
                            fontSize: 12,
                          ),
                          maxLines: 2,
                          overflow: TextOverflow.ellipsis,
                        ),
                      ],
                    ),
                  ),

                  const SizedBox(height: 8),

                  // Bottom: tags + arrow
                  Row(
                    children: [
                      Expanded(
                        child: Wrap(
                          spacing: 8,
                          children: project.technologies.take(2).map((tech) {
                            return Container(
                              padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
                              decoration: BoxDecoration(
                                color: Colors.white.withOpacity(0.2),
                                borderRadius: BorderRadius.circular(8),
                              ),
                              child: Text(
                                tech,
                                style: GoogleFonts.inter(
                                  color: Colors.white,
                                  fontSize: 10,
                                ),
                              ),
                            );
                          }).toList(),
                        ),
                      ),
                      Container(
                        width: 40,
                        height: 40,
                        decoration: BoxDecoration(
                          color: Colors.white.withOpacity(0.2),
                          shape: BoxShape.circle,
                        ),
                        child: const Icon(
                          Iconsax.arrow_right_3,
                          color: Colors.white,
                          size: 20,
                        ),
                      ),
                    ],
                  ),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildCategoryFilter() {
    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: 20),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            'Categories',
            style: GoogleFonts.poppins(
              fontSize: 18,
              fontWeight: FontWeight.w600,
              color: AppColors.textPrimary,
            ),
          ),
          const SizedBox(height: 12),
          SizedBox(
            height: 40,
            child: ListView.separated(
              scrollDirection: Axis.horizontal,
              itemCount: _categories.length,
              separatorBuilder: (context, index) => const SizedBox(width: 8),
              itemBuilder: (context, index) {
                final category = _categories[index];
                final isSelected = _selectedCategory == category;
                
                return GestureDetector(
                  onTap: () => setState(() => _selectedCategory = category),
                  child: AnimatedContainer(
                    duration: const Duration(milliseconds: 300),
                    padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
                    decoration: BoxDecoration(
                      gradient: isSelected ? Gradients.primaryGradient : null,
                      color: isSelected ? null : AppColors.surfaceCard.withOpacity(0.6),
                      borderRadius: BorderRadius.circular(20),
                      border: Border.all(
                        color: isSelected ? Colors.transparent : AppColors.primaryBlue.withOpacity(0.3),
                      ),
                    ),
                    child: Text(
                      category,
                      style: GoogleFonts.inter(
                        color: isSelected ? Colors.white : AppColors.textSecondary,
                        fontSize: 12,
                        fontWeight: FontWeight.w500,
                      ),
                    ),
                  ),
                );
              },
            ),
          ),
          const SizedBox(height: 30),
        ],
      ),
    );
  }

  Widget _buildProjectsGrid() {
    final projects = _filteredProjects;
    // Prevent RenderFlex overflow on narrow screens by explicitly increasing
    // the tile height instead of relying on a fixed childAspectRatio.
    final width = MediaQuery.of(context).size.width;
    final isNarrow = width < 500;
    // Give a little more height on very narrow devices to avoid bottom overflows
    final double mainExtent = isNarrow ? 370 : 300;

    return SliverGrid(
      gridDelegate: SliverGridDelegateWithFixedCrossAxisCount(
        crossAxisCount: 2,
        crossAxisSpacing: 16,
        mainAxisSpacing: 16,
        mainAxisExtent: mainExtent,
      ),
      delegate: SliverChildBuilderDelegate(
        (context, index) {
          final project = projects[index];
          return _buildProjectCard(project, index);
        },
        childCount: projects.length,
      ),
    );
  }

  Widget _buildProjectCard(ProjectModel project, int index) {
    return AnimatedContainer(
      duration: Duration(milliseconds: 300 + (index * 100)),
      child: GlassCard(
  padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 12),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            // Project Icon and Status
            Row(
              children: [
                Container(
                  width: 40,
                  height: 40,
                  decoration: BoxDecoration(
                    gradient: LinearGradient(
                      colors: [
                        _getCategoryColor(project.category).withOpacity(0.8),
                        _getCategoryColor(project.category).withOpacity(0.4),
                      ],
                    ),
                    borderRadius: BorderRadius.circular(10),
                  ),
                  child: Icon(
                    _getCategoryIcon(project.category),
                    color: Colors.white,
                    size: 20,
                  ),
                ),
                const Spacer(),
                Container(
                  padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
                  decoration: BoxDecoration(
                    color: _getStatusColor(project.status).withOpacity(0.2),
                    borderRadius: BorderRadius.circular(6),
                    border: Border.all(
                      color: _getStatusColor(project.status).withOpacity(0.5),
                    ),
                  ),
                  child: Text(
                    project.status,
                    style: GoogleFonts.inter(
                      color: _getStatusColor(project.status),
                      fontSize: 10,
                      fontWeight: FontWeight.w500,
                    ),
                  ),
                ),
              ],
            ),
            
            const SizedBox(height: 12),
            
            // Project Title
            Text(
              project.title,
              style: GoogleFonts.inter(
                color: AppColors.textPrimary,
                fontSize: 14,
                fontWeight: FontWeight.w600,
              ),
              maxLines: 1,
              overflow: TextOverflow.ellipsis,
            ),
            
            const SizedBox(height: 8),
            
            // Project Description
            Text(
              project.description,
              style: GoogleFonts.inter(
                color: AppColors.textSecondary,
                fontSize: 12,
              ),
              maxLines: 2,
              overflow: TextOverflow.ellipsis,
            ),
            
            const SizedBox(height: 8),
            
            // Technologies
            Wrap(
              spacing: 6,
              runSpacing: 6,
              children: project.technologies.take(2).map((tech) {
                return Container(
                  padding: const EdgeInsets.symmetric(horizontal: 6, vertical: 2),
                  decoration: BoxDecoration(
                    color: AppColors.primaryBlue.withOpacity(0.1),
                    borderRadius: BorderRadius.circular(4),
                  ),
                  child: Text(
                    tech,
                    style: GoogleFonts.inter(
                      color: AppColors.primaryBlue,
                      fontSize: 10,
                    ),
                  ),
                );
              }).toList(),
            ),
            
            const SizedBox(height: 8),
            
            // Progress and Action
            Column(
              children: [
                SizedBox(
                  height: 6,
                  child: LinearProgressIndicator(
                  value: project.progress,
                  backgroundColor: AppColors.surfaceCard,
                  valueColor: AlwaysStoppedAnimation<Color>(
                    _getCategoryColor(project.category),
                  ),
                  borderRadius: BorderRadius.circular(10),
                )),
                const SizedBox(height: 6),
                GestureDetector(
                  onTap: () => _showProjectDetails(project),
                  child: Container(
                    width: double.infinity,
                    padding: const EdgeInsets.symmetric(vertical: 8),
                    decoration: BoxDecoration(
                      color: AppColors.primaryBlue.withOpacity(0.1),
                      borderRadius: BorderRadius.circular(8),
                      border: Border.all(
                        color: AppColors.primaryBlue.withOpacity(0.3),
                      ),
                    ),
                    child: Center(
                      child: Text(
                        'View Details',
                        style: GoogleFonts.inter(
                          color: AppColors.primaryBlue,
                          fontSize: 12,
                          fontWeight: FontWeight.w500,
                        ),
                      ),
                    ),
                  ),
                ),
              ],
            ),
          ],
        ),
      ),
    );
  }

  void _showSearchDialog() {
    showDialog(
      context: context,
      builder: (context) => AlertDialog(
        backgroundColor: AppColors.surfaceCard,
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(20),
        ),
        title: Text(
          'Search Projects',
          style: GoogleFonts.poppins(
            color: AppColors.textPrimary,
          ),
        ),
        content: TextField(
          controller: _searchController,
          decoration: InputDecoration(
            hintText: 'Enter project name or technology...',
            hintStyle: GoogleFonts.inter(color: AppColors.textSecondary),
            border: OutlineInputBorder(
              borderRadius: BorderRadius.circular(12),
            ),
          ),
          style: GoogleFonts.inter(color: AppColors.textPrimary),
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context),
            child: Text('Cancel', style: GoogleFonts.inter(color: AppColors.textSecondary)),
          ),
          GradientButton(
            text: 'Search',
            onPressed: () {
              // Implement search functionality
              Navigator.pop(context);
            },
            width: 100,
          ),
        ],
      ),
    );
  }

  void _showProjectDetails(ProjectModel project) {
    showModalBottomSheet(
      context: context,
      isScrollControlled: true,
      backgroundColor: Colors.transparent,
      builder: (context) => _buildProjectDetailsSheet(project),
    );
  }

  Widget _buildProjectDetailsSheet(ProjectModel project) {
    return Container(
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
                        _getCategoryColor(project.category).withOpacity(0.8),
                        _getCategoryColor(project.category).withOpacity(0.4),
                      ],
                    ),
                    borderRadius: BorderRadius.circular(12),
                  ),
                  child: Icon(
                    _getCategoryIcon(project.category),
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
                        project.title,
                        style: GoogleFonts.poppins(
                          color: AppColors.textPrimary,
                          fontSize: 18,
                          fontWeight: FontWeight.w600,
                        ),
                      ),
                      Text(
                        project.category,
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
              project.description,
              style: GoogleFonts.inter(
                color: AppColors.textSecondary,
                fontSize: 14,
              ),
            ),
            
            const SizedBox(height: 20),
            
            Text(
              'Technologies',
              style: GoogleFonts.poppins(
                color: AppColors.textPrimary,
                fontSize: 16,
                fontWeight: FontWeight.w600,
              ),
            ),
            const SizedBox(height: 8),
            Wrap(
              spacing: 8,
              runSpacing: 8,
              children: project.technologies.map((tech) {
                return Container(
                  padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 6),
                  decoration: BoxDecoration(
                    color: AppColors.primaryBlue.withOpacity(0.1),
                    borderRadius: BorderRadius.circular(8),
                    border: Border.all(color: AppColors.primaryBlue.withOpacity(0.3)),
                  ),
                  child: Text(
                    tech,
                    style: GoogleFonts.inter(
                      color: AppColors.primaryBlue,
                      fontSize: 12,
                    ),
                  ),
                );
              }).toList(),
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
                        '${(project.progress * 100).toInt()}% Complete',
                        style: GoogleFonts.inter(
                          color: AppColors.textSecondary,
                          fontSize: 12,
                        ),
                      ),
                    ],
                  ),
                ),
                GradientButton(
                  text: 'Visit Project',
                  onPressed: () {
                    // Launch project URL
                  },
                  width: 120,
                ),
              ],
            ),
            
            const SizedBox(height: 20),
          ],
        ),
      ),
    );
  }

  // Helper methods
  Color _getCategoryColor(String category) {
    switch (category) {
      case 'AI/ML':
        return AppColors.accentPurple;
      case 'Mobile':
        return AppColors.primaryBlue;
      case 'Web':
        return AppColors.accentGreen;
      case 'Data Science':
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
      case 'Web':
        return Iconsax.global;
      case 'Data Science':
        return Iconsax.chart;
      case 'IoT':
        return Iconsax.home_hashtag;
      default:
        return Iconsax.code;
    }
  }

  Color _getStatusColor(String status) {
    switch (status) {
      case 'Completed':
        return AppColors.accentGreen;
      case 'In Progress':
        return AppColors.accentYellow;
      case 'Planning':
        return AppColors.primaryBlue;
      default:
        return AppColors.textSecondary;
    }
  }

  List<ProjectModel> _getSampleProjects() {
    return [
      ProjectModel(
        id: '1',
        title: 'AI Chatbot Platform',
        description: 'Advanced conversational AI with natural language processing and sentiment analysis',
        category: 'AI/ML',
        imageUrl: '',
        technologies: ['Python', 'TensorFlow', 'NLP', 'FastAPI'],
        progress: 0.95,
        startDate: DateTime(2024, 1, 1),
        endDate: DateTime(2024, 6, 1),
        status: 'Completed',
        client: 'TechCorp Inc.',
        projectUrl: 'https://example.com/chatbot',
      ),
      ProjectModel(
        id: '2',
        title: 'Mobile Banking App',
        description: 'Secure mobile banking application with biometric authentication',
        category: 'Mobile',
        imageUrl: '',
        technologies: ['Flutter', 'Dart', 'Firebase', 'REST API'],
        progress: 0.92,
        startDate: DateTime(2024, 2, 1),
        endDate: null,
        status: 'In Progress',
        client: 'FinanceBank',
        projectUrl: 'https://example.com/banking',
      ),
      ProjectModel(
        id: '3',
        title: 'Predictive Analytics Dashboard',
        description: 'Real-time business intelligence with machine learning predictions',
        category: 'Data Science',
        imageUrl: '',
        technologies: ['Python', 'Scikit-learn', 'React', 'D3.js'],
        progress: 0.78,
        startDate: DateTime(2024, 3, 1),
        endDate: null,
        status: 'In Progress',
        client: 'DataInsights Co.',
        projectUrl: 'https://example.com/analytics',
      ),
      ProjectModel(
        id: '4',
        title: 'Smart Home IoT System',
        description: 'Internet of Things platform for home automation and energy management',
        category: 'IoT',
        imageUrl: '',
        technologies: ['C++', 'Arduino', 'MQTT', 'Node.js'],
        progress: 0.85,
        startDate: DateTime(2024, 1, 15),
        endDate: null,
        status: 'In Progress',
        client: 'SmartLiving Inc.',
        projectUrl: 'https://example.com/smarthome',
      ),
      ProjectModel(
        id: '5',
        title: 'E-commerce AI Recommender',
        description: 'Machine learning system for personalized product recommendations',
        category: 'AI/ML',
        imageUrl: '',
        technologies: ['Python', 'PyTorch', 'Redis', 'Docker'],
        progress: 0.65,
        startDate: DateTime(2024, 4, 1),
        endDate: null,
        status: 'In Progress',
        client: 'ShopGlobal',
        projectUrl: 'https://example.com/recommender',
      ),
      ProjectModel(
        id: '6',
        title: 'Healthcare Analytics Platform',
        description: 'Data analytics platform for healthcare providers with predictive models',
        category: 'Data Science',
        imageUrl: '',
        technologies: ['R', 'Shiny', 'PostgreSQL', 'Tableau'],
        progress: 0.45,
        startDate: DateTime(2024, 5, 1),
        endDate: null,
        status: 'Planning',
        client: 'HealthCare Plus',
        projectUrl: 'https://example.com/healthcare',
      ),
    ];
  }
}