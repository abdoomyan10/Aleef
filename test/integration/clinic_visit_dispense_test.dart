import 'package:drift/drift.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:template/core/database/app_database.dart';
import 'package:template/core/database/tables/app_enums.dart';
import 'package:template/core/domain/quantity.dart';
import 'package:template/features/appointments/data/repositories/appointments_repository_impl.dart';
import 'package:template/features/appointments/domain/repositories/appointments_repository.dart';
import 'package:template/features/appointments/domain/usecases/mark_appointment_attended_usecase.dart';
import 'package:template/features/appointments/domain/usecases/save_appointment_usecase.dart';
import 'package:template/features/inventory/data/repositories/inventory_repository_impl.dart';
import 'package:template/features/inventory/domain/repositories/inventory_repository.dart';
import 'package:template/features/inventory/domain/usecases/receive_stock_usecase.dart';
import 'package:template/features/pharmacy/data/repositories/pharmacy_repository_impl.dart';
import 'package:template/features/pharmacy/domain/repositories/pharmacy_repository.dart';
import 'package:template/features/pharmacy/domain/usecases/dispense_product_usecase.dart';
import 'package:template/features/visits/data/repositories/visits_repository_impl.dart';
import 'package:template/features/visits/domain/repositories/visits_repository.dart';
import 'package:template/features/visits/domain/usecases/ensure_draft_invoice_for_visit_usecase.dart';

import 'helpers/fake_reminder_scheduler.dart';
import 'helpers/integration_db.dart';

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();

  late AppDatabase db;
  late FakeReminderScheduler scheduler;

  setUp(() async {
    db = await openMemoryDb();
    scheduler = FakeReminderScheduler();
  });

  tearDown(() => db.close());

  test('appointment → attend → visit → dispense reduces stock with invariant', () async {
    final now = DateTime.now().toUtc();
    final usd = await (db.select(db.currencies)..where((t) => t.code.equals('USD'))).getSingle();
    final species = await (db.select(db.species)..where((t) => t.nameAr.equals('كلب'))).getSingle();

    final ownerId = await db
        .into(db.owners)
        .insert(OwnersCompanion.insert(name: 'مالك', createdAt: Value(now), updatedAt: Value(now)));
    final patientId = await db
        .into(db.patients)
        .insert(
          PatientsCompanion.insert(
            ownerId: ownerId,
            speciesId: species.id,
            name: 'ريكس',
            createdAt: Value(now),
            updatedAt: Value(now),
          ),
        );

    final inventory = InventoryRepositoryImpl(db);
    final receive = ReceiveStockUseCase(inventory, scheduler);
    final productId = await db
        .into(db.products)
        .insert(
          ProductsCompanion.insert(
            nameAr: 'دواء',
            sellPriceMinor: const Value(1000),
            sellCurrencyId: Value(usd.id),
            createdAt: Value(now),
            updatedAt: Value(now),
          ),
        );
    final received = await receive(
      ReceiveStockParams(
        productId: productId,
        qty: const Quantity(1000),
        costMinor: 100,
        costCurrencyId: usd.id,
      ),
    );
    expect(received.isSuccess, isTrue);

    final apptRepo = AppointmentsRepositoryImpl(db);
    final saveAppt = SaveAppointmentUseCase(apptRepo, scheduler);
    final mark = MarkAppointmentAttendedUseCase(apptRepo, scheduler);
    final start = DateTime.now().add(const Duration(days: 1));
    final startAt = DateTime(start.year, start.month, start.day, 10);

    final saved = await saveAppt(
      SaveAppointmentParams(
        patientId: patientId,
        ownerId: ownerId,
        startAt: startAt,
        endAt: startAt.add(const Duration(minutes: 30)),
        title: 'فحص',
      ),
    );
    expect(saved.isSuccess, isTrue);
    final apptId = saved.valueOrNull!.appointment.id;

    final attended = await mark(MarkAppointmentAttendedParams(apptId));
    expect(attended.isSuccess, isTrue);
    final visitId = attended.valueOrNull!.visitId;

    final visits = VisitsRepositoryImpl(db);
    final ensureInvoice = EnsureDraftInvoiceForVisitUseCase(visits);
    final invoiceResult = await ensureInvoice(
      EnsureDraftInvoiceForVisitParams(visitId: visitId, ownerId: ownerId),
    );
    expect(invoiceResult.isSuccess, isTrue);
    final invoiceId = invoiceResult.valueOrNull!.id;

    final dispense = DispenseProductUseCase(PharmacyRepositoryImpl(db));
    final dispensed = await dispense(
      DispenseProductParams(
        invoiceId: invoiceId,
        productId: productId,
        qty: const Quantity(250),
        unitPriceMinor: 1000,
      ),
    );
    expect(dispensed.isSuccess, isTrue);

    final batch = await (db.select(
      db.stockBatches,
    )..where((t) => t.productId.equals(productId) & t.deletedAt.isNull())).getSingle();
    final movements = await (db.select(
      db.stockMovements,
    )..where((t) => t.productId.equals(productId))).get();
    final sum = movements.fold<int>(0, (s, m) => s + m.qtyDelta);
    expect(batch.qtyRemaining, sum);
    expect(batch.qtyRemaining, 750);
    expect(movements.where((m) => m.type == StockMovementType.dispense), isNotEmpty);
  });
}
