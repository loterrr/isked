import 'package:drift/drift.dart';
import 'package:drift/wasm.dart';

QueryExecutor openDatabaseConnection() => DatabaseConnection.delayed(
  Future(() async {
    final result = await WasmDatabase.open(
      databaseName: 'isked',
      sqlite3Uri: Uri.base.resolve('sqlite3.wasm'),
      driftWorkerUri: Uri.base.resolve('drift_worker.js'),
    );
    if (result.chosenImplementation == WasmStorageImplementation.inMemory) {
      await result.resolvedExecutor.close();
      throw StateError(
        'Persistent browser storage is unavailable. Open iSked in a standard browser window with site storage enabled.',
      );
    }
    return result.resolvedExecutor;
  }),
);
