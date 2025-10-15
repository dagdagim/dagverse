// lib/core/constants/app_constants.dart
class AppConstants {
  // App Information
  static const String appName = 'Dagverse';
  static const String appVersion = '1.0.0';
  static const String appDescription = 'Your Universe of AI Innovation';
  
  // API Endpoints
  static const String baseUrl = 'https://api.dagverse.com';
  static const String chatEndpoint = '$baseUrl/chat';
  static const String projectsEndpoint = '$baseUrl/projects';
  static const String agentsEndpoint = '$baseUrl/agents';
  
  // Animation Durations
  static const Duration pageTransitionDuration = Duration(milliseconds: 300);
  static const Duration buttonAnimationDuration = Duration(milliseconds: 200);
  static const Duration shimmerDuration = Duration(milliseconds: 1000);
  
  // Design Constants
  static const double defaultBorderRadius = 16.0;
  static const double cardElevation = 2.0;
  static const double appBarElevation = 0.0;
  
  // Storage Keys
  static const String themeKey = 'theme_preference';
  static const String notificationsKey = 'notifications_preference';
  static const String firstLaunchKey = 'first_launch';
  static const String userTokenKey = 'user_token';
  
  // Notification Channels
  static const String mainChannel = 'dagverse_main';
  static const String updatesChannel = 'dagverse_updates';
  static const String chatChannel = 'dagverse_chat';
}

class AppRoutes {
  static const String splash = '/splash';
  static const String home = '/home';
  static const String projects = '/projects';
  static const String agents = '/agents';
  static const String about = '/about';
  static const String contact = '/contact';
  static const String chat = '/chat';
  static const String settings = '/settings';
}

class AppStrings {
  // Common Strings
  static const String loading = 'Loading...';
  static const String error = 'Error';
  static const String success = 'Success';
  static const String retry = 'Retry';
  static const String cancel = 'Cancel';
  static const String confirm = 'Confirm';
  static const String save = 'Save';
  static const String delete = 'Delete';
  
  // App Specific Strings
  static const String welcomeMessage = 'Welcome to Dagverse AI Innovation Hub';
  static const String missionStatement = 'Your Universe of AI Innovation';
  static const String companyDescription = 'We specialize in creating cutting-edge AI solutions that transform businesses and enhance human capabilities.';
  
  // Feature Descriptions
  static const String projectsDescription = 'Explore our portfolio of innovative AI projects and solutions';
  static const String agentsDescription = 'Interact with our intelligent AI agents for various tasks';
  static const String aboutDescription = 'Learn about our mission, team, and values';
  static const String contactDescription = 'Get in touch with our AI experts';
}