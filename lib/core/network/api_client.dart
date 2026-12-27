import 'package:dio/dio.dart';
import 'package:english_learning/core/models/api_result.dart';
import 'package:english_learning/core/models/quiz.dart';
import 'package:english_learning/core/network/api_constants.dart';
import 'package:english_learning/core/network/json_process.dart';
import 'package:english_learning/core/storage/api_key_storage.dart';

class ApiClient {
  static Dio dio = Dio(
    BaseOptions(
      connectTimeout: const Duration(seconds: 15),
      receiveTimeout: const Duration(seconds: 60),
    ),
  );

  static Future<ApiResult> postRequest(String theme) async {
    if (theme.trim().isEmpty) {
      return ApiError(error: "Введите тему.");
    }

    try {
      final String apiKey = await ApiKeyStorage.read();
      if (apiKey.isEmpty) {
        return ApiError(error: "Не указан API-ключ.", isKeyError: true);
      }

      final Response response = await dio.post(
        ApiConstants.url,
        options: Options(
          contentType: Headers.jsonContentType,
          headers: {"Authorization": "Bearer $apiKey"},
        ),
        data: {
          "model": ApiConstants.model,
          "messages": [
            {
              "role": "system",
              "content": ApiConstants.prompt,
            },
            {
              "role": "user",
              "content": "Theme: ${theme.trim()}",
            },
          ],
        },
      );

      final String content = response.data["choices"][0]["message"]["content"];
      final Quiz quiz = JsonProcess.processData(content);

      if (quiz.error != null) {
        return ApiError(
          error: "ИИ прислал некорректный ответ. Попробуйте ещё раз.\n"
              "${quiz.error}",
        );
      }

      return ApiResponse(data: quiz);
    } on DioException catch (error) {
      return _describe(error);
    } catch (error) {
      // Without this an unexpected response would leave the page loading.
      return ApiError(error: "Неожиданный ответ сервера: $error");
    }
  }

  static ApiError _describe(DioException error) {
    final int? code = error.response?.statusCode;
    if (code == 401) {
      return ApiError(
        error: "API-ключ недействителен. Проверьте его или создайте новый.",
        isKeyError: true,
      );
    }
    if (code == 429) {
      return ApiError(
        error: "Слишком много запросов. Подождите немного и повторите.",
      );
    }
    if (code != null) {
      final dynamic body = error.response?.data;
      final dynamic details = body is Map ? body["error"] : null;
      final dynamic message = details is Map ? details["message"] : null;
      return ApiError(
        error: "Ошибка сервера ($code). ${message ?? ""}".trim(),
      );
    }

    return switch (error.type) {
      DioExceptionType.connectionTimeout ||
      DioExceptionType.sendTimeout ||
      DioExceptionType.receiveTimeout =>
        ApiError(error: "Сервер не ответил вовремя. Попробуйте ещё раз."),
      DioExceptionType.connectionError =>
        ApiError(error: "Нет соединения. Проверьте интернет."),
      _ => ApiError(error: "Ошибка запроса: ${error.message ?? error.error}"),
    };
  }
}
