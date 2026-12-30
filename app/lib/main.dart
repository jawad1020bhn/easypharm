import 'dart:io';

import 'package:file_picker/file_picker.dart';
import 'package:flutter/material.dart';
import 'package:google_mlkit_text_recognition/google_mlkit_text_recognition.dart';
import 'package:image_picker/image_picker.dart';
import 'package:share_plus/share_plus.dart';

import 'csv_io.dart';
import 'db.dart';
import 'invoice_parser.dart';

void main() => runApp(const PharmaApp());

class PharmaApp extends StatelessWidget {
  const PharmaApp({super.key});
  @override
  Widget build(BuildContext context) => MaterialApp(
        title: 'Pharmacie',
        theme: ThemeData(colorSchemeSeed: Colors.teal, useMaterial3: true),
        home: const StockPage(),
      );
}

class StockPage extends StatefulWidget {
  const StockPage({super.key});
  @override
  State<StockPage> createState() => _StockPageState();
}

class _StockPageState extends State<StockPage> {
  StockDb? _db;
  List<Map<String, Object?>> _rows = [];

  @override
  void initState() {
    super.initState();
    StockDb.open().then((db) async {
      _db = db;
      await _reload();
    });
  }

  Future<void> _reload() async {
    final rows = await _db!.all();
    if (mounted) setState(() => _rows = rows);
  }

  void _toast(String msg) =>
      ScaffoldMessenger.of(context).showSnackBar(SnackBar(content: Text(msg)));

  Future<void> _scan() async {
    final photo = await ImagePicker().pickImage(source: ImageSource.camera);
    if (photo == null) return;
    final recognizer = TextRecognizer(script: TextRecognitionScript.latin);
    final text = await recognizer.processImage(InputImage.fromFilePath(photo.path));
    await recognizer.close();
    final parsed = parseInvoiceText(text.text);
    if (!mounted) return;
    await Navigator.push(
      context,
      MaterialPageRoute(
        builder: (_) => ReviewPage(lines: parsed.lines, unmatched: parsed.unmatched, db: _db!),
      ),
    );
    await _reload();
  }

  Future<void> _import() async {
    final picked = await FilePicker.platform
        .pickFiles(type: FileType.custom, allowedExtensions: ['csv']);
    final path = picked?.files.single.path;
    if (path == null) return;
    final result = importLinesCsv(await File(path).readAsString());
    await _db!.addLines(result.lines);
    await _reload();
    _toast('${result.lines.length} lignes importées, ${result.rejected.length} rejetées');
  }

  Future<void> _export() async {
    final path = await exportLinesCsv(_rows);
    await Share.shareXFiles([XFile(path)], subject: 'stock.csv');
  }

  @override
  Widget build(BuildContext context) {
    final today = DateTime.now();
    return Scaffold(
      appBar: AppBar(title: const Text('Stock')),
      body: _rows.isEmpty
          ? const Center(child: Text('Aucun stock. Scannez une facture ou importez un CSV.'))
          : ListView.builder(
              itemCount: _rows.length,
              itemBuilder: (_, i) {
                final r = _rows[i];
                final alert = alertFor(r, today);
                return ListTile(
                  title: Text('${r['name']}'),
                  subtitle: Text('qté ${r['qty']}  lot ${r['lot']}  exp ${r['expiry']}'),
                  trailing: alert == null
                      ? null
                      : Chip(
                          label: Text(alert),
                          backgroundColor: Colors.orange.shade100,
                        ),
                  onLongPress: () async {
                    await _db!.delete(r['id'] as int);
                    await _reload();
                  },
                );
              },
            ),
      bottomNavigationBar: Padding(
        padding: const EdgeInsets.all(8),
        child: Wrap(
          alignment: WrapAlignment.spaceEvenly,
          spacing: 8,
          children: [
            FilledButton.icon(onPressed: _scan, icon: const Icon(Icons.camera_alt), label: const Text('Scanner')),
            OutlinedButton.icon(onPressed: _import, icon: const Icon(Icons.file_open), label: const Text('Importer CSV')),
            OutlinedButton.icon(onPressed: _rows.isEmpty ? null : _export, icon: const Icon(Icons.ios_share), label: const Text('Exporter')),
          ],
        ),
      ),
    );
  }
}

class ReviewPage extends StatefulWidget {
  const ReviewPage({super.key, required this.lines, required this.unmatched, required this.db});
  final List<InvoiceLine> lines;
  final List<String> unmatched;
  final StockDb db;
  @override
  State<ReviewPage> createState() => _ReviewPageState();
}

class _ReviewPageState extends State<ReviewPage> {
  late final List<InvoiceLine> _lines = List.of(widget.lines);

  Future<void> _edit(int i) async {
    final l = _lines[i];
    final name = TextEditingController(text: l.name);
    final qty = TextEditingController(text: '${l.qty}');
    final lot = TextEditingController(text: l.lot);
    final expiry = TextEditingController(text: l.expiry);
    final ok = await showDialog<bool>(
      context: context,
      builder: (_) => AlertDialog(
        title: const Text('Modifier la ligne'),
        content: SingleChildScrollView(
          child: Column(mainAxisSize: MainAxisSize.min, children: [
            TextField(controller: name, decoration: const InputDecoration(labelText: 'Produit')),
            TextField(controller: qty, keyboardType: TextInputType.number, decoration: const InputDecoration(labelText: 'Quantité')),
            TextField(controller: lot, decoration: const InputDecoration(labelText: 'Lot')),
            TextField(controller: expiry, decoration: const InputDecoration(labelText: 'Péremption (MM/AAAA)')),
          ]),
        ),
        actions: [
          TextButton(onPressed: () => Navigator.pop(context, false), child: const Text('Annuler')),
          FilledButton(onPressed: () => Navigator.pop(context, true), child: const Text('OK')),
        ],
      ),
    );
    final newQty = int.tryParse(qty.text);
    if (ok == true && newQty != null && newQty > 0 && name.text.trim().isNotEmpty) {
      setState(() => _lines[i] = InvoiceLine(
            name: name.text.trim(),
            qty: newQty,
            unitPrice: l.unitPrice,
            lot: lot.text.trim(),
            expiry: expiry.text.trim(),
            raw: l.raw,
          ));
    }
  }

  Future<void> _save() async {
    await widget.db.addLines(_lines);
    if (mounted) Navigator.pop(context);
  }

  @override
  Widget build(BuildContext context) => Scaffold(
        appBar: AppBar(title: Text('Vérifier (${_lines.length})')),
        body: ListView(children: [
          if (widget.unmatched.isNotEmpty)
            Padding(
              padding: const EdgeInsets.all(12),
              child: Text(
                '${widget.unmatched.length} ligne(s) non reconnues, à saisir à la main :\n'
                '${widget.unmatched.join('\n')}',
              ),
            ),
          for (var i = 0; i < _lines.length; i++)
            ListTile(
              title: Text(_lines[i].name),
              subtitle: Text('qté ${_lines[i].qty}  lot ${_lines[i].lot.isEmpty ? '-' : _lines[i].lot}  exp ${_lines[i].expiry.isEmpty ? '-' : _lines[i].expiry}'),
              onTap: () => _edit(i),
              trailing: IconButton(
                icon: const Icon(Icons.delete_outline),
                onPressed: () => setState(() => _lines.removeAt(i)),
              ),
            ),
        ]),
        bottomNavigationBar: Padding(
          padding: const EdgeInsets.all(8),
          child: FilledButton(
            onPressed: _lines.isEmpty ? null : _save,
            child: const Text('Enregistrer dans le stock'),
          ),
        ),
      );
}
