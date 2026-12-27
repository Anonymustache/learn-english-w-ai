import 'dart:async';

import 'package:english_learning/core/functions/sound.dart';
import 'package:english_learning/core/models/api_result.dart';
import 'package:english_learning/core/models/quiz.dart';
import 'package:english_learning/core/network/api_client.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

part 'test_event.dart';
part 'test_state.dart';

class TestBloc extends Bloc<TestEvent, TestState> {
  TestBloc({Future<void> Function(String) playSound = Sound.playSound})
      : super(TestLoading()) {
    on<LoadEvent>((event, emit) async {
      emit(TestLoading());

      switch (await ApiClient.postRequest(event.theme)) {
        case ApiResponse(:final data):
          emit(TestLoaded(quiz: data));
        case ApiError(:final error, :final isKeyError):
          emit(TestError(error: error, isKeyError: isKeyError));
      }
    });

    on<NextQuestionEvent>((event, emit) {
      final TestState currentState = state;
      if (currentState is! TestLoaded ||
          currentState.questionNo != event.questionNo) {
        return;
      }

      final List<Word> words = currentState.quiz.words;
      final Word word = words[currentState.questionNo];
      word.answer = event.answer;

      unawaited(
        playSound(word.isCorrect() ? "sounds/ding.mp3" : "sounds/error.mp3"),
      );

      if (currentState.questionNo + 1 < words.length) {
        emit(
          TestLoaded(
            quiz: currentState.quiz,
            questionNo: currentState.questionNo + 1,
          ),
        );
      } else {
        emit(TestPassed(quiz: currentState.quiz));
      }
    });
  }
}
