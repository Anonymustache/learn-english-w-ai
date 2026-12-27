part of 'test_bloc.dart';

sealed class TestEvent {}

class LoadEvent extends TestEvent {
  final String theme;

  LoadEvent({
    required this.theme,
  });
}

class NextQuestionEvent extends TestEvent {
  /// The question being answered, so that a double tap can't answer the next.
  final int questionNo;
  final String answer;

  NextQuestionEvent({
    required this.questionNo,
    required this.answer,
  });
}
