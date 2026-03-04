import 'package:combustivel_fidelidade/main.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  testWidgets('calcula e exibe gasolina como recomendação', (tester) async {
    await tester.pumpWidget(const FuelApp());

    await tester.enterText(find.text('Preço do Álcool'), '4.00');
    await tester.enterText(find.text('Preço da Gasolina'), '5.00');

    await tester.tap(find.text('Calcular melhor opção'));
    await tester.pumpAndSettle();

    expect(find.textContaining('Recomendado: Gasolina'), findsOneWidget);
  });
}
