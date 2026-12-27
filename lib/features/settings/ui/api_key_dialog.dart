import 'package:english_learning/config/colors.dart';
import 'package:english_learning/core/storage/api_key_storage.dart';
import 'package:flutter/material.dart';

/// Asks for the Groq API key and saves it on this device.
class ApiKeyDialog extends StatefulWidget {
  final String initialKey;

  const ApiKeyDialog({super.key, required this.initialKey});

  /// Returns true if a key was saved.
  static Future<bool> show(BuildContext context) async {
    final String currentKey = await ApiKeyStorage.read();
    if (!context.mounted) return false;

    final bool? saved = await showDialog<bool>(
      context: context,
      builder: (context) => ApiKeyDialog(initialKey: currentKey),
    );
    return saved ?? false;
  }

  @override
  State<ApiKeyDialog> createState() => _ApiKeyDialogState();
}

class _ApiKeyDialogState extends State<ApiKeyDialog> {
  late final TextEditingController _controller =
      TextEditingController(text: widget.initialKey);
  bool _isHidden = true;
  String? _error;

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  Future<void> _save() async {
    final String? error = ApiKeyStorage.validate(_controller.text);
    if (error != null) {
      setState(() => _error = error);
      return;
    }

    await ApiKeyStorage.save(_controller.text);
    if (mounted) Navigator.of(context).pop(true);
  }

  Future<void> _clear() async {
    await ApiKeyStorage.clear();
    if (mounted) Navigator.of(context).pop(false);
  }

  @override
  Widget build(BuildContext context) {
    return AlertDialog(
      scrollable: true,
      title: const Text("API-ключ Groq"),
      content: Column(
        mainAxisSize: MainAxisSize.min,
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          const Text("Создайте бесплатный ключ на сайте и вставьте его сюда:"),
          const SelectableText(
            "https://console.groq.com/keys",
            style: TextStyle(fontWeight: FontWeight.bold),
          ),
          const SizedBox(height: 16),
          TextField(
            controller: _controller,
            autofocus: true,
            obscureText: _isHidden,
            autocorrect: false,
            enableSuggestions: false,
            onSubmitted: (_) => _save(),
            decoration: InputDecoration(
              hintText: "gsk_...",
              errorText: _error,
              border: const OutlineInputBorder(),
              suffixIcon: IconButton(
                tooltip: _isHidden ? "Показать" : "Скрыть",
                icon: Icon(
                  _isHidden ? Icons.visibility : Icons.visibility_off,
                ),
                onPressed: () => setState(() => _isHidden = !_isHidden),
              ),
            ),
          ),
          const SizedBox(height: 8),
          const Text(
            "Ключ хранится только на этом устройстве.",
            style: TextStyle(fontSize: 12),
          ),
        ],
      ),
      actions: [
        if (widget.initialKey.isNotEmpty)
          TextButton(onPressed: _clear, child: const Text("Удалить")),
        TextButton(
          onPressed: () => Navigator.of(context).pop(false),
          child: const Text("Отмена"),
        ),
        FilledButton(
          style: FilledButton.styleFrom(
            backgroundColor: AppColors.secondaryMainAccent,
          ),
          onPressed: _save,
          child: const Text("Сохранить"),
        ),
      ],
    );
  }
}
