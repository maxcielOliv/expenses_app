import 'dart:io';

import 'package:despesas_app/app/models/transaction.dart';
import 'package:despesas_app/app/views/home_page.dart';
import 'package:despesas_app/config/hive_config.dart';
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:hive_flutter/adapters.dart';

void main() {
  late Directory dir;

  setUp(() async {
    dir = Directory.systemTemp.createTempSync('despesas_test');
    await HiveConfig.open(dir.path);
  });

  tearDown(() async {
    await Hive.close();
    dir.deleteSync(recursive: true);
  });

  Future<void> restart() async {
    await Hive.close();
    await HiveConfig.open(dir.path);
  }

  test('transação mantém todos os campos após reabrir', () async {
    final date = DateTime(2025, 4, 24, 22, 5);
    await HiveConfig.transactions.put(
      '1',
      Transaction(id: '1', title: 'Pão', value: 12.5, date: date),
    );
    await restart();

    final tr = HiveConfig.transactions.get('1')!;
    expect(tr.id, '1');
    expect(tr.title, 'Pão');
    expect(tr.value, 12.5);
    expect(tr.date, date);
  });

  testWidgets('lançar e excluir pela tela persiste após reabrir',
      (tester) async {
    Future<void> openApp() async {
      await tester.pumpWidget(const SizedBox());
      await tester.pumpWidget(const MaterialApp(home: HomePage()));
    }

    // A escrita em disco é assíncrona e precisa do relógio real.
    Future<void> tapAndRestart(Finder finder) async {
      await tester.runAsync(() async {
        await tester.tap(finder);
        await HiveConfig.transactions.flush();
      });
      await tester.pumpAndSettle();
      await tester.runAsync(restart);
      await openApp();
    }

    await openApp();
    await tester.tap(find.byType(FloatingActionButton));
    await tester.pumpAndSettle();
    await tester.enterText(find.byType(TextField).at(0), 'Mercado');
    await tester.enterText(find.byType(TextField).at(1), '50');
    await tapAndRestart(find.text('Nova Transação'));
    expect(find.text('Mercado'), findsOneWidget);

    await tapAndRestart(find.byIcon(Icons.delete));
    expect(find.text('Mercado'), findsNothing);
    expect(HiveConfig.transactions.isEmpty, isTrue);
  });
}
