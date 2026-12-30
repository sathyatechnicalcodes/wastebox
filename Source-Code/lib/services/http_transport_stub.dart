class ApiResponse {
  const ApiResponse({required this.statusCode, required this.body});

  final int statusCode;
  final String body;
}

Future<ApiResponse> sendHttpRequest({
  required String method,
  required String url,
  Map<String, String>? headers,
  String? body,
  Duration timeout = const Duration(seconds: 5),
}) {
  throw UnsupportedError(
    'Direct HTTP/HTTPS transport is unavailable on this platform. '
    'Run `flutter pub add http` for live browser requests.',
  );
}
