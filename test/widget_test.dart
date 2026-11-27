import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:cliente_api_monedas/screens/login_screen.dart';

void main() {
  testWidgets('La pantalla de login muestra campos de usuario, clave y botón',
      (WidgetTester tester) async {
    await tester.pumpWidget(
      const MaterialApp(
        home: LoginScreen(),
      ),
    );

    expect(find.text('Usuario:'), findsOneWidget);
    expect(find.text('Clave:'), findsOneWidget);
    expect(find.text('Iniciar sesión'), findsOneWidget);
  });
}
