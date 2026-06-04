import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:servio/app.dart';

void main() {
  testWidgets('Servio app renders initial shell', (tester) async {
    await tester.pumpWidget(const ProviderScope(child: ServioApp()));

    expect(find.text('Başla'), findsOneWidget);
    expect(
      find.text('Teknik servis ihtiyaçlarınız için güvenli pazaryeri'),
      findsOneWidget,
    );
  });
}
