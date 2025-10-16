// lib/features/agents/agents_screen.dart
import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:iconsax/iconsax.dart';
import '../../core/widgets/glass_card.dart';
import '../../core/widgets/gradient_button.dart';
import '../../data/models/agent_model.dart';
import '../../theme/colors.dart';
import 'codegenius_screen.dart';

class AgentsScreen extends StatefulWidget {
  const AgentsScreen({super.key});

  @override
  State<AgentsScreen> createState() => _AgentsScreenState();
}

class _AgentsScreenState extends State<AgentsScreen> with SingleTickerProviderStateMixin {
  late AnimationController _animationController;
  late Animation<double> _fadeAnimation;
  
  String _selectedCategory = 'All';
  final List<String> _categories = ['All', 'Chat', 'Code', 'Design', 'Data', 'Research'];
  
  final List<AgentModel> _agents = _getSampleAgents();

  @override
  void initState() {
    super.initState();
    _initializeAnimations();
  }

  void _initializeAnimations() {
    _animationController = AnimationController(
      duration: const Duration(milliseconds: 800),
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
    super.dispose();
  }

  List<AgentModel> get _filteredAgents {
    if (_selectedCategory == 'All') return _agents;
    return _agents.where((agent) => agent.category == _selectedCategory).toList();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: AppColors.primaryDark,
      body: AnimatedBuilder(
        animation: _animationController,
        builder: (context, child) {
          return CustomScrollView(
            physics: const BouncingScrollPhysics(),
            slivers: [
              SliverAppBar(
                expandedHeight: 180,
                backgroundColor: Colors.transparent,
                elevation: 0,
                flexibleSpace: FlexibleSpaceBar(
                  background: _buildHeader(),
                ),
              ),
              SliverToBoxAdapter(
                child: FadeTransition(
                  opacity: _fadeAnimation,
                  child: _buildCategoryFilter(),
                ),
              ),
              SliverToBoxAdapter(
                child: FadeTransition(
                  opacity: _fadeAnimation,
                  child: _buildStatsOverview(),
                ),
              ),
              SliverPadding(
                padding: const EdgeInsets.all(20),
                sliver: _buildAgentsList(),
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
              'AI Agents Hub',
              style: GoogleFonts.poppins(
                fontSize: 28,
                fontWeight: FontWeight.w700,
                color: AppColors.textPrimary,
              ),
            ),
            const SizedBox(height: 8),
            Text(
              'Interactive AI assistants for various tasks and domains',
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

  Widget _buildCategoryFilter() {
    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: 20),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            'Filter by Category',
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
                      gradient: isSelected ? Gradients.neonGradient : null,
                      color: isSelected ? null : AppColors.surfaceCard.withOpacity(0.6),
                      borderRadius: BorderRadius.circular(20),
                      border: Border.all(
                        color: isSelected ? Colors.transparent : AppColors.primaryBlue.withOpacity(0.3),
                      ),
                    ),
                    child: Row(
                      children: [
                        Icon(
                          _getCategoryIcon(category),
                          size: 16,
                          color: isSelected ? Colors.white : AppColors.textSecondary,
                        ),
                        const SizedBox(width: 6),
                        Text(
                          category,
                          style: GoogleFonts.inter(
                            color: isSelected ? Colors.white : AppColors.textSecondary,
                            fontSize: 12,
                            fontWeight: FontWeight.w500,
                          ),
                        ),
                      ],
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

  Widget _buildStatsOverview() {
    final activeAgents = _agents.where((agent) => agent.isActive).length;
    final totalRequests = _agents.fold(0, (sum, agent) => sum + agent.requestCount);
    final avgAccuracy = _agents.map((e) => e.accuracy).reduce((a, b) => a + b) / _agents.length;

    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: 20),
      child: GlassCard(
        padding: const EdgeInsets.all(20),
        child: Row(
          mainAxisAlignment: MainAxisAlignment.spaceAround,
          children: [
            _buildStatItem('Active Agents', '$activeAgents/${_agents.length}', Iconsax.cpu),
            _buildStatItem('Total Requests', '${totalRequests ~/ 1000}K+', Iconsax.activity),
            _buildStatItem('Avg Accuracy', '${(avgAccuracy * 100).toStringAsFixed(1)}%', Iconsax.chart_square),
          ],
        ),
      ),
    );
  }

  Widget _buildStatItem(String label, String value, IconData icon) {
    return Column(
      children: [
        Container(
          width: 50,
          height: 50,
          decoration: const BoxDecoration(
            gradient: Gradients.primaryGradient,
            shape: BoxShape.circle,
          ),
          child: Icon(icon, color: Colors.white, size: 20),
        ),
        const SizedBox(height: 8),
        Text(
          value,
          style: GoogleFonts.poppins(
            color: AppColors.textPrimary,
            fontSize: 16,
            fontWeight: FontWeight.w600,
          ),
        ),
        Text(
          label,
          style: GoogleFonts.inter(
            color: AppColors.textSecondary,
            fontSize: 10,
          ),
          textAlign: TextAlign.center,
        ),
      ],
    );
  }

  Widget _buildAgentsList() {
    final agents = _filteredAgents;
    
    return SliverList(
      delegate: SliverChildBuilderDelegate(
        (context, index) {
          final agent = agents[index];
          return Padding(
            padding: const EdgeInsets.only(bottom: 16),
            child: _buildAgentCard(agent, index),
          );
        },
        childCount: agents.length,
      ),
    );
  }

  Widget _buildAgentCard(AgentModel agent, int index) {
    return AnimatedContainer(
      duration: Duration(milliseconds: 300 + (index * 100)),
      child: GlassCard(
        padding: const EdgeInsets.all(20),
        child: Column(
          children: [
            Row(
              children: [
                // Agent Icon
                Container(
                  width: 60,
                  height: 60,
                  decoration: BoxDecoration(
                    gradient: LinearGradient(
                      colors: [
                        _getCategoryColor(agent.category).withOpacity(0.8),
                        _getCategoryColor(agent.category).withOpacity(0.4),
                      ],
                    ),
                    borderRadius: BorderRadius.circular(15),
                  ),
                  child: Icon(
                    _getCategoryIcon(agent.category),
                    color: Colors.white,
                    size: 28,
                  ),
                ),
                
                const SizedBox(width: 16),
                
                // Agent Info
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Row(
                        children: [
                          Text(
                            agent.name,
                            style: GoogleFonts.poppins(
                              color: AppColors.textPrimary,
                              fontSize: 18,
                              fontWeight: FontWeight.w600,
                            ),
                          ),
                          const Spacer(),
                          Container(
                            padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
                            decoration: BoxDecoration(
                              color: agent.isActive 
                                  ? AppColors.accentGreen.withOpacity(0.2)
                                  : AppColors.accentRed.withOpacity(0.2),
                              borderRadius: BorderRadius.circular(6),
                              border: Border.all(
                                color: agent.isActive 
                                    ? AppColors.accentGreen
                                    : AppColors.accentRed,
                              ),
                            ),
                            child: Text(
                              agent.isActive ? 'Online' : 'Offline',
                              style: GoogleFonts.inter(
                                color: agent.isActive ? AppColors.accentGreen : AppColors.accentRed,
                                fontSize: 10,
                                fontWeight: FontWeight.w500,
                              ),
                            ),
                          ),
                        ],
                      ),
                      
                      const SizedBox(height: 4),
                      
                      Text(
                        agent.category,
                        style: GoogleFonts.inter(
                          color: AppColors.textSecondary,
                          fontSize: 12,
                        ),
                      ),
                      
                      const SizedBox(height: 8),
                      
                      Text(
                        agent.description,
                        style: GoogleFonts.inter(
                          color: AppColors.textSecondary,
                          fontSize: 12,
                        ),
                        maxLines: 2,
                        overflow: TextOverflow.ellipsis,
                      ),
                    ],
                  ),
                ),
              ],
            ),
            
            const SizedBox(height: 16),
            
            // Capabilities
            Wrap(
              spacing: 8,
              runSpacing: 8,
              children: agent.capabilities.take(3).map((capability) {
                return Container(
                  padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
                  decoration: BoxDecoration(
                    color: AppColors.primaryBlue.withOpacity(0.1),
                    borderRadius: BorderRadius.circular(6),
                  ),
                  child: Text(
                    capability,
                    style: GoogleFonts.inter(
                      color: AppColors.primaryBlue,
                      fontSize: 10,
                    ),
                  ),
                );
              }).toList(),
            ),
            
            const SizedBox(height: 16),
            
            // Stats and Actions
            Row(
              children: [
                // Stats
                Expanded(
                  child: Row(
                    mainAxisAlignment: MainAxisAlignment.spaceAround,
                    children: [
                      _buildAgentStat('Accuracy', '${(agent.accuracy * 100).toStringAsFixed(1)}%'),
                      _buildAgentStat('Requests', '${agent.requestCount ~/ 1000}K'),
                      _buildAgentStat('Uptime', '99.8%'),
                    ],
                  ),
                ),
                
                const SizedBox(width: 16),
                
                // Action Buttons
                Column(
                  children: [
                    GradientButton(
                      text: 'Try Demo',
                      onPressed: () => _launchAgentDemo(agent),
                      width: 100,
                      height: 36,
                    ),
                    const SizedBox(height: 8),
                    GestureDetector(
                      onTap: () => _showAgentDetails(agent),
                      child: Container(
                        padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 6),
                        decoration: BoxDecoration(
                          color: AppColors.surfaceCard,
                          borderRadius: BorderRadius.circular(8),
                          border: Border.all(color: AppColors.textSecondary.withOpacity(0.3)),
                        ),
                        child: Text(
                          'Details',
                          style: GoogleFonts.inter(
                            color: AppColors.textSecondary,
                            fontSize: 10,
                            fontWeight: FontWeight.w500,
                          ),
                        ),
                      ),
                    ),
                  ],
                ),
              ],
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildAgentStat(String label, String value) {
    return Column(
      children: [
        Text(
          value,
          style: GoogleFonts.inter(
            color: AppColors.textPrimary,
            fontSize: 12,
            fontWeight: FontWeight.w600,
          ),
        ),
        Text(
          label,
          style: GoogleFonts.inter(
            color: AppColors.textSecondary,
            fontSize: 10,
          ),
        ),
      ],
    );
  }

  void _launchAgentDemo(AgentModel agent) {
    if (agent.name.toLowerCase() == 'codegenius') {
      Navigator.push(
        context,
        MaterialPageRoute(builder: (_) => const CodeGeniusScreen()),
      );
      return;
    }
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        content: Text('Launching ${agent.name} demo...'),
        backgroundColor: AppColors.primaryBlue,
      ),
    );
  }

  void _showAgentDetails(AgentModel agent) {
    showModalBottomSheet(
      context: context,
      isScrollControlled: true,
      backgroundColor: Colors.transparent,
      builder: (context) => _buildAgentDetailsSheet(agent),
    );
  }

  Widget _buildAgentDetailsSheet(AgentModel agent) {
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
                  width: 60,
                  height: 60,
                  decoration: BoxDecoration(
                    gradient: LinearGradient(
                      colors: [
                        _getCategoryColor(agent.category).withOpacity(0.8),
                        _getCategoryColor(agent.category).withOpacity(0.4),
                      ],
                    ),
                    borderRadius: BorderRadius.circular(15),
                  ),
                  child: Icon(
                    _getCategoryIcon(agent.category),
                    color: Colors.white,
                    size: 28,
                  ),
                ),
                const SizedBox(width: 16),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        agent.name,
                        style: GoogleFonts.poppins(
                          color: AppColors.textPrimary,
                          fontSize: 20,
                          fontWeight: FontWeight.w600,
                        ),
                      ),
                      Text(
                        agent.category,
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
              agent.description,
              style: GoogleFonts.inter(
                color: AppColors.textSecondary,
                fontSize: 14,
              ),
            ),
            
            const SizedBox(height: 20),
            
            Text(
              'Capabilities',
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
              children: agent.capabilities.map((capability) {
                return Container(
                  padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 6),
                  decoration: BoxDecoration(
                    color: AppColors.primaryBlue.withOpacity(0.1),
                    borderRadius: BorderRadius.circular(8),
                    border: Border.all(color: AppColors.primaryBlue.withOpacity(0.3)),
                  ),
                  child: Text(
                    capability,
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
                        'Performance Metrics',
                        style: GoogleFonts.poppins(
                          color: AppColors.textPrimary,
                          fontSize: 14,
                          fontWeight: FontWeight.w600,
                        ),
                      ),
                      const SizedBox(height: 8),
                      _buildMetricRow('Accuracy', '${(agent.accuracy * 100).toStringAsFixed(1)}%'),
                      _buildMetricRow('Total Requests', agent.requestCount.toString()),
                      _buildMetricRow('Status', agent.isActive ? 'Online' : 'Offline'),
                    ],
                  ),
                ),
                GradientButton(
                  text: 'Launch Demo',
                  onPressed: () => _launchAgentDemo(agent),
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

  Widget _buildMetricRow(String label, String value) {
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 4),
      child: Row(
        children: [
          Text(
            '$label: ',
            style: GoogleFonts.inter(
              color: AppColors.textSecondary,
              fontSize: 12,
            ),
          ),
          Text(
            value,
            style: GoogleFonts.inter(
              color: AppColors.textPrimary,
              fontSize: 12,
              fontWeight: FontWeight.w600,
            ),
          ),
        ],
      ),
    );
  }

  // Helper methods
  Color _getCategoryColor(String category) {
    switch (category) {
      case 'Chat':
        return AppColors.primaryBlue;
      case 'Code':
        return AppColors.accentGreen;
      case 'Design':
        return AppColors.accentPurple;
      case 'Data':
        return AppColors.accentYellow;
      case 'Research':
        return AppColors.accentRed;
      default:
        return AppColors.primaryBlue;
    }
  }

  IconData _getCategoryIcon(String category) {
    switch (category) {
      case 'Chat':
        return Iconsax.message_text;
      case 'Code':
        return Iconsax.code;
      case 'Design':
        return Iconsax.brush;
      case 'Data':
        return Iconsax.chart;
      case 'Research':
        return Iconsax.search_status;
      default:
        return Iconsax.cpu;
    }
  }

  static List<AgentModel> _getSampleAgents() {
    return [
      AgentModel(
        id: '1',
        name: 'CodeGenius',
        description: 'AI-powered code generation and debugging assistant that helps developers write better code faster with intelligent suggestions.',
        category: 'Code',
        icon: 'code',
        capabilities: ['Code Generation', 'Debugging', 'Code Review', 'Documentation'],
        status: 'Active',
        apiEndpoint: 'https://api.dagverse.com/codegenius',
        isActive: true,
        requestCount: 125000,
        accuracy: 0.94,
        createdAt: DateTime(2024, 1, 1),
        demoUrl: 'https://demo.dagverse.com/codegenius',
      ),
      AgentModel(
        id: '2',
        name: 'DesignBot',
        description: 'Creative AI that helps with UI/UX design suggestions, prototyping, and design system management.',
        category: 'Design',
        icon: 'design',
        capabilities: ['UI Suggestions', 'Prototyping', 'Color Theory', 'Layout Design'],
        status: 'Active',
        apiEndpoint: 'https://api.dagverse.com/designbot',
        isActive: true,
        requestCount: 89000,
        accuracy: 0.88,
        createdAt: DateTime(2024, 2, 1),
        demoUrl: 'https://demo.dagverse.com/designbot',
      ),
      AgentModel(
        id: '3',
        name: 'DataAnalyzer',
        description: 'Advanced analytics agent for data processing, insights generation, and predictive modeling.',
        category: 'Data',
        icon: 'analytics',
        capabilities: ['Data Analysis', 'Predictive Modeling', 'Visualization', 'ETL'],
        status: 'Active',
        apiEndpoint: 'https://api.dagverse.com/dataanalyzer',
        isActive: true,
        requestCount: 156000,
        accuracy: 0.96,
        createdAt: DateTime(2024, 1, 15),
        demoUrl: 'https://demo.dagverse.com/dataanalyzer',
      ),
      AgentModel(
        id: '4',
        name: 'ResearchAssistant',
        description: 'AI research companion that helps with literature review, data collection, and academic writing.',
        category: 'Research',
        icon: 'research',
        capabilities: ['Literature Review', 'Data Collection', 'Academic Writing', 'Citation'],
        status: 'Active',
        apiEndpoint: 'https://api.dagverse.com/research',
        isActive: true,
        requestCount: 67000,
        accuracy: 0.91,
        createdAt: DateTime(2024, 3, 1),
        demoUrl: 'https://demo.dagverse.com/research',
      ),
      AgentModel(
        id: '5',
        name: 'ChatMaster',
        description: 'Advanced conversational AI with multi-language support and contextual understanding.',
        category: 'Chat',
        icon: 'chat',
        capabilities: ['Multi-language', 'Context Memory', 'Sentiment Analysis', 'Task Automation'],
        status: 'Maintenance',
        apiEndpoint: 'https://api.dagverse.com/chatmaster',
        isActive: false,
        requestCount: 234000,
        accuracy: 0.93,
        createdAt: DateTime(2024, 1, 10),
        demoUrl: 'https://demo.dagverse.com/chatmaster',
      ),
    ];
  }
}