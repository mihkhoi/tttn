import 'package:flutter/material.dart';
import '../models/chat_message.dart';
import '../models/chat_session.dart';
import '../services/chat_service.dart';
import '../services/chat_history_storage.dart';

class ChatProvider extends ChangeNotifier {
  final ChatService _chatService = ChatService();
  final ChatHistoryStorage _storage = ChatHistoryStorage();

  bool isLoading = false;
  bool isLoaded = false;
  List<ChatSession> sessions = [];
  String? _currentSessionId;

  List<ChatMessage> get messages {
    final session = _currentSession;
    return session?.messages ?? [];
  }

  ChatSession? get _currentSession {
    if (_currentSessionId == null) return null;
    try {
      return sessions.firstWhere((s) => s.id == _currentSessionId);
    } catch (_) {
      return null;
    }
  }

  String? get currentSessionId => _currentSessionId;

  String get currentSessionTitle {
    final s = _currentSession;
    if (s == null) return '';
    if (s.title.isNotEmpty) return s.title;
    final firstUserMsg = s.messages.where((m) => m.isUser).firstOrNull;
    if (firstUserMsg != null) {
      final t = firstUserMsg.text.replaceAll('\n', ' ');
      return t.length > 30 ? '${t.substring(0, 30)}...' : t;
    }
    return 'Trò chuyện mới';
  }

  static const List<({String text, String label})> quickReplies = [
    (text: 'Xem chi tiêu tháng này', label: '📊 Chi tiêu tháng này'),
    (text: 'Dự đoán tháng sau', label: '🔮 Dự đoán tháng sau'),
    (text: 'Gợi ý tiết kiệm', label: '💡 Gợi ý tiết kiệm'),
    (text: 'Top danh mục chi nhiều nhất', label: '🔥 Top chi tiêu'),
  ];

  Future<void> loadHistory() async {
    try {
      sessions = await _storage.loadAllSessions();
    } catch (_) {
      sessions = [];
    }
    final activeId = await _storage.getActiveSessionId();

    if (activeId != null && sessions.any((s) => s.id == activeId)) {
      _currentSessionId = activeId;
    } else if (sessions.isNotEmpty) {
      _currentSessionId = sessions.last.id;
    }

    if (_currentSessionId == null) {
      _createNewSession();
    }

    isLoaded = true;
    notifyListeners();
  }

  void _createNewSession() {
    final session = ChatSession(
      id: DateTime.now().millisecondsSinceEpoch.toString(),
    );
    session.messages.add(ChatMessage(
      text:
          'Chào bạn! Tôi là trợ lý tài chính Smart Finance.\n\n'
          'Tôi có thể giúp bạn:\n'
          '• Xem tổng quan chi tiêu tháng này\n'
          '• Dự đoán chi tiêu tháng tới\n'
          '• Gợi ý cách tiết kiệm\n'
          '• Giải thích các tính năng\n\n'
          'Bạn muốn hỏi gì nào?',
      isUser: false,
    ));
    sessions.add(session);
    _currentSessionId = session.id;
  }

  Future<void> newChat() async {
    final session = ChatSession(
      id: DateTime.now().millisecondsSinceEpoch.toString(),
    );
    session.messages.add(ChatMessage(
      text:
          'Chào bạn! Tôi là trợ lý tài chính Smart Finance.\n\n'
          'Tôi có thể giúp bạn:\n'
          '• Xem tổng quan chi tiêu tháng này\n'
          '• Dự đoán chi tiêu tháng tới\n'
          '• Gợi ý cách tiết kiệm\n'
          '• Giải thích các tính năng\n\n'
          'Bạn muốn hỏi gì nào?',
      isUser: false,
    ));
    sessions.add(session);
    _currentSessionId = session.id;
    await _storage.saveSession(session);
    await _storage.setActiveSession(session.id);
    notifyListeners();
  }

  Future<void> switchToSession(String id) async {
    if (id == _currentSessionId) return;
    _currentSessionId = id;
    await _storage.setActiveSession(id);
    notifyListeners();
  }

  Future<void> deleteSession(String id) async {
    sessions.removeWhere((s) => s.id == id);
    await _storage.deleteSession(id);

    if (_currentSessionId == id) {
      if (sessions.isNotEmpty) {
        _currentSessionId = sessions.last.id;
        await _storage.setActiveSession(_currentSessionId!);
      } else {
        _createNewSession();
        await _storage.saveSession(sessions.last);
        await _storage.setActiveSession(_currentSessionId!);
      }
    }
    notifyListeners();
  }

  Future<void> sendMessage(String text) async {
    if (text.trim().isEmpty) return;

    final session = _currentSession;
    if (session == null) return;

    session.messages.add(ChatMessage(text: text.trim(), isUser: true));

    if (session.title.isEmpty) {
      final t = text.trim().replaceAll('\n', ' ');
      session.title = t.length > 30 ? '${t.substring(0, 30)}...' : t;
    }

    isLoading = true;
    notifyListeners();

    final history = session.messages
        .take(session.messages.length - 1)
        .map((m) => '${m.isUser ? "User" : "AI"}: ${m.text}')
        .join('\n');

    final reply = await _chatService.sendMessage(
      message: text.trim(),
      context: history.isNotEmpty ? "Lịch sử hội thoại:\n$history" : null,
    );

    isLoading = false;
    session.messages.add(ChatMessage(text: reply, isUser: false));
    await _storage.saveSession(session);
    await _storage.setActiveSession(session.id);
    notifyListeners();
  }

  Future<void> clearChat() async {
    final session = _currentSession;
    if (session == null) return;

    session.messages.clear();
    session.messages.add(ChatMessage(
      text:
          'Chào bạn! Tôi là trợ lý tài chính Smart Finance.\n\n'
          'Tôi có thể giúp bạn:\n'
          '• Xem tổng quan chi tiêu tháng này\n'
          '• Dự đoán chi tiêu tháng tới\n'
          '• Gợi ý cách tiết kiệm\n'
          '• Giải thích các tính năng\n\n'
          'Bạn muốn hỏi gì nào?',
      isUser: false,
    ));
    session.title = '';
    await _storage.saveSession(session);
    notifyListeners();
  }
}
