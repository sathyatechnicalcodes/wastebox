import 'dart:convert';

import 'package:shared_preferences/shared_preferences.dart';

import '../models/quiz_result.dart';
import '../models/waste_bin.dart';

class WasteBoxService {
  static const _binsKey = 'wastebox_bins_v1';
  static const _pickupsKey = 'wastebox_pickups_v1';
  static const _quizResultsKey = 'wastebox_quiz_results_v1';
  static const _completedTipsKey = 'wastebox_completed_tips_v1';
  static const _exploredCategoriesKey = 'wastebox_explored_categories_v1';
  static const _guideViewedKey = 'wastebox_guide_viewed_v1';
  static const _sessionKey = 'wastebox_session_v1';

  static List<WasteBin> seedBins() => [
        WasteBin(
          id: 'bin-101',
          name: 'Main Gate Bin',
          location: 'North Entrance',
          wasteType: 'General',
          fillLevel: 82,
          capacityKg: 50,
          lastUpdated: DateTime(2026, 12, 30, 9, 30),
        ),
        WasteBin(
          id: 'bin-102',
          name: 'Cafeteria Organic',
          location: 'Food Court',
          wasteType: 'Organic',
          fillLevel: 45,
          capacityKg: 40,
          lastUpdated: DateTime(2026, 12, 30, 9, 45),
        ),
        WasteBin(
          id: 'bin-103',
          name: 'Block A Plastic',
          location: 'Academic Block A',
          wasteType: 'Plastic',
          fillLevel: 91,
          capacityKg: 35,
          lastUpdated: DateTime(2026, 12, 30, 10, 15),
        ),
        WasteBin(
          id: 'bin-104',
          name: 'Library Paper',
          location: 'Central Library',
          wasteType: 'Paper',
          fillLevel: 20,
          capacityKg: 30,
          lastUpdated: DateTime(2026, 12, 30, 10, 40),
        ),
      ];

  static List<PickupRequest> seedPickups() => [
        PickupRequest(
          id: 'pk-201',
          location: 'Academic Block A',
          wasteType: 'Plastic',
          status: 'pending',
          notes: 'Almost overflowing near the stairs.',
          requestedAt: DateTime(2026, 12, 30, 10, 20),
        ),
        PickupRequest(
          id: 'pk-202',
          location: 'North Entrance',
          wasteType: 'General',
          status: 'scheduled',
          notes: 'Afternoon collection round.',
          requestedAt: DateTime(2026, 12, 30, 9, 50),
        ),
      ];

  Future<List<WasteBin>> loadBins() async {
    try {
      final prefs = await SharedPreferences.getInstance();
      final raw = prefs.getString(_binsKey);
      if (raw == null || raw.isEmpty) {
        return seedBins();
      }
      final list = jsonDecode(raw) as List<dynamic>;
      return list
          .map((item) => WasteBin.fromJson(item as Map<String, dynamic>))
          .toList();
    } catch (_) {
      return seedBins();
    }
  }

  Future<void> saveBins(List<WasteBin> bins) async {
    try {
      final prefs = await SharedPreferences.getInstance();
      final encoded = jsonEncode(bins.map((b) => b.toJson()).toList());
      await prefs.setString(_binsKey, encoded);
    } catch (_) {
      // Ignore storage write errors in restricted environments.
    }
  }

  Future<List<PickupRequest>> loadPickups() async {
    try {
      final prefs = await SharedPreferences.getInstance();
      final raw = prefs.getString(_pickupsKey);
      if (raw == null || raw.isEmpty) {
        return seedPickups();
      }
      final list = jsonDecode(raw) as List<dynamic>;
      return list
          .map((item) => PickupRequest.fromJson(item as Map<String, dynamic>))
          .toList();
    } catch (_) {
      return seedPickups();
    }
  }

