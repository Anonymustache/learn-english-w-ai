class ApiConstants {
  static const String prompt =
      '''You'll be given a theme and your task is to send back 10 different random words related to the theme, in English and in the selected language. The selected language is the language the theme is written in; if the theme is written in English, use Russian. Every translation must be unique. Answer without any unnecessary comments, strictly in this JSON format: {
    "theme": "theme",
    "language": "selectedLanguage",
    "words": [
      {"english": "word_1", "translation": "translation_1"},
      {"english": "word_2", "translation": "translation_2"}
    ]
  }''';

  static const String model = "openai/gpt-oss-20b";
  static const String url = "https://api.groq.com/openai/v1/chat/completions";
}
