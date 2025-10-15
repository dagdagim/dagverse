// lib/data/models/agent_model.dart
class AgentModel {
  final String id;
  final String name;
  final String description;
  final String category;
  final String icon;
  final List<String> capabilities;
  final String status;
  final String apiEndpoint;
  final bool isActive;
  final int requestCount;
  final double accuracy;
  final DateTime createdAt;
  final String demoUrl;

  AgentModel({
    required this.id,
    required this.name,
    required this.description,
    required this.category,
    required this.icon,
    required this.capabilities,
    required this.status,
    required this.apiEndpoint,
    required this.isActive,
    required this.requestCount,
    required this.accuracy,
    required this.createdAt,
    required this.demoUrl,
  });

  factory AgentModel.fromJson(Map<String, dynamic> json) {
    return AgentModel(
      id: json['id'],
      name: json['name'],
      description: json['description'],
      category: json['category'],
      icon: json['icon'],
      capabilities: List<String>.from(json['capabilities']),
      status: json['status'],
      apiEndpoint: json['apiEndpoint'],
      isActive: json['isActive'],
      requestCount: json['requestCount'],
      accuracy: json['accuracy']?.toDouble() ?? 0.0,
      createdAt: DateTime.parse(json['createdAt']),
      demoUrl: json['demoUrl'],
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'id': id,
      'name': name,
      'description': description,
      'category': category,
      'icon': icon,
      'capabilities': capabilities,
      'status': status,
      'apiEndpoint': apiEndpoint,
      'isActive': isActive,
      'requestCount': requestCount,
      'accuracy': accuracy,
      'createdAt': createdAt.toIso8601String(),
      'demoUrl': demoUrl,
    };
  }
}