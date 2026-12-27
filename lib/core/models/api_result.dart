import 'package:english_learning/core/models/quiz.dart';

sealed class ApiResult {}

class ApiError extends ApiResult {
  final String error;

  /// True when the API key is missing or was rejected.
  final bool isKeyError;

  ApiError({
    required this.error,
    this.isKeyError = false,
  });
}

class ApiResponse extends ApiResult {
  final Quiz data;

  ApiResponse({
    required this.data,
  });
}
