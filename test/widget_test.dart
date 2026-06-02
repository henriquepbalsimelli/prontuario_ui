import 'package:flutter_test/flutter_test.dart';
import 'package:shared_preferences/shared_preferences.dart';

import 'package:prontuario_ui/app/prontuario_app.dart';

void main() {
  testWidgets('Login page renders key fields', (WidgetTester tester) async {
    SharedPreferences.setMockInitialValues({});
    await tester.pumpWidget(const ProntuarioApp());
    await tester.pumpAndSettle();

    expect(find.text('Entrar'), findsAtLeastNWidgets(1));
    expect(find.text('E-mail'), findsOneWidget);
    expect(find.text('Senha'), findsOneWidget);
    expect(find.text('Esqueci minha senha'), findsOneWidget);
    expect(find.text('Login social'), findsOneWidget);
  });
}
