import 'package:flutter/material.dart';
import 'package:flutter/services.dart';

import '../../../../core/theme/app_colors.dart';

class OtpCodeFields extends StatelessWidget {
  const OtpCodeFields({
    required this.controllers,
    required this.focusNodes,
    required this.onChanged,
    required this.onBackspaceOnEmpty,
    this.hasError = false,
    super.key,
  });

  final List<TextEditingController> controllers;
  final List<FocusNode> focusNodes;
  final void Function(int index, String value) onChanged;
  final void Function(int index) onBackspaceOnEmpty;
  final bool hasError;

  void _handlePaste(String value) {
    if (value.length <= 1) return;
    final digits = value.replaceAll(RegExp(r'\D'), '');
    if (digits.length < controllers.length) return;

    for (var i = 0; i < controllers.length; i++) {
      controllers[i].text = digits[i];
      onChanged(i, digits[i]);
    }
    focusNodes.last.requestFocus();
  }

  @override
  Widget build(BuildContext context) {
    final errorBorder = hasError
        ? OutlineInputBorder(
            borderRadius: BorderRadius.circular(8),
            borderSide: const BorderSide(color: AppColors.error),
          )
        : null;

    return LayoutBuilder(
      builder: (context, constraints) {
        final availableWidth = constraints.maxWidth;
        final gapCount = controllers.length - 1;
        final gap = 8.0;
        final totalGap = gap * gapCount;
        final boxWidth = ((availableWidth - totalGap) / controllers.length)
            .clamp(40.0, 56.0);

        return Row(
          mainAxisAlignment: MainAxisAlignment.center,
          children: List.generate(controllers.length, (index) {
            return Padding(
              padding: EdgeInsets.only(right: index < gapCount ? gap : 0),
              child: SizedBox(
                width: boxWidth,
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
                    maxLengthEnforcement: MaxLengthEnforcement.none,
                    inputFormatters: [FilteringTextInputFormatter.digitsOnly],
                    style: Theme.of(context).textTheme.titleLarge,
                    decoration: InputDecoration(
                      counterText: '',
                      border: errorBorder,
                      enabledBorder: errorBorder,
                      focusedBorder: errorBorder,
                    ),
                    onChanged: (value) {
                      if (value.length > 1) {
                        _handlePaste(value);
                        return;
                      }
                      onChanged(index, value);
                    },
                  ),
                ),
              ),
            );
          }),
        );
      },
    );
  }
}
