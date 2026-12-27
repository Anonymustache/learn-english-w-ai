import 'dart:convert';
import 'dart:typed_data';

import 'package:dio/dio.dart';
import 'package:english_learning/core/models/api_result.dart';
import 'package:english_learning/core/models/quiz.dart';
import 'package:english_learning/core/network/api_client.dart';
import 'package:english_learning/core/network/json_process.dart';
import 'package:english_learning/core/storage/api_key_storage.dart';
import 'package:english_learning/features/test/bloc/test_bloc.dart';
import 'package:english_learning/main.dart';
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:shared_preferences/shared_preferences.dart';

class FakeServer implements HttpClientAdapter {
  int status = 200;
  String body = "";
  final List<RequestOptions> requests = [];

  void answer(String content) => body = jsonEncode({
        "choices": [
          {
            "message": {"content": content}
          }
        ]
      });

  @override
  Future<ResponseBody> fetch(RequestOptions options,
      Stream<Uint8List>? requestStream, Future<void>? cancelFuture) async {
    requests.add(options);
    return ResponseBody.fromString(body, status, headers: {
      Headers.contentTypeHeader: [Headers.jsonContentType],
    });
  }

  @override
  void close({bool force = false}) {}
}

String quizJson(int count) => jsonEncode({
      "theme": "t",
      "language": "русский",
      "words": [
        for (int i = 0; i < count; i++)
          {"english": "word$i", "translation": "слово$i"}
      ],
    });

void main() {
  late FakeServer server;

  setUp(() {
    server = FakeServer()..answer(quizJson(5));
    ApiClient.dio.httpClientAdapter = server;
    SharedPreferences.setMockInitialValues({"groq_api_key": "gsk_test"});
  });

  group("JsonProcess", () {
    test("reads JSON inside a code block or text", () {
      final json = quizJson(2);
      for (final text in [json, "```json\n$json\n```\n", "Here: $json Done"]) {
        final quiz = JsonProcess.processData(text);
        expect(quiz.error, isNull);
        expect(quiz.words, hasLength(2));
      }
    });

    test("reports bad answers instead of throwing", () {
      for (final text in [
        "",
        "hi",
        "{oops}",
        "{}",
        '{"theme":"t","language":"l","words":[]}',
        '{"theme":"t","language":"l","words":"x"}',
        '{"theme":"t","language":"l","words":[1,{"english":null}]}',
      ]) {
        expect(JsonProcess.processData(text).error, isNotNull, reason: text);
      }
    });
  });

  group("API key", () {
    test("is cleaned, saved and sent", () async {
      await ApiKeyStorage.save(' "gsk_new"\n');
      expect(await ApiClient.postRequest("Еда"), isA<ApiResponse>());
      expect(server.requests.single.headers["Authorization"], "Bearer gsk_new");
    });

    test("is validated", () {
      expect(ApiKeyStorage.validate(" gsk_abc1 "), isNull);
      expect(ApiKeyStorage.validate(""), isNotNull);
      expect(ApiKeyStorage.validate("ключ"), isNotNull);
    });

    test("missing or rejected gives a key error", () async {
      server.status = 401;
      final rejected = await ApiClient.postRequest("Еда") as ApiError;
      expect(rejected.isKeyError, isTrue);

      await ApiKeyStorage.clear();
      final missing = await ApiClient.postRequest("Еда") as ApiError;
      expect(missing.isKeyError, isTrue);
      expect(server.requests, hasLength(1));
    });
  });

  test("unexpected response becomes an error", () async {
    server.body = "{}";
    expect(await ApiClient.postRequest("Еда"), isA<ApiError>());
  });

  test("a double tap answers only one question", () async {
    final bloc = TestBloc(playSound: (_) async {});
    bloc.add(LoadEvent(theme: "Еда"));
    await bloc.stream.firstWhere((state) => state is TestLoaded);

    bloc.add(NextQuestionEvent(questionNo: 0, answer: "слово0"));
    bloc.add(NextQuestionEvent(questionNo: 0, answer: "wrong"));
    await pumpEventQueue();

    final state = bloc.state as TestLoaded;
    expect(state.questionNo, 1);
    expect(state.quiz.words[0].isCorrect(), isTrue);
    expect(state.quiz.words[1].answer, isEmpty);
    await bloc.close();
  });

  test("options are unique, or empty when there are too few", () {
    Quiz quiz(List<String> translations) => Quiz(
          theme: "",
          language: "",
          words: [
            for (final t in translations) Word(english: t, translation: t)
          ],
        );

    final options = TestLoaded(quiz: quiz(["a", "A", "b", "c", "d"])).options;
    expect(options.map((o) => o.toLowerCase()).toSet(), {"a", "b", "c", "d"});
    expect(options, hasLength(4));
    expect(TestLoaded(quiz: quiz(["a", "b"])).options, isEmpty);
  });

  testWidgets("asks for a key, then runs the test to the score",
      (tester) async {
    SharedPreferences.setMockInitialValues({});
    await tester.pumpWidget(const MyApp());

    await tester.tap(find.text("Начать тест"));
    await tester.pump();
    expect(find.byType(SnackBar), findsOneWidget);
    await tester.pumpAndSettle(const Duration(seconds: 5));

    await tester.enterText(find.byType(TextField), "Еда");
    await tester.tap(find.text("Начать тест"));
    await tester.pumpAndSettle();
    expect(find.byType(AlertDialog), findsOneWidget);

    final keyField = find.descendant(
        of: find.byType(AlertDialog), matching: find.byType(TextField));
    await tester.enterText(keyField, "nope");
    await tester.tap(find.text("Сохранить"));
    await tester.pumpAndSettle();
    expect(find.text("Ключ Groq начинается с gsk_"), findsOneWidget);

    await tester.enterText(keyField, "gsk_abc");
    await tester.tap(find.text("Сохранить"));
    await tester.pumpAndSettle();

    for (int i = 0; i < 5; i++) {
      expect(find.text("Вопрос #${i + 1}"), findsOneWidget);
      await tester.tap(find.text("слово$i"));
      await tester.pumpAndSettle();
    }
    expect(find.text("Ты прошёл! Счет: 5/5."), findsOneWidget);
    expect(server.requests, hasLength(1));
  });

  testWidgets("a rejected key can be replaced from the error screen",
      (tester) async {
    server.status = 401;
    await tester.pumpWidget(const MyApp());
    await tester.enterText(find.byType(TextField), "Еда");
    await tester.tap(find.text("Начать тест"));
    await tester.pumpAndSettle();

    server.status = 200;
    await tester.tap(find.text("Указать API-ключ"));
    await tester.pumpAndSettle();
    await tester.enterText(find.byType(TextField), "gsk_good");
    await tester.tap(find.text("Сохранить"));
    await tester.pumpAndSettle();
    expect(find.text("Вопрос #1"), findsOneWidget);
    expect(server.requests.last.headers["Authorization"], "Bearer gsk_good");
  });
}
