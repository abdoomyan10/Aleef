import 'package:flutter_test/flutter_test.dart';

import '../../helpers/test_database.dart';

/// Complementary smoke check for onCreate + seed (SchemaVerifier covers dump match).
void main() {
  test('schema version 1 creates all required tables and seeds', () async {
    final db = await openTestDatabase();
    addTearDown(db.close);

    expect(db.schemaVersion, 2);

    final tables = await db
        .customSelect(
          "SELECT name FROM sqlite_master WHERE type='table' AND name NOT LIKE 'sqlite_%' ORDER BY name",
        )
        .get();
    final names = tables.map((r) => r.read<String>('name')).toSet();

    const required = {
      'currencies',
      'exchange_rates',
      'species',
      'breeds',
      'settings',
      'owners',
      'locations',
      'patients',
      'patient_allergies',
      'patient_weights',
      'appointments',
      'visits',
      'visit_attachments',
      'vaccines',
      'vaccine_schedule_rules',
      'vaccination_records',
      'dewormings',
      'suppliers',
      'products',
      'stock_batches',
      'stock_movements',
      'prescriptions',
      'prescription_items',
      'prescription_templates',
      'prescription_template_items',
      'invoices',
      'invoice_items',
      'payments',
      'expenses',
      'expense_categories',
      'reminders',
      'backups_log',
    };

    for (final t in required) {
      expect(names.contains(t), isTrue, reason: 'missing table $t');
    }

    final currencies = await db.select(db.currencies).get();
    expect(currencies.any((c) => c.code == 'USD' && c.isBase), isTrue);
    expect(currencies.any((c) => c.code == 'SYP'), isTrue);

    final species = await db.select(db.species).get();
    expect(species.any((s) => s.isEquine), isTrue);

    final fk = await db.customSelect('PRAGMA foreign_keys').getSingle();
    expect(fk.read<int>('foreign_keys'), 1);
  });
}
