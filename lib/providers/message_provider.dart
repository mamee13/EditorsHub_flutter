import 'package:flutter/material.dart';
import '../models/message.dart';
import '../services/api_service.dart';

class MessageProvider with ChangeNotifier {
  final ApiService _apiService = ApiService();
  List<Message> _messages = [];
  bool _isLoading = false;

  List<Message> get messages => _messages;
  bool get isLoading => _isLoading;

  Future<void> loadMessages(String jobId) async {
    _isLoading = true;
    notifyListeners();

    try {
      final messagesData = await _apiService.getMessages(jobId);
      _messages = messagesData.map((msg) => Message.fromJson(msg)).toList();
    } catch (e) {
      // Handle error
    } finally {
      _isLoading = false;
      notifyListeners();
    }
  }

  Future<void> sendMessage(String jobId, String content, {List<String>? attachments}) async {
    try {
      final messageData = await _apiService.sendMessage(jobId, content, attachments: attachments);
      _messages.add(Message.fromJson(messageData));
      notifyListeners();
    } catch (e) {
      rethrow;
    }
  }
}