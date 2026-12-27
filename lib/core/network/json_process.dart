import 'dart:convert';

import 'package:english_learning/core/models/quiz.dart';

class JsonProcess {
  static Quiz throwError(String error) {
    return Quiz(
      theme: "",
      language: "",
      words: [],
      error: error,
    );
  }

  static Quiz processData(String data) {
    // The model may wrap the JSON in a code block or add text around it.
    final int start = data.indexOf("{");
    final int end = data.lastIndexOf("}");
    if (start == -1 || end < start) {
      return throwError("No JSON in the answer!");
    }

    final Map<String, dynamic> jsonData;
    try {
      jsonData = jsonDecode(data.substring(start, end + 1));
    } catch (error) {
      return throwError("Json decode error: $error");
    }

    final dynamic theme = jsonData["theme"];
    final dynamic language = jsonData["language"];
    final dynamic words = jsonData["words"];

    if (theme is! String) return throwError("Missing theme!");
    if (language is! String) return throwError("Missing language!");
    if (words is! List) return throwError("Missing words!");

    final List<Word> parsedWords = [];
    for (final dynamic word in words) {
      if (word is! Map) continue;

      final dynamic english = word["english"];
      final dynamic translation = word["translation"];
      if (english is! String || translation is! String) continue;
      if (english.trim().isEmpty || translation.trim().isEmpty) continue;

      parsedWords.add(
        Word(english: english.trim(), translation: translation.trim()),
      );
    }

    if (parsedWords.isEmpty) return throwError("No valid words!");

    return Quiz(theme: theme, language: language, words: parsedWords);
  }
}
