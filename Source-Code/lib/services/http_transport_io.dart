import 'dart:async';
import 'dart:convert';
import 'dart:io';

import 'http_transport_stub.dart';

Future<ApiResponse> sendHttpRequest({
  required String method,
  required String url,
  Map<String, String>? headers,
  String? body,
  Duration timeout = const Duration(seconds: 5),
}) async {
  final client = HttpClient()..connectionTimeout = timeout;
  try {
    final uri = Uri.parse(url);
    final request = await client.openUrl(method, uri).timeout(timeout);
    headers?.forEach(request.headers.set);
    if (body != null && body.isNotEmpty) {
      final bytes = utf8.encode(body);
      request.contentLength = bytes.length;
      request.add(bytes);
    }
    final response = await request.close().timeout(timeout);
    final responseBody =
        await response.transform(utf8.decoder).join().timeout(timeout);
    return ApiResponse(statusCode: response.statusCode, body: responseBody);
  } finally {
    client.close(force: true);
  }
}
