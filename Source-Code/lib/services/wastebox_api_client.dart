import 'dart:convert';

import '../core/api_config.dart';
import '../data/waste_items.dart';
import '../models/quiz_result.dart';
import '../models/waste_bin.dart';
import 'http_transport_stub.dart'
    if (dart.library.io) 'http_transport_io.dart';

class ApiException implements Exception {
  const ApiException(this.message, {this.statusCode});

  final String message;
  final int? statusCode;

  @override
  String toString() => message;
}

class AuthPayload {
  const AuthPayload({
    required this.userId,
    required this.name,
    required this.email,
    required this.token,
  });

  final String userId;
  final String name;
  final String email;
  final String token;
}

class WasteBoxApiClient {
  WasteBoxApiClient({String? baseUrl}) : baseUrl = baseUrl ?? ApiConfig.baseUrl;

  final String baseUrl;
  String? _authToken;

  void setAuthToken(String? token) {
    _authToken = token;
  }

  Map<String, String> _headers() => {
        'Content-Type': 'application/json',
        'Accept': 'application/json',
        if (_authToken != null && _authToken!.isNotEmpty)
          'Authorization': 'Bearer $_authToken',
      };

  Future<dynamic> _requestJson(
    String method,
    String path, {
    Map<String, dynamic>? body,
  }) async {
    final response = await sendHttpRequest(
      method: method,
      url: '$baseUrl$path',
      headers: _headers(),
      body: body == null ? null : jsonEncode(body),
    );
    if (response.statusCode < 200 || response.statusCode >= 300) {
      String message = 'Request failed (HTTP ${response.statusCode})';
      try {
        final decoded = jsonDecode(response.body);
        if (decoded is Map<String, dynamic> && decoded['error'] != null) {
          message = decoded['error'].toString();
        }
      } catch (_) {
        // Keep HTTP fallback error message.
      }
      throw ApiException(message, statusCode: response.statusCode);
    }
    if (response.body.isEmpty) return null;
    return jsonDecode(response.body);
  }

  /// Returns backend database name (`mongodb` or `json`), or `null` if offline.
  Future<String?> checkHealth() async {
    try {
      final data = await _requestJson('GET', ApiConfig.health);
      if (data is Map<String, dynamic>) {
        return data['database'] as String? ?? 'json';
      }
      return 'json';
    } catch (_) {
      return null;
    }
  }

  Future<AuthPayload?> register({
    required String name,
    required String email,
    required String password,
    String? confirmPassword,
  }) async {
    final data = await _requestJson('POST', ApiConfig.register, body: {
      'name': name,
      'email': email,
      'password': password,
      if (confirmPassword != null) 'confirmPassword': confirmPassword,
    });
    if (data is Map<String, dynamic>) {
      final user = data['user'] as Map<String, dynamic>? ?? {};
      final token = data['token'] as String? ?? '';
      setAuthToken(token);
      return AuthPayload(
        userId: user['id'] as String? ?? '',
        name: user['name'] as String? ?? name,
        email: user['email'] as String? ?? email,
        token: token,
      );
    }
    return null;
  }

  Future<AuthPayload?> login({
    required String email,
    required String password,
  }) async {
    final data = await _requestJson('POST', ApiConfig.login, body: {
      'email': email,
      'password': password,
    });
    if (data is Map<String, dynamic>) {
      final user = data['user'] as Map<String, dynamic>? ?? {};
      final token = data['token'] as String? ?? '';
      setAuthToken(token);
      return AuthPayload(
        userId: user['id'] as String? ?? '',
        name: user['name'] as String? ?? '',
        email: user['email'] as String? ?? email,
        token: token,
      );
    }
    return null;
  }

  Future<void> logout() async {
    try {
      await _requestJson('POST', '/auth/logout');
    } catch (_) {
      // Clear local token even if server is unreachable.
    } finally {
      setAuthToken(null);
    }
  }

  Future<List<WasteBin>?> fetchBins() async {
    try {
      final data = await _requestJson('GET', ApiConfig.bins);
      if (data is List<dynamic>) {
        return data
            .map((item) => WasteBin.fromJson(item as Map<String, dynamic>))
            .toList();
      }
      return null;
    } catch (_) {
      return null;
    }
  }

