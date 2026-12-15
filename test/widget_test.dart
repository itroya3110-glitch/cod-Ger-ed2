import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:vetet/main.dart';

void main() {
  testWidgets('VetEtApp muestra pantalla de inicio de sesión', (tester) async {
    await tester.pumpWidget(const ProviderScope(child: VetEtApp()));
    await tester.pump(const Duration(seconds: 2));
    await tester.pumpAndSettle();

    expect(find.text('VetET'), findsOneWidget);
    expect(find.text('Entrar'), findsOneWidget);
  });
}
