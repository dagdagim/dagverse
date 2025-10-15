// lib/data/models/project_model.dart
class ProjectModel {
  final String id;
  final String title;
  final String description;
  final String category;
  final String imageUrl;
  final List<String> technologies;
  final double progress;
  final DateTime startDate;
  final DateTime? endDate;
  final String status;
  final String client;
  final String projectUrl;

  ProjectModel({
    required this.id,
    required this.title,
    required this.description,
    required this.category,
    required this.imageUrl,
    required this.technologies,
    required this.progress,
    required this.startDate,
    this.endDate,
    required this.status,
    required this.client,
    required this.projectUrl,
  });

  factory ProjectModel.fromJson(Map<String, dynamic> json) {
    return ProjectModel(
      id: json['id'],
      title: json['title'],
      description: json['description'],
      category: json['category'],
      imageUrl: json['imageUrl'],
      technologies: List<String>.from(json['technologies']),
      progress: json['progress']?.toDouble() ?? 0.0,
      startDate: DateTime.parse(json['startDate']),
      endDate: json['endDate'] != null ? DateTime.parse(json['endDate']) : null,
      status: json['status'],
      client: json['client'],
      projectUrl: json['projectUrl'],
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'id': id,
      'title': title,
      'description': description,
      'category': category,
      'imageUrl': imageUrl,
      'technologies': technologies,
      'progress': progress,
      'startDate': startDate.toIso8601String(),
      'endDate': endDate?.toIso8601String(),
      'status': status,
      'client': client,
      'projectUrl': projectUrl,
    };
  }
}