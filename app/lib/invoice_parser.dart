// Turns OCR text of one facture into stock lines. Heuristic: the OCR layout of
// real factures is unknown until a sample is tested, so unmatched lines are kept
// for manual review instead of being guessed.

class InvoiceLine {
  final String name;
  final int qty;
  final double? unitPrice;
  final String lot;
  final String expiry; // MM/YYYY or empty
  final String raw;

  const InvoiceLine({
    required this.name,
    required this.qty,
    this.unitPrice,
    this.lot = '',
    this.expiry = '',
    this.raw = '',
  });
}

class ParseResult {
  final List<InvoiceLine> lines;
  final List<String> unmatched;
  const ParseResult(this.lines, this.unmatched);
}

final _expiry = RegExp(r'\b(0[1-9]|1[0-2])\s*[/\-.]\s*(20\d{2}|\d{2})\b');
final _price = RegExp(r'\b\d{1,6}[.,]\d{2}\b');
// lot numbers only after an explicit LOT label: bare tokens like 500MG are strengths
final _lot = RegExp(r'\bLOT\s*[:.]?\s*([A-Z0-9]{3,12})\b', caseSensitive: false);
final _int = RegExp(r'^\d{1,4}$');

ParseResult parseInvoiceText(String text) {
  final lines = <InvoiceLine>[];
  final unmatched = <String>[];

  for (final rawLine in text.split('\n')) {
    final line = rawLine.trim();
    if (line.isEmpty) continue;

    final exp = _expiry.firstMatch(line);
    final expiry = exp == null
        ? ''
        : '${exp.group(1)!.padLeft(2, '0')}/${_fullYear(exp.group(2)!)}';
    final rest = exp == null ? line : line.replaceFirst(exp.group(0)!, ' ');

    final prices = _price.allMatches(rest).toList();
    final unitPrice = prices.isEmpty
        ? null
        : double.tryParse(prices.first.group(0)!.replaceAll(',', '.'));
    var work = prices.isEmpty ? rest : rest.replaceFirst(prices.first.group(0)!, ' ');

    final lotMatch = _lot.firstMatch(work);
    final lot = lotMatch?.group(1)?.toUpperCase() ?? '';
    if (lotMatch != null) work = work.replaceFirst(lotMatch.group(0)!, ' ');

    // quantity: the last standalone integer (names like "IBUPROFENE 400" come first)
    final tokens = work.split(RegExp(r'\s+')).where((t) => t.isNotEmpty).toList();
    final qtyIndex = tokens.lastIndexWhere(_int.hasMatch);
    if (qtyIndex < 0) {
      unmatched.add(line);
      continue;
    }
    final qty = int.parse(tokens[qtyIndex]);
    final name = [for (var i = 0; i < tokens.length; i++) if (i != qtyIndex) tokens[i]]
        .join(' ')
        .trim();
    if (name.length < 3 || qty <= 0) {
      unmatched.add(line);
      continue;
    }
    lines.add(InvoiceLine(
      name: name,
      qty: qty,
      unitPrice: unitPrice,
      lot: lot,
      expiry: expiry,
      raw: line,
    ));
  }
  return ParseResult(lines, unmatched);
}

String _fullYear(String y) => y.length == 2 ? '20$y' : y;
