// Teste básico de widget para o Squat Counter.

import 'package:flutter_test/flutter_test.dart';

import 'package:squat_counter/main.dart';

void main() {
  testWidgets('App inicia corretamente', (WidgetTester tester) async {
    await tester.pumpWidget(const SquatCounterApp());

    // Verifica que a tela inicial carrega com o título
    expect(find.text('Squat Counter'), findsOneWidget);
    expect(find.text('Escolha seu modo de treino'), findsOneWidget);
  });
}
