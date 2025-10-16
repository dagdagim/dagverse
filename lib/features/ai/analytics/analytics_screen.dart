// lib/features/analytics/analytics_screen.dart
import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:iconsax/iconsax.dart';
import 'package:syncfusion_flutter_charts/charts.dart';
import '../../../core/widgets/glass_card.dart';
import '../../../theme/colors.dart';

class AnalyticsScreen extends StatefulWidget {
  const AnalyticsScreen({super.key});

  @override
  State<AnalyticsScreen> createState() => _AnalyticsScreenState();
}

class _AnalyticsScreenState extends State<AnalyticsScreen> {
  String _selectedTimeRange = '7d';
  final List<String> _timeRanges = ['24h', '7d', '30d', '90d'];

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: Theme.of(context).scaffoldBackgroundColor,
      appBar: AppBar(
        title: Text('AI Analytics (Last $_selectedTimeRange)', style: GoogleFonts.poppins()),
        backgroundColor: Colors.transparent,
        elevation: 0,
        actions: [
          PopupMenuButton<String>(
            onSelected: (value) => setState(() => _selectedTimeRange = value),
            itemBuilder: (context) => _timeRanges.map((range) {
              return PopupMenuItem(
                value: range,
                child: Text('Last $range'),
              );
            }).toList(),
          ),
        ],
      ),
      body: SingleChildScrollView(
        padding: const EdgeInsets.all(20),
        child: Column(
          children: [
            // Key Metrics
            GridView.count(
              shrinkWrap: true,
              crossAxisCount: 2,
              crossAxisSpacing: 16,
              mainAxisSpacing: 16,
              children: [
                _buildMetricCard(
                  'Total API Calls',
                  '1.2M',
                  Iconsax.activity,
                  AppColors.primaryBlue,
                  '+12% from last week',
                ),
                _buildMetricCard(
                  'Success Rate',
                  '99.8%',
                  Iconsax.tick_circle,
                  AppColors.accentGreen,
                  '+0.2% improvement',
                ),
                _buildMetricCard(
                  'Avg Response Time',
                  '128ms',
                  Iconsax.clock,
                  AppColors.accentYellow,
                  '-15ms faster',
                ),
                _buildMetricCard(
                  'Active Users',
                  '2.4K',
                  Iconsax.profile_2user,
                  AppColors.accentPurple,
                  '+300 new users',
                ),
              ],
            ),

            const SizedBox(height: 20),

            // Usage Chart
            GlassCard(
              padding: const EdgeInsets.all(24),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    'API Usage Trend',
                    style: GoogleFonts.poppins(
                      color: AppColors.textPrimary,
                      fontSize: 18,
                      fontWeight: FontWeight.w600,
                    ),
                  ),
                  const SizedBox(height: 16),
                  SizedBox(
                    height: 200,
                    child: SfCartesianChart(
                      enableAxisAnimation: false,
                      plotAreaBackgroundColor: Colors.transparent,
                      primaryXAxis: CategoryAxis(
                        labelStyle: GoogleFonts.inter(color: AppColors.textSecondary),
                      ),
                      primaryYAxis: NumericAxis(
                        labelStyle: GoogleFonts.inter(color: AppColors.textSecondary),
                      ),
                      series: <LineSeries<ChartData, String>>[
                        LineSeries<ChartData, String>(
                          dataSource: _getChartData(),
                          xValueMapper: (ChartData data, _) => data.x,
                          yValueMapper: (ChartData data, _) => data.y,
                          color: AppColors.primaryBlue,
                          width: 3,
                          markerSettings: const MarkerSettings(isVisible: true),
                        ),
                      ],
                    ),
                  ),
                ],
              ),
            ),

            const SizedBox(height: 20),

            // Model Performance
            GlassCard(
              padding: const EdgeInsets.all(24),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    'Model Performance',
                    style: GoogleFonts.poppins(
                      color: AppColors.textPrimary,
                      fontSize: 18,
                      fontWeight: FontWeight.w600,
                    ),
                  ),
                  const SizedBox(height: 16),
                  _buildPerformanceRow('ChatGPT-4', '98.2%', AppColors.accentGreen),
                  _buildPerformanceRow('CodeGenius', '96.5%', AppColors.accentGreen),
                  _buildPerformanceRow('Vision AI', '94.8%', AppColors.accentYellow),
                  _buildPerformanceRow('Speech2Text', '92.1%', AppColors.accentYellow),
                ],
              ),
            ),

            const SizedBox(height: 20),

            // Error Analysis
            GlassCard(
              padding: const EdgeInsets.all(24),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    'Error Analysis',
                    style: GoogleFonts.poppins(
                      color: AppColors.textPrimary,
                      fontSize: 18,
                      fontWeight: FontWeight.w600,
                    ),
                  ),
                  const SizedBox(height: 16),
                  SizedBox(
                    height: 150,
                    child: SfCircularChart(
                      enableMultiSelection: false,
                      palette: const [
                        AppColors.accentRed,
                        AppColors.accentYellow,
                        AppColors.primaryBlue,
                        AppColors.accentGreen,
                      ],
                      series: <CircularSeries>[
                        DoughnutSeries<ChartData, String>(
                          dataSource: _getErrorData(),
                          xValueMapper: (ChartData data, _) => data.x,
                          yValueMapper: (ChartData data, _) => data.y,
                          dataLabelSettings: const DataLabelSettings(isVisible: true),
                        ),
                      ],
                    ),
                  ),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildMetricCard(String title, String value, IconData icon, Color color, String subtitle) {
    return GlassCard(
      padding: const EdgeInsets.all(16),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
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
              const Spacer(),
              Text(
                value,
                style: GoogleFonts.poppins(
                  color: AppColors.textPrimary,
                  fontSize: 20,
                  fontWeight: FontWeight.w700,
                ),
              ),
            ],
          ),
          const SizedBox(height: 12),
          Text(
            title,
            style: GoogleFonts.inter(
              color: AppColors.textPrimary,
              fontWeight: FontWeight.w600,
            ),
          ),
          Text(
            subtitle,
            style: GoogleFonts.inter(
              color: AppColors.textSecondary,
              fontSize: 12,
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildPerformanceRow(String model, String accuracy, Color color) {
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 8),
      child: Row(
        children: [
          Expanded(
            child: Text(
              model,
              style: GoogleFonts.inter(
                color: AppColors.textPrimary,
                fontWeight: FontWeight.w500,
              ),
            ),
          ),
          Container(
            padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 6),
            decoration: BoxDecoration(
              color: color.withOpacity(0.2),
              borderRadius: BorderRadius.circular(12),
              border: Border.all(color: color),
            ),
            child: Text(
              accuracy,
              style: GoogleFonts.inter(
                color: color,
                fontSize: 12,
                fontWeight: FontWeight.w600,
              ),
            ),
          ),
        ],
      ),
    );
  }

  List<ChartData> _getChartData() {
    return [
      ChartData('Mon', 1200.0),
      ChartData('Tue', 1800.0),
      ChartData('Wed', 1500.0),
      ChartData('Thu', 2200.0),
      ChartData('Fri', 1900.0),
      ChartData('Sat', 1400.0),
      ChartData('Sun', 1600.0),
    ];
  }

  List<ChartData> _getErrorData() {
    return [
      ChartData('Network', 35.0),
      ChartData('Timeout', 25.0),
      ChartData('Invalid Input', 20.0),
      ChartData('Server Error', 20.0),
    ];
  }
}

class ChartData {
  final String x;
  final double y;

  ChartData(this.x, this.y);
}