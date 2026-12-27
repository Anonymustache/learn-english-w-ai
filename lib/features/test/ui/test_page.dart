import 'package:english_learning/config/colors.dart';
import 'package:english_learning/config/widgets.dart';
import 'package:english_learning/core/models/quiz.dart';
import 'package:english_learning/features/settings/ui/api_key_dialog.dart';
import 'package:english_learning/features/test/bloc/test_bloc.dart';
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

class TestPage extends StatefulWidget {
  static const routeName = '/testPage';

  const TestPage({super.key});

  @override
  State<TestPage> createState() => _TestPageState();
}

class _TestPageState extends State<TestPage> {
  final TestBloc _bloc = TestBloc();
  final TextEditingController _inputController = TextEditingController();
  String? _theme;

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();

    // Runs again whenever the route changes, but must load only once.
    if (_theme != null) return;
    _theme = ModalRoute.of(context)?.settings.arguments as String? ?? "";
    _load();
  }

  @override
  void dispose() {
    _inputController.dispose();
    _bloc.close();
    super.dispose();
  }

  void _load() => _bloc.add(LoadEvent(theme: _theme ?? ""));

  Future<void> _changeKey() async {
    if (await ApiKeyDialog.show(context) && mounted) _load();
  }

  void _answer(int questionNo, String answer) {
    _bloc.add(NextQuestionEvent(questionNo: questionNo, answer: answer));
    _inputController.clear();
  }

  @override
  Widget build(BuildContext context) {
    return BlocProvider.value(
      value: _bloc,
      child: Scaffold(
        backgroundColor: AppColors.primaryBackgroundColor,
        appBar: Widgets.appBar(),
        body: Center(
          child: BlocBuilder<TestBloc, TestState>(
            builder: (context, state) {
              return switch (state) {
                TestLoaded() => () {
                    final Word word = state.quiz.words[state.questionNo];

                    return Align(
                      alignment: Alignment.topCenter,
                      child: SingleChildScrollView(
                        child: Widgets.scaffoldContainer(
                          Column(
                            children: [
                              Widgets.text("Вопрос #${state.questionNo + 1}",
                                  size: 24),
                              SizedBox(height: 10),
                              Widgets.text(
                                  'Как будет "${word.english}" на ${state.quiz.language}?',
                                  size: 18),
                              SizedBox(height: 10),
                              if (state.options.isEmpty) ...[
                                Widgets.field(
                                    "Введите ответ", _inputController),
                                Widgets.button(
                                  state.questionNo ==
                                          state.quiz.words.length - 1
                                      ? "Окончить"
                                      : "Проверить",
                                  () => _answer(
                                      state.questionNo, _inputController.text),
                                ),
                              ] else
                                for (final String option in state.options)
                                  Widgets.button(
                                    option,
                                    () => _answer(state.questionNo, option),
                                  ),
                            ],
                          ),
                        ),
                      ),
                    );
                  }(),
                TestPassed() => () {
                    final List<Word> correct = [];
                    final List<Word> wrong = [];
                    for (final Word word in state.quiz.words) {
                      (word.isCorrect() ? correct : wrong).add(word);
                    }
                    final List<Word> words = [...correct, ...wrong];

                    return Column(
                      children: [
                        Widgets.text(
                            "Ты прошёл! Счет: ${correct.length}/${words.length}.",
                            size: 24),
                        const SizedBox(height: 8),
                        Expanded(
                          child: ListView.builder(
                            itemCount: words.length,
                            itemBuilder: (context, index) {
                              Word word = words[index];
                              final bool isCorrect = word.isCorrect();

                              Widget answerContent;
                              if (isCorrect) {
                                answerContent = Container(
                                  width: double.infinity,
                                  padding: const EdgeInsets.all(8),
                                  decoration: BoxDecoration(
                                    color: AppColors.primaryMainAccent
                                        .withValues(alpha: 0.15),
                                    borderRadius: BorderRadius.circular(6),
                                  ),
                                  child: Widgets.text("Ответ: ${word.answer}"),
                                );
                              } else {
                                answerContent = Row(
                                  children: [
                                    Expanded(
                                      child: Container(
                                        padding: const EdgeInsets.all(8),
                                        decoration: BoxDecoration(
                                          color: Colors.red
                                              .withValues(alpha: 0.15),
                                          borderRadius:
                                              BorderRadius.circular(6),
                                        ),
                                        child: Column(
                                          crossAxisAlignment:
                                              CrossAxisAlignment.start,
                                          children: [
                                            Widgets.text("У вас:"),
                                            Widgets.text(
                                              word.answer.isEmpty
                                                  ? "(пусто)"
                                                  : word.answer,
                                            ),
                                          ],
                                        ),
                                      ),
                                    ),
                                    const SizedBox(width: 8),
                                    Expanded(
                                      child: Container(
                                        padding: const EdgeInsets.all(8),
                                        decoration: BoxDecoration(
                                          color: AppColors.primaryMainAccent
                                              .withValues(alpha: 0.15),
                                          borderRadius:
                                              BorderRadius.circular(6),
                                        ),
                                        child: Column(
                                          crossAxisAlignment:
                                              CrossAxisAlignment.start,
                                          children: [
                                            Widgets.text("Правильно:"),
                                            Widgets.text(word.translation),
                                          ],
                                        ),
                                      ),
                                    ),
                                  ],
                                );
                              }

                              return Card(
                                color: AppColors.secondaryBackgroundColor,
                                margin: const EdgeInsets.symmetric(
                                    vertical: 6, horizontal: 12),
                                shape: RoundedRectangleBorder(
                                  borderRadius: BorderRadius.circular(12),
                                  side: BorderSide(
                                    color: isCorrect
                                        ? AppColors.primaryMainAccent
                                        : Colors.redAccent,
                                    width: 1,
                                  ),
                                ),
                                child: Padding(
                                  padding: const EdgeInsets.all(12.0),
                                  child: Column(
                                    crossAxisAlignment:
                                        CrossAxisAlignment.start,
                                    children: [
                                      Row(
                                        children: [
                                          Icon(
                                            isCorrect
                                                ? Icons.check_circle
                                                : Icons.cancel,
                                            color: isCorrect
                                                ? AppColors.primaryMainAccent
                                                : Colors.redAccent,
                                            size: 20,
                                          ),
                                          const SizedBox(width: 8),
                                          Widgets.text(word.english),
                                        ],
                                      ),
                                      const SizedBox(height: 8),
                                      answerContent,
                                    ],
                                  ),
                                ),
                              );
                            },
                          ),
                        ),
                      ],
                    );
                  }(),
                TestLoading() => CircularProgressIndicator(),
                TestError() => SingleChildScrollView(
                    child: Widgets.scaffoldContainer(
                      Column(
                        children: [
                          Text(
                            state.error,
                            textAlign: TextAlign.center,
                            style: TextStyle(color: Colors.white),
                          ),
                          SizedBox(height: 10),
                          if (state.isKeyError)
                            Widgets.button("Указать API-ключ", _changeKey)
                          else
                            Widgets.button("Повторить", _load),
                        ],
                      ),
                    ),
                  ),
              };
            },
          ),
        ),
      ),
    );
  }
}
