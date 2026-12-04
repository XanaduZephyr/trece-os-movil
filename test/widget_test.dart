import 'package:flutter_test/flutter_test.dart';
import 'package:trece_os_movil/main.dart';

void main() {
  testWidgets('Renderiza pantalla de autenticación TRECE OS', (WidgetTester tester) async {
    await tester.pumpWidget(const TreceOsApp());
    expect(find.text('TRECE OS'), findsOneWidget);
    expect(find.text('Inicia sesión'), findsOneWidget);
  });
}
