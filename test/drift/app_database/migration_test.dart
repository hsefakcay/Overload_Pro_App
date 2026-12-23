import 'package:drift_dev/api/migrations_native.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:overload_pro_app/product/database/app_database.dart';

import 'generated/schema.dart';

/// Every schema version is dumped to `drift_schemas/` with
/// `dart run drift_dev make-migrations`. When the schema changes, bump
/// `schemaVersion`, dump the new version and add a test here that migrates
/// from each older version with data in it. No migration may delete data.
void main() {
  late SchemaVerifier verifier;

  setUpAll(() => verifier = SchemaVerifier(GeneratedHelper()));

  test('the current schema matches the latest dumped version', () async {
    final schema = await verifier.schemaAt(1);
    final db = AppDatabase(schema.newConnection());
    await verifier.migrateAndValidate(db, db.schemaVersion);
    await db.close();
  });
}
