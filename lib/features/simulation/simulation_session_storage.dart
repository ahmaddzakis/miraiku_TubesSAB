import 'dart:convert';

import 'package:flutter/foundation.dart';
import 'package:shared_preferences/shared_preferences.dart';

import 'simulation_session_engine.dart';

/// Persists and restores an interrupted JLPT N5 v2 simulation session in
/// [SharedPreferences] so examinees can resume without re-paying the 100 XP
/// entry ticket.
class SimulationSessionStorage {
  SimulationSessionStorage._();

  static const String prefKeyActiveSession = 'active_simulation_session_v2';

  static Future<void> save(ActiveSimulationSession session) async {
    try {
      final prefs = await SharedPreferences.getInstance();
      await prefs.setString(
        prefKeyActiveSession,
        jsonEncode(session.toJson()),
      );
    } catch (e) {
      debugPrint('SimulationSessionStorage.save error: $e');
    }
  }

  static Future<ActiveSimulationSession?> load() async {
    try {
      final prefs = await SharedPreferences.getInstance();
      final raw = prefs.getString(prefKeyActiveSession);
      if (raw == null || raw.isEmpty) return null;
      final decoded = jsonDecode(raw);
      if (decoded is! Map) return null;
      final session = ActiveSimulationSession.fromJson(
        Map<String, dynamic>.from(decoded),
      );
      if (session.exam.totalQuestions == 0) return null;
      return session;
    } catch (e) {
      debugPrint('SimulationSessionStorage.load error: $e');
      return null;
    }
  }

  static Future<bool> hasActiveSession() async {
    final session = await load();
    return session != null && session.phase != ExamSessionPhase.completed;
  }

  static Future<void> clear() async {
    try {
      final prefs = await SharedPreferences.getInstance();
      await prefs.remove(prefKeyActiveSession);
    } catch (e) {
      debugPrint('SimulationSessionStorage.clear error: $e');
    }
  }
}
