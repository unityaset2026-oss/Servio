import 'package:flutter/material.dart';
import 'package:flutter/services.dart';

class OtpCodeFields extends StatelessWidget {
  const OtpCodeFields({
    required this.controllers,
    required this.focusNodes,
    required this.onChanged,
    required this.onBackspaceOnEmpty,
    super.key,
  });

  final List<TextEditingController> controllers;
  final List<FocusNode> focusNodes;
  final void Function(int index, String value) onChanged;
  final void Function(int index) onBackspaceOnEmpty;

  @override
  Widget build(BuildContext context) {
    return Row(
      mainAxisAlignment: MainAxisAlignment.spaceBetween,
      children: List.generate(controllers.length, (index) {
        return SizedBox(
          width: 48,
          child: Focus(
            onKeyEvent: (_, event) {
              if (event is KeyDownEvent &&
                  event.logicalKey == LogicalKeyboardKey.backspace &&
                  controllers[index].text.isEmpty) {
                onBackspaceOnEmpty(index);
              }
              return KeyEventResult.ignored;
            },
            child: TextField(
              controller: controllers[index],
              focusNode: focusNodes[index],
              textAlign: TextAlign.center,
              keyboardType: TextInputType.number,
              maxLength: 1,
              inputFormatters: [FilteringTextInputFormatter.digitsOnly],
              style: Theme.of(context).textTheme.titleLarge,
              decoration: const InputDecoration(counterText: ''),
              onChanged: (value) => onChanged(index, value),
            ),
          ),
        );
      }),
    );
  }
}
