import 'package:english_learning/config/colors.dart';
import 'package:english_learning/config/widgets.dart';
import 'package:english_learning/core/storage/api_key_storage.dart';
import 'package:english_learning/features/settings/ui/api_key_dialog.dart';
import 'package:english_learning/features/test/ui/test_page.dart';
import 'package:flutter/material.dart';

class HomePage extends StatefulWidget {
  const HomePage({super.key});

  @override
  State<HomePage> createState() => _HomePageState();
}

class _HomePageState extends State<HomePage> {
  final TextEditingController _themeController = TextEditingController();
  bool _isStarting = false;

  @override
  void dispose() {
    _themeController.dispose();
    super.dispose();
  }

  Future<void> _startTest() async {
    if (_isStarting) return;

    final String theme = _themeController.text.trim();
    if (theme.isEmpty) {
      ScaffoldMessenger.of(context)
        ..hideCurrentSnackBar()
        ..showSnackBar(const SnackBar(content: Text("Введите тему")));
      return;
    }

    _isStarting = true;
    try {
      if ((await ApiKeyStorage.read()).isEmpty) {
        if (!mounted || !await ApiKeyDialog.show(context)) return;
      }
      if (!mounted) return;

      await Navigator.of(context).pushNamed(
        TestPage.routeName,
        arguments: theme,
      );
    } finally {
      _isStarting = false;
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: AppColors.primaryBackgroundColor,
      appBar: Widgets.appBar(
        actions: [
          IconButton(
            tooltip: "API-ключ",
            icon: const Icon(Icons.key),
            onPressed: () => ApiKeyDialog.show(context),
          ),
        ],
      ),
      body: Center(
        child: SingleChildScrollView(
          child: Widgets.scaffoldContainer(
            Column(
              children: [
                Widgets.text(
                    "Данная обучалка помогает расширять словарный запас на английском языке используя ИИ и специальную технику запоминания слов."),
                Widgets.text(
                    "Вы вводите тему и начинаете тест. Вам дается тест со словами связанными с введенной темой и их переводами. Отвечайте на вопросы, чтобы проверить свой словарный запас и получить итоговый результат с разбором ошибок."),
                SizedBox(height: 15),
                Widgets.field("Введите тему", _themeController),
                Widgets.button("Начать тест", _startTest),
              ],
            ),
          ),
        ),
      ),
    );
  }
}
