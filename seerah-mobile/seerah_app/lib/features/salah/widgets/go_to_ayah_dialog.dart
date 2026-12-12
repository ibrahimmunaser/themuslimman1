import 'package:flutter/material.dart' hide Text;
import 'package:flutter/services.dart';
import 'package:seerah_app/core/widgets/localized_text.dart';

import '../../../core/theme/app_colors.dart';
import '../utils/quran_l10n.dart';

/// The theme's error red, moved toward white or black until it reads on the
/// dialog surface (the fixed red was 2.7 : 1 on the light themes).
Color readableErrorColor() {
  final bg = AppColors.surface;
  final toward = bg.computeLuminance() < 0.5 ? Colors.white : Colors.black;
  double ratio(Color a, Color b) {
    final la = a.computeLuminance(), lb = b.computeLuminance();
    return (la > lb ? la + 0.05 : lb + 0.05) / (la > lb ? lb + 0.05 : la + 0.05);
  }

  var color = AppColors.error;
  for (var i = 0; i < 12 && ratio(color, bg) < 4.6; i++) {
    color = Color.lerp(color, toward, 0.1)!;
  }
  return color;
}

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
              hintStyle: TextStyle(color: AppColors.textReadable),
              errorText: _error,
              errorStyle: TextStyle(color: readableErrorColor()),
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
