part of 'test_bloc.dart';

sealed class TestState {}

class TestLoading extends TestState {}

class TestLoaded extends TestState {
  final Quiz quiz;
  final int questionNo;

  /// Answers to choose from. Empty when there are too few different
  /// translations, in which case the answer has to be typed.
  final List<String> options;

  TestLoaded({
    required this.quiz,
    this.questionNo = 0,
  }) : options = _createOptions(quiz.words, questionNo);

  static List<String> _createOptions(List<Word> words, int questionNo) {
    final String correct = words[questionNo].translation;
    final Map<String, String> others = {
      for (final Word word in words)
        word.translation.toLowerCase(): word.translation,
    }..remove(correct.toLowerCase());

    if (others.length < 3) return [];

    final List<String> wrong = others.values.toList()..shuffle();
    return [...wrong.take(3), correct]..shuffle();
  }
}

class TestError extends TestState {
  final String error;
  final bool isKeyError;

  TestError({
    required this.error,
    this.isKeyError = false,
  });
}

class TestPassed extends TestState {
  final Quiz quiz;

  TestPassed({
    required this.quiz,
  });
}
