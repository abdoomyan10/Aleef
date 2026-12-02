# تقرير المرحلة 2 — عيادة أليف

## التحقق

- `fvm flutter analyze lib`: بدون أخطاء (ملاحظات info فقط: `deprecated value` / `prefer_const`)
- `fvm flutter test`: **59** اختباراً ناجحاً (بما فيها SchemaVerifier v1→v2)

## ما نُفّذ

### 1) Migration v2
- `schemaVersion = 2` + `onUpgrade` لأعمدة المواعيد/الزيارات/المنتجات/الوصفات + جداول قوالب الوصفات
- نسخة احتياطية لملف DB قبل الترحيل عبر `SqliteDatabaseOpener`
- `drift_schemas/drift_schema_v2.json` + `test/generated_migrations/schema_v2.dart`
- `@DataClassName('StockBatch')` لتفادي اسم Drift الخاطئ `StockBatche`

### 2) المخزون
- CRUD منتجات/موردين، استلام، جرد/إتلاف، نظرة عامة FEFO + شارات، مشاركة نواقص، تذكيرات مخزون
- ثابت: `qty_remaining == SUM(movements)`

### 3) المواعيد + الإعدادات + التنقل
- قائمة اليوم، تقويم، نموذج موعد، تعارض (مع تجاوز طارئ)، تكرار 90 يوماً، حضر←زيارة
- تذكيرات مواعيد + `ReminderScheduler.rebuildAll()` بعد الحفظ/الإلغاء/الحضور
- مدد افتراضية في `settings` + شاشة تحت «المزيد»
- Shell: اليوم | الملاك | المخزون | المزيد (`/today` الرئيسية)

### 4) الزيارات
- نموذج زيارة + مرفقات مضغوطة، سياسة ميداني للخيول، رسوم انتقال → بند `travel`
- Timeline + مخطط وزن (CustomPainter) في شاشة المريض

### 5) الصيدلية
- وصفات + قوالب، حاسبة جرعات + تنويه ثابت، تنبيه حساسية وفترة سحب قبل الصرف
- إعادة استخدام `DispenseProductUseCase` دون تغيير منطقه

## افتراضات المرحلة 2
موثّقة في [`docs/ASSUMPTIONS.md`](ASSUMPTIONS.md) (قسم Phase 2).

## حزم أُضيفت (بموافقة الخطة)
`share_plus`, `image_picker`, `flutter_image_compress`, `sqlite3` (مباشر لنسخة احتياطية قبل الترحيل).

## ما يلزم للمرحلة 3 (مقترح)
- شاشة حسابات كاملة (إصدار فاتورة/دفعات/ديون UI) وليس ملخص الزيارة فقط
- لقاحات UI وجدول تطعيم المريض
- PDF / طباعة / واتساب خارج النطاق الحالي
- نسخ احتياطي UI (`backup/` ما زال stub)
- تقارير مالية ومصروفات
- تحسين نموذج الموعد (تحميل موعد للتعديل، اختيار مريض/مالك من القوائم)
- اختبارات widget للشاشات الرئيسية إن لزم

## ملاحظات تشغيل
- التشغيل على جهاز فعلي لم يُنفَّذ هنا (حسب قواعد المشروع: لا emulator إلا بطلب). يُنصح بالتحقق اليدوي: إنشاء موعد → حضر → زيارة → صرف، واستلام مخزون + جرد.

## إصلاحات ما بعد المرحلة 2

### نموذج الموعد
- `getAppointment` + `GetAppointmentUseCase`؛ مسار `/appointments/:id/edit`
- منتقي مالك/مريض قابل للبحث مع إضافة سريعة؛ ربط `onTap` من اليوم والتقويم
- الحفظ عند التعديل يمرّر `id`/`excludeId` ويُبقي `rebuildAll()` للتذكيرات

### Analyze
- `fvm flutter analyze`: **No issues found** (إصلاح `prefer_const` و`DropdownButtonFormField.initialValue`)

### اختبارات widget
- `test/helpers/pump_app.dart` (ScreenUtil + RTL + AppTheme)
- حالات loading/empty/data لـ اليوم والمخزون؛ منتقي المالك + عنوان التعديل لنموذج الموعد

### افتراضات
- محدّثة في [`ASSUMPTIONS.md`](ASSUMPTIONS.md)
