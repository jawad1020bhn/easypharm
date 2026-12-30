import 'package:flutter_test/flutter_test.dart';
import 'package:pharma/invoice_parser.dart';

void main() {
  test('parses a full line: name, qty, price, lot, expiry', () {
    final r = parseInvoiceText('DOLIPRANE 500MG  20  125,50  LOT AB12CD  03/2027');
    expect(r.lines.length, 1);
    final l = r.lines.single;
    expect(l.name, 'DOLIPRANE 500MG');
    expect(l.qty, 20);
    expect(l.unitPrice, 125.5);
    expect(l.lot, 'AB12CD');
    expect(l.name.contains('500MG'), isTrue);
    expect(l.expiry, '03/2027');
  });

  test('two-digit expiry year becomes 20YY', () {
    final r = parseInvoiceText('AMOXIL 1G 10 300.00 LOT: 9X1 11-28');
    expect(r.lines.single.expiry, '11/2028');
  });

  test('line without a quantity goes to unmatched, not guessed', () {
    final r = parseInvoiceText('TOTAL GENERAL 4500,00');
    expect(r.lines, isEmpty);
    expect(r.unmatched, ['TOTAL GENERAL 4500,00']);
  });

  test('a standalone strength token is never taken as a lot', () {
    final r = parseInvoiceText('PARACETAMOL 1000MG 8 45,00');
    expect(r.lines.single.lot, '');
    expect(r.lines.single.name, 'PARACETAMOL 1000MG');
  });

  test('empty lines are ignored', () {
    final r = parseInvoiceText('\n  \nIBUPROFENE 400 5 80,00');
    expect(r.lines.length, 1);
    expect(r.lines.single.qty, 5);
    expect(r.lines.single.name, 'IBUPROFENE 400');
    expect(r.unmatched, isEmpty);
  });
}
