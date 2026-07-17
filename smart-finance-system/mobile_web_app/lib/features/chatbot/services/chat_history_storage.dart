import 'dart:convert';
import 'package:shared_preferences/shared_preferences.dart';
import '../models/chat_message.dart';
import '../models/chat_session.dart';

class ChatHistoryStorage {
  static const String _sessionsKey = 'chat_sessions';
  static const String _activeKey = 'chat_active_session';

  Future<void> saveSession(ChatSession session) async {
    final prefs = await SharedPreferences.getInstance();

    final sessions = await _loadSessionsMeta(prefs);
    final idx = sessions.indexWhere((s) => s.id == session.id);
    session.updatedAt = DateTime.now();
    if (idx >= 0) {
      sessions[idx] = session;
    } else {
      sessions.add(session);
    }
    await prefs.setString(_sessionsKey, jsonEncode(sessions.map((s) => s.toJson()).toList()));

    final msgsKey = 'chat_msgs_${session.id}';
    final data = session.messages
        .map((m) => jsonEncode({
              'text': m.text,
              'isUser': m.isUser,
              'timestamp': m.timestamp.toIso8601String(),
            }))
        .toList();
    await prefs.setStringList(msgsKey, data);
  }

  Future<List<ChatSession>> loadAllSessions() async {
    final prefs = await SharedPreferences.getInstance();
    final sessions = await _loadSessionsMeta(prefs);

    for (final session in sessions) {
      final msgsKey = 'chat_msgs_${session.id}';
      final data = prefs.getStringList(msgsKey) ?? [];
      session.messages = data.map((json) {
        final map = jsonDecode(json) as Map<String, dynamic>;
        return ChatMessage(
          text: map['text'] as String,
          isUser: map['isUser'] as bool,
          timestamp: DateTime.parse(map['timestamp'] as String),
        );
      }).toList();
    }
    return sessions;
  }

  Future<void> deleteSession(String id) async {
    final prefs = await SharedPreferences.getInstance();
    final sessions = await _loadSessionsMeta(prefs);
    sessions.removeWhere((s) => s.id == id);
    await prefs.setString(_sessionsKey, jsonEncode(sessions.map((s) => s.toJson()).toList()));
    await prefs.remove('chat_msgs_$id');

    final active = prefs.getString(_activeKey);
    if (active == id) {
      await prefs.remove(_activeKey);
    }
  }

  Future<void> setActiveSession(String id) async {
    final prefs = await SharedPreferences.getInstance();
    await prefs.setString(_activeKey, id);
  }

  Future<String?> getActiveSessionId() async {
    final prefs = await SharedPreferences.getInstance();
    return prefs.getString(_activeKey);
  }

  Future<void> clearAll() async {
    final prefs = await SharedPreferences.getInstance();
    final sessions = await _loadSessionsMeta(prefs);
    for (final s in sessions) {
      await prefs.remove('chat_msgs_${s.id}');
    }
    await prefs.remove(_sessionsKey);
    await prefs.remove(_activeKey);
  }

  Future<List<ChatSession>> _loadSessionsMeta(SharedPreferences prefs) async {
    final raw = prefs.getString(_sessionsKey);
    if (raw == null || raw.isEmpty) return [];
    final list = jsonDecode(raw) as List;
    return list.map((e) => ChatSession.fromJson(e as Map<String, dynamic>)).toList();
  }
}
