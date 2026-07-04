import 'package:flutter/material.dart';

import '../../../../core/localization/l10n_extensions.dart';

class LegalLinks extends StatelessWidget {
  const LegalLinks({super.key});

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    final linkStyle = Theme.of(context).textTheme.labelMedium?.copyWith(
      color: Theme.of(context).colorScheme.secondary,
      decoration: TextDecoration.underline,
    );
    final baseStyle = Theme.of(context).textTheme.labelMedium;

    return Wrap(
      children: [
        Text(l10n.continueByAcceptingPrefix, style: baseStyle),
        _LegalLink(
          text: l10n.kvkkClarificationText,
          message: l10n.kvkkComingSoon,
          style: linkStyle,
        ),
        Text(l10n.andText, style: baseStyle),
        _LegalLink(
          text: l10n.userAgreement,
          message: l10n.agreementComingSoon,
          style: linkStyle,
        ),
        Text(l10n.continueByAcceptingSuffix, style: baseStyle),
      ],
    );
  }
}

class _LegalLink extends StatelessWidget {
  const _LegalLink({
    required this.text,
    required this.message,
    required this.style,
  });

  final String text;
  final String message;
  final TextStyle? style;

  @override
  Widget build(BuildContext context) {
    return GestureDetector(
      onTap: () {
        ScaffoldMessenger.of(
          context,
        ).showSnackBar(SnackBar(content: Text(message)));
      },
      child: Text(text, style: style),
    );
  }
}
