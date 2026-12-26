import 'package:despesas_app/app/components/transaction_form.dart';
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  const cases = <String, double?>{
    '10,50': 10.5,
    '10.50': 10.5,
    '1.234,56': 1234.56,
    '50': 50,
    '1,2,3': null,
    'abc': null,
  };

  cases.forEach((input, expected) {
    testWidgets('valor "$input" resulta em $expected', (tester) async {
      double? submitted;
      await tester.pumpWidget(MaterialApp(
        home: Scaffold(
          body: TransactionForm(onSubmit: (_, value, __) => submitted = value),
        ),
      ));
      await tester.enterText(find.byType(TextField).at(0), 'Mercado');
      await tester.enterText(find.byType(TextField).at(1), input);
      await tester.tap(find.text('Nova Transação'));

      expect(submitted, expected);
    });
  });
}