  Future<void> createBin(WasteBin bin) async {
    try {
      await _requestJson('POST', ApiConfig.bins, body: bin.toJson());
    } catch (_) {
      // Keep local update when offline.
    }
  }

  Future<void> markBinEmpty(String id) async {
    try {
      await _requestJson('PATCH', '${ApiConfig.bins}/$id', body: {
        'fillLevel': 0,
      });
    } catch (_) {
      // Keep local update when offline.
    }
  }

  Future<List<PickupRequest>?> fetchPickups() async {
    try {
      final data = await _requestJson('GET', ApiConfig.pickups);
      if (data is List<dynamic>) {
        return data
            .map((item) => PickupRequest.fromJson(item as Map<String, dynamic>))
            .toList();
      }
      return null;
    } catch (_) {
      return null;
    }
  }

  Future<void> createPickup(PickupRequest pickup) async {
    try {
      await _requestJson('POST', ApiConfig.pickups, body: pickup.toJson());
    } catch (_) {
      // Keep local update when offline.
    }
  }

  Future<List<WasteItemInfo>?> fetchWasteItems({String? query}) async {
    try {
      final encodedQuery = query != null && query.trim().isNotEmpty
          ? '?q=${Uri.encodeQueryComponent(query.trim())}'
          : '';
      final data = await _requestJson('GET', '${ApiConfig.items}$encodedQuery');
      if (data is List<dynamic>) {
        return data.map((raw) {
          final json = raw as Map<String, dynamic>;
          final steps = (json['disposalInstructions'] as List<dynamic>? ?? [])
              .map((s) => s.toString())
              .toList();
          final kws = (json['keywords'] as List<dynamic>? ?? [])
              .map((k) => k.toString())
              .toList();
          final category = json['category'] as String? ?? 'Dry Waste';
          return WasteItemInfo(
            name: json['name'] as String? ?? '',
            category: category,
            mainCategory: category,
            binName: json['binName'] as String? ?? 'Blue Bin',
            disposalTag: json['disposalTag'] as String? ?? 'Recyclable',
            description: json['description'] as String? ?? '',
            tip: json['tip'] as String? ?? '',
            disposalInstructions: steps.isEmpty
                ? const ['Check local waste guidelines before disposal.']
                : steps,
            iconKey: _inferIconKey(json['name'] as String? ?? ''),
            keywords: kws,
          );
        }).toList();
      }
      return null;
    } catch (_) {
      return null;
    }
  }

  Future<void> submitQuizAnswers({
    required List<Map<String, String>> answers,
    String? userId,
  }) async {
    try {
      await _requestJson('POST', ApiConfig.quizSubmit, body: {
        'answers': answers,
        if (userId != null && userId.isNotEmpty) 'userId': userId,
      });
    } catch (_) {
      // Local quiz history remains saved even if backend is offline.
    }
  }

  Future<List<QuizResult>?> fetchQuizResults({String? userId}) async {
    try {
      final suffix = userId != null && userId.isNotEmpty
          ? '?userId=${Uri.encodeQueryComponent(userId)}'
          : '';
      final data =
          await _requestJson('GET', '${ApiConfig.quizResults}$suffix');
      if (data is Map<String, dynamic> && data['results'] is List<dynamic>) {
        return (data['results'] as List<dynamic>)
            .map((raw) => QuizResult.fromJson(raw as Map<String, dynamic>))
            .toList();
      }
      return null;
    } catch (_) {
      return null;
    }
  }

  static String _inferIconKey(String name) {
    final lower = name.toLowerCase();
    if (lower.contains('vegetable') || lower.contains('peel')) {
      return 'vegetable';
    }
    if (lower.contains('fruit')) return 'fruit';
    if (lower.contains('food')) return 'food';
    if (lower.contains('coffee') || lower.contains('tea')) return 'coffee';
    if (lower.contains('cardboard') || lower.contains('box')) {
      return 'cardboard';
    }
    if (lower.contains('paper') || lower.contains('news')) return 'paper';
    if (lower.contains('bottle')) return 'bottle';
    if (lower.contains('glass')) return 'glass';
    if (lower.contains('battery')) return 'battery';
    if (lower.contains('medicine')) return 'medicine';
    if (lower.contains('paint') || lower.contains('chemical')) {
      return 'chemical';
    }
    if (lower.contains('bulb')) return 'bulb';
    return 'paper';
  }
}
