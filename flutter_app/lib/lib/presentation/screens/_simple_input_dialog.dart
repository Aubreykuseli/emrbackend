import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:mustteach_emr/config/theme.dart';
import 'package:mustteach_emr/core/localization/app_strings.dart';

class SimpleInputDialog extends StatefulWidget {
  final String label;
  const SimpleInputDialog({Key? key, required this.label}) : super(key: key);

  @override
  State<SimpleInputDialog> createState() => _SimpleInputDialogState();
}

class _SimpleInputDialogState extends State<SimpleInputDialog> {
  final _controller = TextEditingController();

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Consumer(
      builder: (context, ref, _) {
        return AlertDialog(
          title: Text(widget.label),
          content: TextField(controller: _controller),
          actions: [
            TextButton(
              onPressed: () => Navigator.of(context).pop(),
              child: Text(AppStrings.t(ref, 'cancel')),
            ),
            ElevatedButton(
              onPressed: () => Navigator.of(context).pop(_controller.text.trim()),
              child: Text(AppStrings.t(ref, 'ok')),
            ),
          ],
        );
      },
    );
  }
}
