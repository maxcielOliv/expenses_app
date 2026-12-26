import 'package:despesas_app/adapters/transaction_hive_adapter.dart';
import 'package:despesas_app/app/models/transaction.dart';
import 'package:hive_flutter/adapters.dart';
import 'package:path_provider/path_provider.dart';

class HiveConfig {
  static const _transactionsBox = 'transacoes';

  static Box<Transaction> get transactions =>
      Hive.box<Transaction>(_transactionsBox);

  static Future<void> start() async {
    // Diretório persistente: o de cache pode ser limpo pelo sistema.
    final dir = await getApplicationSupportDirectory();
    await open(dir.path);
  }

  static Future<void> open(String path) async {
    Hive.init(path);

    final adapter = TransactionHiveAdapter();
    if (!Hive.isAdapterRegistered(adapter.typeId)) {
      Hive.registerAdapter(adapter);
    }

    await Hive.openBox<Transaction>(_transactionsBox);
  }
}
