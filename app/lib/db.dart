import 'package:path/path.dart' as p;
import 'package:sqflite/sqflite.dart';

import 'invoice_parser.dart';

/// Stock lines, one row per product lot. Local SQLite only.
class StockDb {
  StockDb._(this._db);
  final Database _db;

  static Future<StockDb> open() async {
    final path = p.join(await getDatabasesPath(), 'pharma.db');
    final db = await openDatabase(path, version: 1, onCreate: (db, _) async {
      await db.execute('''
        CREATE TABLE stock (
          id INTEGER PRIMARY KEY AUTOINCREMENT,
          name TEXT NOT NULL,
          lot TEXT NOT NULL DEFAULT '',
          expiry TEXT NOT NULL DEFAULT '',
          qty INTEGER NOT NULL,
          unit_price REAL
        )''');
    });
    return StockDb._(db);
  }

  Future<void> addLines(List<InvoiceLine> lines) async {
    final batch = _db.batch();
    for (final l in lines) {
      batch.insert('stock', {
        'name': l.name,
        'lot': l.lot,
        'expiry': l.expiry,
        'qty': l.qty,
        'unit_price': l.unitPrice,
      });
    }
    await batch.commit(noResult: true);
  }

  Future<List<Map<String, Object?>>> all() =>
      _db.query('stock', orderBy: 'expiry, name');

  Future<void> delete(int id) => _db.delete('stock', where: 'id = ?', whereArgs: [id]);
}

/// Alert rules. Keep in one place so the screen and tests agree.
const lowStockQty = 5;
const expiringWithinDays = 90;

/// Returns the alert text for a row, or null when nothing is wrong.
String? alertFor(Map<String, Object?> row, DateTime today) {
  final qty = row['qty'] as int;
  final expiry = row['expiry'] as String;
  if (qty <= lowStockQty) return 'stock bas ($qty)';
  final m = RegExp(r'^(\d{2})/(\d{4})$').firstMatch(expiry);
  if (m == null) return null;
  // last day of the expiry month
  final end = DateTime(int.parse(m.group(2)!), int.parse(m.group(1))! + 1, 0);
  final days = end.difference(today).inDays;
  if (days < 0) return 'périmé';
  if (days <= expiringWithinDays) return 'expire dans $days jours';
  return null;
}
