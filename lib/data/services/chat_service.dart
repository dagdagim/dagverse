// lib/data/services/chat_service.dart
import '../models/chat_model.dart';

class ChatService {

  static Future<ChatMessage> sendMessage({
    required String message,
    required String sessionId,
    required List<ChatMessage> history,
  }) async {
    try {
      // Simulate API call - replace with actual API integration
      await Future.delayed(const Duration(seconds: 2));

      // For demo purposes, return a simulated response
      return _generateAIResponse(message, sessionId);
    } catch (e) {
      throw Exception('Failed to send message: $e');
    }
  }

  static ChatMessage _generateAIResponse(String userMessage, String sessionId) {
    final responses = {
      'hello': 'Hello! I\'m Dagverse AI Assistant. How can I help you with your AI project today?',
      'hi': 'Hi there! I\'m excited to help you explore AI solutions. What are you working on?',
      'project': 'I can help you with various AI projects including machine learning, natural language processing, computer vision, and more. What specific area are you interested in?',
      'price': 'Our AI solutions are customized based on project requirements. Could you share more details about your project so I can provide accurate pricing?',
      'timeline': 'Project timelines vary based on complexity. Simple AI models might take 2-4 weeks, while complex systems could take 3-6 months. What\'s your deadline?',
      'machine learning': 'Great choice! We specialize in machine learning solutions including predictive models, recommendation systems, and anomaly detection. What specific problem are you trying to solve?',
      'nlp': 'Natural Language Processing is one of our strengths! We can help with chatbots, sentiment analysis, text classification, and more. What language processing task do you need?',
      'computer vision': 'Excellent! Our computer vision expertise includes object detection, image classification, facial recognition, and medical imaging. What type of visual data are you working with?',
      'default': 'That sounds interesting! At Dagverse, we specialize in creating custom AI solutions tailored to your specific needs. Could you provide more details about your project requirements?',
    };

    final lowerMessage = userMessage.toLowerCase();
    String response = responses['default']!;

    for (final key in responses.keys) {
      if (lowerMessage.contains(key)) {
        response = responses[key]!;
        break;
      }
    }

    return ChatMessage(
      id: DateTime.now().millisecondsSinceEpoch.toString(),
      content: response,
      timestamp: DateTime.now(),
      isUser: false,
    );
  }

  static Future<List<ChatSession>> getChatSessions() async {
    // Simulate fetching chat sessions
    await Future.delayed(const Duration(seconds: 1));
    
    return [
      ChatSession(
        id: '1',
        title: 'AI Project Discussion',
        createdAt: DateTime.now().subtract(const Duration(days: 1)),
        updatedAt: DateTime.now(),
        messages: [],
      ),
    ];
  }

  static Future<void> saveChatSession(ChatSession session) async {
    // Simulate saving chat session
    await Future.delayed(const Duration(milliseconds: 500));
  }
}