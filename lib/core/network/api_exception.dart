class ApiException implements Exception {
  final String message;

  /// HTTP status, or null when the request never got a response.
  final int? statusCode;

  ApiException(this.message, {this.statusCode});

  @override
  String toString() => message;
}
