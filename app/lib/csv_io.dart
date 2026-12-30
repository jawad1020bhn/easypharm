import 'dart:io';

import 'package:csv/csv.dart';
import 'package:path/path.dart' as p;
import 'package:path_provider/path_provider.dart';

import 'invoice_parser.dart';

const csvHeader = ['name', 'qty', 'unit_price', 'lot', 'expiry'];

/// Writes the lines to a CSV file in the temp dir and returns its path.
Future<String> exportLinesCsv(List<Map<String, Object?>> rows) async {
  final data = [
    csvHeader,
    for (final r in rows)
      [r['name'], r['qty'], r['unit_price'] ?? '', r['lot'], r['expiry']],
  ];
  final dir = await getTemporaryDirectory();
  final file = File(p.join(dir.path, 'stock.csv'));
  await file.writeAsString(ListToCsvConverter().convert(data));
  return file.path;
}

/// Reads a CSV with the header above. Rows that fail are returned, not dropped.
({List<InvoiceLine> lines, List<String> rejected}) importLinesCsv(String text) {
  final rows = CsvToListConverter(eol: '\n').convert(text);
  final lines = <InvoiceLine>[];
  final rejected = <String>[];
  for (final row in rows.skip(1)) {
    if (row.length < 2) {
      rejected.add(row.join(','));
      continue;
    }
    final qty = int.tryParse(row[1].toString());
    final name = row[0].toString().trim();
    if (name.isEmpty || qty == null || qty <= 0) {
      rejected.add(row.join(','));
      continue;
    }
    final price = row.length > 2 ? double.tryParse(row[2].toString()) : null;
    lines.add(InvoiceLine(
      name: name,
      qty: qty,
      unitPrice: price,
      lot: row.length > 3 ? row[3].toString() : '',
      expiry: row.length > 4 ? row[4].toString() : '',
      raw: row.join(','),
    ));
  }
  return (lines: lines, rejected: rejected);
}