  Future<void> savePickups(List<PickupRequest> pickups) async {
    try {
      final prefs = await SharedPreferences.getInstance();
      final encoded = jsonEncode(pickups.map((p) => p.toJson()).toList());
      await prefs.setString(_pickupsKey, encoded);
    } catch (_) {
      // Ignore storage write errors in restricted environments.
    }
  }

  Future<List<QuizResult>> loadQuizResults() async {
    try {
      final prefs = await SharedPreferences.getInstance();
      final raw = prefs.getString(_quizResultsKey);
      if (raw == null || raw.isEmpty) {
        return [];
      }
      final list = jsonDecode(raw) as List<dynamic>;
      return list
          .map((item) => QuizResult.fromJson(item as Map<String, dynamic>))
          .toList();
    } catch (_) {
      return [];
    }
  }

  Future<void> saveQuizResults(List<QuizResult> results) async {
    try {
      final prefs = await SharedPreferences.getInstance();
      final encoded = jsonEncode(results.map((r) => r.toJson()).toList());
      await prefs.setString(_quizResultsKey, encoded);
    } catch (_) {
      // Ignore storage write errors in restricted environments.
    }
  }

  Future<Set<String>> loadCompletedTipIds() async {
    try {
      final prefs = await SharedPreferences.getInstance();
      return (prefs.getStringList(_completedTipsKey) ?? const []).toSet();
    } catch (_) {
      return <String>{};
    }
  }

  Future<void> saveCompletedTipIds(Set<String> tipIds) async {
    try {
      final prefs = await SharedPreferences.getInstance();
      await prefs.setStringList(_completedTipsKey, tipIds.toList());
    } catch (_) {
      // Ignore storage write errors in restricted environments.
    }
  }

  Future<Set<String>> loadExploredCategories() async {
    try {
      final prefs = await SharedPreferences.getInstance();
      return (prefs.getStringList(_exploredCategoriesKey) ?? const []).toSet();
    } catch (_) {
      return <String>{};
    }
  }

  Future<void> saveExploredCategories(Set<String> categories) async {
    try {
      final prefs = await SharedPreferences.getInstance();
      await prefs.setStringList(_exploredCategoriesKey, categories.toList());
    } catch (_) {
      // Ignore storage write errors in restricted environments.
    }
  }

  Future<bool> loadGuideViewed() async {
    try {
      final prefs = await SharedPreferences.getInstance();
      return prefs.getBool(_guideViewedKey) ?? false;
    } catch (_) {
      return false;
    }
  }

  Future<void> saveGuideViewed(bool viewed) async {
    try {
      final prefs = await SharedPreferences.getInstance();
      await prefs.setBool(_guideViewedKey, viewed);
    } catch (_) {
      // Ignore storage write errors in restricted environments.
    }
  }

  Future<Map<String, String>?> loadUserSession() async {
    try {
      final prefs = await SharedPreferences.getInstance();
      final raw = prefs.getString(_sessionKey);
      if (raw == null || raw.isEmpty) return null;
      final decoded = jsonDecode(raw) as Map<String, dynamic>;
      final email = decoded['email'] as String?;
      if (email == null || email.isEmpty) return null;
      return {
        'userId': decoded['userId'] as String? ?? '',
        'name': decoded['name'] as String? ?? '',
        'email': email,
        'token': decoded['token'] as String? ?? '',
      };
    } catch (_) {
      return null;
    }
  }

  Future<void> saveUserSession({
    required String userId,
    required String name,
    required String email,
    String token = '',
  }) async {
    try {
      final prefs = await SharedPreferences.getInstance();
      await prefs.setString(
        _sessionKey,
        jsonEncode({
          'userId': userId,
          'name': name,
          'email': email,
          'token': token,
        }),
      );
    } catch (_) {
      // Ignore storage write errors in restricted environments.
    }
  }

  Future<void> clearUserSession() async {
    try {
      final prefs = await SharedPreferences.getInstance();
      await prefs.remove(_sessionKey);
    } catch (_) {
      // Ignore storage write errors in restricted environments.
    }
  }
}
