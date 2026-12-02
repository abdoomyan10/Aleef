import 'package:drift/drift.dart';

import '../../domain/quantity.dart';

/// Persists [Quantity] as integer ×100 in SQLite.
class QuantityConverter extends TypeConverter<Quantity, int> {
  const QuantityConverter();

  @override
  Quantity fromSql(int fromDb) => Quantity(fromDb);

  @override
  int toSql(Quantity value) => value.scaled;
}
