import 'package:flutter/material.dart';

class LegalLinks extends StatelessWidget {
  const LegalLinks({super.key});

  @override
  Widget build(BuildContext context) {
    final linkStyle = Theme.of(context).textTheme.labelMedium?.copyWith(
      color: Theme.of(context).colorScheme.secondary,
      decoration: TextDecoration.underline,
    );
    final baseStyle = Theme.of(context).textTheme.labelMedium;

    return Wrap(
      children: [
        Text('Devam ederek ', style: baseStyle),
        _LegalLink(
          text: 'KVKK Aydınlatma Metni',
          message: 'KVKK metni yakında eklenecek',
          style: linkStyle,
        ),
        Text(' ve ', style: baseStyle),
        _LegalLink(
          text: 'Kullanıcı Sözleşmesi',
          message: 'Sözleşme yakında eklenecek',
          style: linkStyle,
        ),
        Text('\'ni kabul etmiş olursunuz.', style: baseStyle),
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
