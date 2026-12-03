import 'package:flutter/material.dart' hide Text;
import 'package:flutter/services.dart';
import 'package:seerah_app/core/widgets/localized_text.dart';

import '../utils/quran_l10n.dart';

/// Number entry for one surah. The valid range is shown, and a number
/// outside it stays on this dialog with an error.
class GoToAyahDialog extends StatefulWidget {
  final int count;

  const GoToAyahDialog({super.key, required this.count});

  @override
  State<GoToAyahDialog> createState() => _GoToAyahDialogState();
}

class _GoToAyahDialogState extends State<GoToAyahDialog> {
  final _field = TextEditingController();
  String? _error;

  @override
  void dispose() {
    _field.dispose();
    super.dispose();
  }

  void _submit() {
    final number = int.tryParse(_field.text.trim());
    final count = widget.count;
    if (number == null || number < 1 || number > count) {
      setState(() {
        _error = qc(context, 'goToAyahInvalid', {'from': 1, 'to': count});
      });
      return;
    }
    Navigator.of(context).pop(number);
  }

  @override
  Widget build(BuildContext context) {
    final count = widget.count;
    return AlertDialog(
      title: Text(qc(context, 'goToAyah')),
      content: Column(
        mainAxisSize: MainAxisSize.min,
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Text(qc(context, 'goToAyahRange', {'from': 1, 'to': count})),
          const SizedBox(height: 12),
          TextField(
            key: const ValueKey('go-to-ayah-field'),
            controller: _field,
            autofocus: true,
            keyboardType: TextInputType.number,
            textDirection: TextDirection.ltr,
            inputFormatters: [FilteringTextInputFormatter.digitsOnly],
            decoration: InputDecoration(
              hintText: qc(context, 'goToAyahHint'),
              errorText: _error,
            ),
            onSubmitted: (_) => _submit(),
          ),
        ],
      ),
      actions: [
        TextButton(
          onPressed: () => Navigator.of(context).pop(),
          child: Text(qc(context, 'cancel')),
        ),
        FilledButton(
          key: const ValueKey('go-to-ayah-go'),
          onPressed: _submit,
          child: Text(qc(context, 'goToAyah')),
        ),
      ],
    );
  }
}
