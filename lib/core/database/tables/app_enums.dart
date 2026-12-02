/// Domain enums stored via Drift [textEnum].
enum VisitKind { clinic, field }

enum StockMovementType { receive, dispense, adjust, waste, return_ }

enum InvoiceStatus { draft, issued, void_ }

enum InvoiceItemKind { service, product, vaccine, travel }

enum ReminderStatus { pending, fired, dismissed }

enum ReminderKind { appointment, vaccine, stock, debt, test }

enum ReminderSourceType { appointment, vaccinationRecord, stockBatch, invoice, patient, test }

enum HorseUsage { breeding, sport, leisure, work, other }

enum AppointmentType { checkup, vaccine, surgery, followUp, emergency }

enum AppointmentStatus { scheduled, attended, cancelled, noShow, completed }
