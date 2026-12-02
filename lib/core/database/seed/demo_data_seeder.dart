import 'package:drift/drift.dart';

import '../app_database.dart';
import '../tables/app_enums.dart';

/// Debug-only clinic demo data. Assumes reference [seedDatabase] already ran.
abstract final class DemoDataSeeder {
  /// Fills realistic demo rows for manual UI exploration.
  static Future<void> seed(AppDatabase db) async {
    final now = DateTime.now().toUtc();
    final wall = DateTime.now();
    final today = DateTime(wall.year, wall.month, wall.day);
    final tomorrow = today.add(const Duration(days: 1));

    final usd = await (db.select(db.currencies)..where((t) => t.code.equals('USD'))).getSingle();
    final syp = await (db.select(db.currencies)..where((t) => t.code.equals('SYP'))).getSingle();
    final cat = await (db.select(db.species)..where((t) => t.nameAr.equals('قط'))).getSingle();
    final dog = await (db.select(db.species)..where((t) => t.nameAr.equals('كلب'))).getSingle();
    final horse = await (db.select(db.species)..where((t) => t.nameAr.equals('حصان'))).getSingle();
    final vaccines = await db.select(db.vaccines).get();
    final rabies = vaccines.firstWhere((v) => v.nameAr.contains('الكلب'));

    final locStable = await db
        .into(db.locations)
        .insert(
          LocationsCompanion.insert(
            name: 'إسطبل النور',
            address: const Value('ريف دمشق'),
            createdAt: Value(now),
            updatedAt: Value(now),
          ),
        );
    final locFarm = await db
        .into(db.locations)
        .insert(
          LocationsCompanion.insert(
            name: 'مزرعة الأمل',
            address: const Value('حلب'),
            createdAt: Value(now),
            updatedAt: Value(now),
          ),
        );

    final ownerSpecs = <({String name, String phone})>[
      (name: 'أحمد الخطيب', phone: '0944111222'),
      (name: 'سارة منصور', phone: '0933444555'),
      (name: 'خالد العلي', phone: '0999888777'),
      (name: 'ليلى حسن', phone: '0955666777'),
      (name: 'محمود فارس', phone: '0988123456'),
    ];
    final ownerIds = <int>[];
    for (final o in ownerSpecs) {
      ownerIds.add(
        await db
            .into(db.owners)
            .insert(
              OwnersCompanion.insert(
                name: o.name,
                phone: Value(o.phone),
                createdAt: Value(now),
                updatedAt: Value(now),
              ),
            ),
      );
    }

    Future<int> patient({
      required int ownerId,
      required int speciesId,
      required String name,
      int? locationId,
      HorseUsage? usage,
    }) {
      return db
          .into(db.patients)
          .insert(
            PatientsCompanion.insert(
              ownerId: ownerId,
              speciesId: speciesId,
              name: name,
              locationId: Value(locationId),
              usage: Value(usage),
              createdAt: Value(now),
              updatedAt: Value(now),
            ),
          );
    }

    final pCat1 = await patient(ownerId: ownerIds[0], speciesId: cat.id, name: 'مشمش');
    final pCat2 = await patient(ownerId: ownerIds[1], speciesId: cat.id, name: 'لولو');
    final pDog1 = await patient(ownerId: ownerIds[0], speciesId: dog.id, name: 'ريكس');
    final pDog2 = await patient(ownerId: ownerIds[2], speciesId: dog.id, name: 'ماكس');
    final pDog3 = await patient(ownerId: ownerIds[3], speciesId: dog.id, name: 'بيلا');
    final pHorse1 = await patient(
      ownerId: ownerIds[2],
      speciesId: horse.id,
      name: 'صقر',
      locationId: locStable,
      usage: HorseUsage.sport,
    );
    final pHorse2 = await patient(
      ownerId: ownerIds[4],
      speciesId: horse.id,
      name: 'نجمة',
      locationId: locFarm,
      usage: HorseUsage.breeding,
    );
    final pHorse3 = await patient(
      ownerId: ownerIds[4],
      speciesId: horse.id,
      name: 'ريحان',
      locationId: locStable,
      usage: HorseUsage.leisure,
    );

    final supplierId = await db
        .into(db.suppliers)
        .insert(
          SuppliersCompanion.insert(
            name: 'مستودع الشام للأدوية',
            phone: const Value('0112345678'),
            createdAt: Value(now),
            updatedAt: Value(now),
          ),
        );

    Future<({int productId, int batchId})> productWithBatch({
      required String name,
      required int sellPrice,
      required int reorder,
      required int qtyScaled,
      DateTime? expiry,
      String? category,
      bool vaccine = false,
    }) async {
      final productId = await db
          .into(db.products)
          .insert(
            ProductsCompanion.insert(
              nameAr: name,
              category: Value(category),
              sellPriceMinor: Value(sellPrice),
              sellCurrencyId: Value(usd.id),
              reorderLevelQty: Value(reorder),
              isVaccine: Value(vaccine),
              createdAt: Value(now),
              updatedAt: Value(now),
            ),
          );
      final batchId = await db
          .into(db.stockBatches)
          .insert(
            StockBatchesCompanion.insert(
              productId: productId,
              supplierId: Value(supplierId),
              lotNumber: Value('LOT-${productId.toString().padLeft(3, '0')}'),
              expiryDate: Value(expiry),
              qtyRemaining: qtyScaled,
              costMinor: sellPrice ~/ 2,
              costCurrencyId: usd.id,
              costRateE4: 10000,
              receivedAt: now.subtract(const Duration(days: 10)),
              createdAt: Value(now),
              updatedAt: Value(now),
            ),
          );
      await db
          .into(db.stockMovements)
          .insert(
            StockMovementsCompanion.insert(
              batchId: batchId,
              productId: productId,
              type: StockMovementType.receive,
              qtyDelta: qtyScaled,
              notes: const Value('بذرة تجريبية'),
              createdAt: Value(now),
              updatedAt: Value(now),
            ),
          );
      return (productId: productId, batchId: batchId);
    }

    await productWithBatch(
      name: 'أموكسيسيلين شراب',
      sellPrice: 1500,
      reorder: 500,
      qtyScaled: 2000,
      expiry: now.add(const Duration(days: 200)),
      category: 'مضاد حيوي',
    );
    await productWithBatch(
      name: 'إيفرمكتين',
      sellPrice: 3200,
      reorder: 300,
      qtyScaled: 150, // under reorder
      expiry: now.add(const Duration(days: 90)),
      category: 'طفيليات',
    );
    await productWithBatch(
      name: 'مسكن ألم',
      sellPrice: 800,
      reorder: 200,
      qtyScaled: 100, // under reorder
      expiry: now.add(const Duration(days: 25)), // expiring soon
      category: 'مسكنات',
    );
    await productWithBatch(
      name: 'قطرة عين',
      sellPrice: 600,
      reorder: 100,
      qtyScaled: 800,
      expiry: now.add(const Duration(days: 12)), // expiring 7–30
    );
    await productWithBatch(
      name: 'فيتامينات عامة',
      sellPrice: 400,
      reorder: 200,
      qtyScaled: 1200,
      expiry: now.add(const Duration(days: 400)),
    );
    await productWithBatch(
      name: 'محلول ملحي',
      sellPrice: 250,
      reorder: 500,
      qtyScaled: 3000,
      expiry: now.add(const Duration(days: 180)),
    );
    await productWithBatch(
      name: 'مضاد التهاب جلدي',
      sellPrice: 1100,
      reorder: 150,
      qtyScaled: 80, // low
      expiry: now.add(const Duration(days: 5)), // soon
    );
    await productWithBatch(
      name: 'لقاح داء الكلب',
      sellPrice: 5000,
      reorder: 50,
      qtyScaled: 400,
      expiry: now.add(const Duration(days: 300)),
      vaccine: true,
    );
    await productWithBatch(
      name: 'ضمادات معقمة',
      sellPrice: 200,
      reorder: 100,
      qtyScaled: 5000,
      expiry: now.add(const Duration(days: 500)),
    );
    await productWithBatch(
      name: 'مطهر جروح',
      sellPrice: 350,
      reorder: 200,
      qtyScaled: 90, // low
      expiry: now.add(const Duration(days: 60)),
    );

    Future<void> appointment({
      required int patientId,
      required int ownerId,
      required DateTime start,
      required String title,
      AppointmentType type = AppointmentType.checkup,
      int? locationId,
    }) async {
      await db
          .into(db.appointments)
          .insert(
            AppointmentsCompanion.insert(
              patientId: patientId,
              ownerId: ownerId,
              startAt: start,
              endAt: Value(start.add(const Duration(minutes: 30))),
              title: title,
              type: Value(type),
              status: const Value(AppointmentStatus.scheduled),
              locationId: Value(locationId),
              createdAt: Value(now),
              updatedAt: Value(now),
            ),
          );
    }

    await appointment(
      patientId: pCat1,
      ownerId: ownerIds[0],
      start: today.add(const Duration(hours: 10)),
      title: 'فحص مشمش',
    );
    await appointment(
      patientId: pDog1,
      ownerId: ownerIds[0],
      start: today.add(const Duration(hours: 11, minutes: 30)),
      title: 'تطعيم ريكس',
      type: AppointmentType.vaccine,
    );
    await appointment(
      patientId: pHorse1,
      ownerId: ownerIds[2],
      start: today.add(const Duration(hours: 14)),
      title: 'زيارة ميدانية لصقر',
      type: AppointmentType.followUp,
      locationId: locStable,
    );
    await appointment(
      patientId: pCat2,
      ownerId: ownerIds[1],
      start: tomorrow.add(const Duration(hours: 9)),
      title: 'متابعة لولو',
      type: AppointmentType.followUp,
    );
    await appointment(
      patientId: pDog2,
      ownerId: ownerIds[2],
      start: tomorrow.add(const Duration(hours: 12)),
      title: 'جراحة بسيطة لماكس',
      type: AppointmentType.surgery,
    );
    await appointment(
      patientId: pHorse2,
      ownerId: ownerIds[4],
      start: tomorrow.add(const Duration(hours: 16)),
      title: 'فحص نجمة',
      locationId: locFarm,
    );

    Future<void> dueVaccine(int patientId, {required int daysAgoGiven, required int dueInDays}) {
      return db
          .into(db.vaccinationRecords)
          .insert(
            VaccinationRecordsCompanion.insert(
              patientId: patientId,
              vaccineId: rabies.id,
              givenAt: now.subtract(Duration(days: daysAgoGiven)),
              nextDueDate: Value(now.add(Duration(days: dueInDays))),
              createdAt: Value(now),
              updatedAt: Value(now),
            ),
          );
    }

    await dueVaccine(pDog1, daysAgoGiven: 360, dueInDays: -2); // overdue
    await dueVaccine(pCat1, daysAgoGiven: 350, dueInDays: 5); // due soon
    await dueVaccine(pHorse1, daysAgoGiven: 170, dueInDays: 10);

    final invUsd = await db
        .into(db.invoices)
        .insert(
          InvoicesCompanion.insert(
            ownerId: ownerIds[0],
            currencyId: usd.id,
            status: const Value(InvoiceStatus.draft),
            subtotalMinor: const Value(3500),
            totalMinor: const Value(3500),
            totalBaseMinor: const Value(3500),
            notes: const Value('فاتورة تجريبية دولار'),
            createdAt: Value(now),
            updatedAt: Value(now),
          ),
        );
    await db
        .into(db.invoiceItems)
        .insert(
          InvoiceItemsCompanion.insert(
            invoiceId: invUsd,
            kind: InvoiceItemKind.service,
            description: 'فحص سريري',
            qty: const Value(100),
            unitPriceMinor: 3500,
            lineTotalMinor: 3500,
            createdAt: Value(now),
            updatedAt: Value(now),
          ),
        );

    final invSyp = await db
        .into(db.invoices)
        .insert(
          InvoicesCompanion.insert(
            ownerId: ownerIds[2],
            currencyId: syp.id,
            status: const Value(InvoiceStatus.issued),
            rateE4: const Value(15000000),
            subtotalMinor: const Value(250000),
            totalMinor: const Value(250000),
            totalBaseMinor: const Value(1667),
            issuedAt: Value(now),
            notes: const Value('فاتورة تجريبية ليرة'),
            createdAt: Value(now),
            updatedAt: Value(now),
          ),
        );
    await db
        .into(db.invoiceItems)
        .insert(
          InvoiceItemsCompanion.insert(
            invoiceId: invSyp,
            kind: InvoiceItemKind.product,
            description: 'أدوية',
            qty: const Value(100),
            unitPriceMinor: 250000,
            lineTotalMinor: 250000,
            createdAt: Value(now),
            updatedAt: Value(now),
          ),
        );

    // Silence unused warnings for horse patients used only for seed presence.
    assert(pDog3 > 0 && pHorse3 > 0);
  }

  /// Deletes operational clinic rows; keeps reference seed tables.
  static Future<void> clearClinicData(AppDatabase db) async {
    // FK-safe order (children first).
    const tables = [
      'visit_attachments',
      'invoice_items',
      'payments',
      'invoices',
      'prescription_items',
      'prescriptions',
      'prescription_template_items',
      'prescription_templates',
      'stock_movements',
      'stock_batches',
      'products',
      'suppliers',
      'vaccination_records',
      'dewormings',
      'patient_allergies',
      'patient_weights',
      'visits',
      'appointments',
      'reminders',
      'expenses',
      'patients',
      'owners',
      'locations',
      'backups_log',
    ];
    await db.customStatement('PRAGMA foreign_keys = OFF');
    try {
      for (final t in tables) {
        await db.customStatement('DELETE FROM $t');
      }
    } finally {
      await db.customStatement('PRAGMA foreign_keys = ON');
    }
  }
}
