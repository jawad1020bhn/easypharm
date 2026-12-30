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

// Design tokens. One quiet seed colour, warm-neutral surfaces, generous spacing,
// hairline borders instead of shadows.
const _seed = Color(0xFF0F766E);
const _canvas = Color(0xFFF7F7F5);
const _ink = Color(0xFF111827);
const _muted = Color(0xFF6B7280);
const _hairline = Color(0xFFE7E7E3);
const _radius = BorderRadius.all(Radius.circular(16));

class PharmaApp extends StatelessWidget {
  const PharmaApp({super.key});

  @override
  Widget build(BuildContext context) => MaterialApp(
        title: 'Pharmacie',
        debugShowCheckedModeBanner: false,
        theme: ThemeData(
          useMaterial3: true,
          colorScheme: ColorScheme.fromSeed(seedColor: _seed),
          scaffoldBackgroundColor: _canvas,
          appBarTheme: const AppBarTheme(
            backgroundColor: _canvas,
            surfaceTintColor: Colors.transparent,
            scrolledUnderElevation: 0,
            elevation: 0,
            centerTitle: false,
            titleTextStyle: TextStyle(
              fontSize: 22,
              fontWeight: FontWeight.w600,
              letterSpacing: -0.4,
              color: _ink,
            ),
          ),
        ),
        home: const StockPage(),
      );
}

/// White surface with a hairline border. The only "card" in the app.
class _Surface extends StatelessWidget {
  const _Surface({required this.child, this.padding = const EdgeInsets.all(16)});
  final Widget child;
  final EdgeInsetsGeometry padding;

  @override
  Widget build(BuildContext context) => Container(
        width: double.infinity,
        padding: padding,
        decoration: BoxDecoration(
          color: Colors.white,
          borderRadius: _radius,
          border: Border.all(color: _hairline),
        ),
        child: child,
      );
}

class _AlertPill extends StatelessWidget {
  const _AlertPill(this.text, {required this.expired});
  final String text;
  final bool expired;

  @override
  Widget build(BuildContext context) {
    final fg = expired ? const Color(0xFF9F1239) : const Color(0xFF92400E);
    final bg = expired ? const Color(0xFFFFE4E6) : const Color(0xFFFEF3C7);
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 4),
      decoration: BoxDecoration(color: bg, borderRadius: BorderRadius.circular(999)),
      child: Text(
        text,
        style: TextStyle(color: fg, fontSize: 12, fontWeight: FontWeight.w600),
      ),
    );
  }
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

  void _toast(String msg) => ScaffoldMessenger.of(context)
    ..hideCurrentSnackBar()
    ..showSnackBar(SnackBar(content: Text(msg), behavior: SnackBarBehavior.floating));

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
    _toast('${result.lines.length} importé(s) · ${result.rejected.length} rejeté(s)');
  }

  Future<void> _export() async {
    final path = await exportLinesCsv(_rows);
    await Share.shareXFiles([XFile(path)], subject: 'stock.csv');
  }

  Future<void> _delete(Map<String, Object?> row) async {
    final id = row['id'] as int;
    setState(() => _rows.removeWhere((r) => r['id'] == id));
    await _db!.delete(id);
    _toast('Produit supprimé');
  }

  @override
  Widget build(BuildContext context) {
    final today = DateTime.now();
    final alerts = _rows.where((r) => alertFor(r, today) != null).length;
    return Scaffold(
      appBar: AppBar(
        title: const Text('Stock'),
        actions: [
          IconButton(
            tooltip: 'Importer CSV',
            onPressed: _import,
            icon: const Icon(Icons.file_upload_outlined),
          ),
          IconButton(
            tooltip: 'Exporter',
            onPressed: _rows.isEmpty ? null : _export,
            icon: const Icon(Icons.ios_share_outlined),
          ),
          const SizedBox(width: 4),
        ],
      ),
      body: _rows.isEmpty
          ? const _EmptyState()
          : ListView(
              padding: const EdgeInsets.fromLTRB(20, 8, 20, 120),
              children: [
                Padding(
                  padding: const EdgeInsets.only(bottom: 24),
                  child: Row(children: [
                    _Stat(value: '${_rows.length}', label: 'produits'),
                    const SizedBox(width: 32),
                    _Stat(value: '$alerts', label: 'alertes', highlight: alerts > 0),
                  ]),
                ),
                for (final r in _rows)
                  Padding(
                    padding: const EdgeInsets.only(bottom: 10),
                    child: Dismissible(
                      key: ValueKey(r['id']),
                      direction: DismissDirection.endToStart,
                      onDismissed: (_) => _delete(r),
                      background: Container(
                        alignment: Alignment.centerRight,
                        padding: const EdgeInsets.only(right: 24),
                        decoration: const BoxDecoration(
                          color: Color(0xFFFFE4E6),
                          borderRadius: _radius,
                        ),
                        child: const Icon(Icons.delete_outline, color: Color(0xFF9F1239)),
                      ),
                      child: _StockTile(row: r, today: today),
                    ),
                  ),
              ],
            ),
      floatingActionButton: FloatingActionButton.extended(
        onPressed: _scan,
        elevation: 0,
        highlightElevation: 0,
        backgroundColor: _ink,
        foregroundColor: Colors.white,
        icon: const Icon(Icons.document_scanner_outlined),
        label: const Text('Scanner une facture', style: TextStyle(fontWeight: FontWeight.w600)),
      ),
      floatingActionButtonLocation: FloatingActionButtonLocation.centerFloat,
    );
  }
}

class _Stat extends StatelessWidget {
  const _Stat({required this.value, required this.label, this.highlight = false});
  final String value;
  final String label;
  final bool highlight;

  @override
  Widget build(BuildContext context) => Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            value,
            style: TextStyle(
              fontSize: 28,
              fontWeight: FontWeight.w600,
              letterSpacing: -0.5,
              color: highlight ? const Color(0xFFB45309) : _ink,
            ),
          ),
          Text(label, style: const TextStyle(fontSize: 13, color: _muted)),
        ],
      );
}

class _StockTile extends StatelessWidget {
  const _StockTile({required this.row, required this.today});
  final Map<String, Object?> row;
  final DateTime today;

  @override
  Widget build(BuildContext context) {
    final alert = alertFor(row, today);
    final lot = '${row['lot']}';
    final expiry = '${row['expiry']}';
    return _Surface(
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.center,
        children: [
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  '${row['name']}',
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                  style: const TextStyle(fontSize: 16, fontWeight: FontWeight.w600, color: _ink),
                ),
                const SizedBox(height: 4),
                Text(
                  'Lot ${lot.isEmpty ? '—' : lot}  ·  Péremption ${expiry.isEmpty ? '—' : expiry}',
                  style: const TextStyle(fontSize: 13, color: _muted),
                ),
                if (alert != null) ...[
                  const SizedBox(height: 10),
                  _AlertPill(alert, expired: alert == 'périmé'),
                ],
              ],
            ),
          ),
          const SizedBox(width: 12),
          Column(
            children: [
              Text(
                '${row['qty']}',
                style: const TextStyle(fontSize: 22, fontWeight: FontWeight.w600, color: _ink),
              ),
              const Text('unités', style: TextStyle(fontSize: 11, color: _muted)),
            ],
          ),
        ],
      ),
    );
  }
}

class _EmptyState extends StatelessWidget {
  const _EmptyState();

  @override
  Widget build(BuildContext context) => Center(
        child: Padding(
          padding: const EdgeInsets.symmetric(horizontal: 40),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: const [
              Icon(Icons.inventory_2_outlined, size: 48, color: _muted),
              SizedBox(height: 16),
              Text(
                'Aucun produit',
                style: TextStyle(fontSize: 17, fontWeight: FontWeight.w600, color: _ink),
              ),
              SizedBox(height: 6),
              Text(
                'Scannez une facture ou importez un fichier CSV pour commencer.',
                textAlign: TextAlign.center,
                style: TextStyle(fontSize: 14, height: 1.4, color: _muted),
              ),
            ],
          ),
        ),
      );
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
    final updated = await showModalBottomSheet<InvoiceLine>(
      context: context,
      isScrollControlled: true,
      showDragHandle: true,
      backgroundColor: Colors.white,
      shape: const RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(top: Radius.circular(24)),
      ),
      builder: (_) => _EditSheet(line: _lines[i]),
    );
    if (updated != null) setState(() => _lines[i] = updated);
  }

  Future<void> _save() async {
    await widget.db.addLines(_lines);
    if (mounted) Navigator.pop(context);
  }

  @override
  Widget build(BuildContext context) {
    final count = _lines.length;
    return Scaffold(
      appBar: AppBar(
        title: const Text('Vérifier'),
        actions: [
          Center(
            child: Padding(
              padding: const EdgeInsets.only(right: 16),
              child: Text('$count ligne${count > 1 ? 's' : ''}',
                  style: const TextStyle(color: _muted, fontSize: 13)),
            ),
          ),
        ],
      ),
      body: ListView(
        padding: const EdgeInsets.fromLTRB(20, 8, 20, 120),
        children: [
          if (widget.unmatched.isNotEmpty) ...[
            _Surface(
              padding: const EdgeInsets.all(16),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    '${widget.unmatched.length} ligne(s) non reconnues',
                    style: const TextStyle(fontWeight: FontWeight.w600, color: _ink),
                  ),
                  const SizedBox(height: 4),
                  const Text(
                    'Non ajoutées au stock. Vérifiez la facture.',
                    style: TextStyle(fontSize: 13, color: _muted),
                  ),
                  const SizedBox(height: 10),
                  for (final u in widget.unmatched)
                    Padding(
                      padding: const EdgeInsets.only(bottom: 4),
                      child: Text(u, style: const TextStyle(fontSize: 12, color: _muted)),
                    ),
                ],
              ),
            ),
            const SizedBox(height: 20),
          ],
          for (var i = 0; i < _lines.length; i++)
            Padding(
              padding: const EdgeInsets.only(bottom: 10),
              child: InkWell(
                borderRadius: _radius,
                onTap: () => _edit(i),
                child: _Surface(
                  child: Row(
                    children: [
                      Expanded(
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Text(
                              _lines[i].name,
                              maxLines: 1,
                              overflow: TextOverflow.ellipsis,
                              style: const TextStyle(fontSize: 16, fontWeight: FontWeight.w600, color: _ink),
                            ),
                            const SizedBox(height: 4),
                            Text(
                              'Lot ${_lines[i].lot.isEmpty ? '—' : _lines[i].lot}  ·  '
                              'Péremption ${_lines[i].expiry.isEmpty ? '—' : _lines[i].expiry}',
                              style: const TextStyle(fontSize: 13, color: _muted),
                            ),
                          ],
                        ),
                      ),
                      Text('${_lines[i].qty}',
                          style: const TextStyle(fontSize: 22, fontWeight: FontWeight.w600, color: _ink)),
                      IconButton(
                        tooltip: 'Retirer',
                        visualDensity: VisualDensity.compact,
                        onPressed: () => setState(() => _lines.removeAt(i)),
                        icon: const Icon(Icons.close, size: 20, color: _muted),
                      ),
                    ],
                  ),
                ),
              ),
            ),
        ],
      ),
      bottomNavigationBar: SafeArea(
        child: Padding(
          padding: const EdgeInsets.fromLTRB(20, 8, 20, 16),
          child: FilledButton(
            onPressed: _lines.isEmpty ? null : _save,
            style: FilledButton.styleFrom(
              backgroundColor: _ink,
              minimumSize: const Size.fromHeight(54),
              shape: const RoundedRectangleBorder(borderRadius: _radius),
            ),
            child: Text(
              'Enregistrer $count ligne${count > 1 ? 's' : ''} dans le stock',
              style: const TextStyle(fontWeight: FontWeight.w600),
            ),
          ),
        ),
      ),
    );
  }
}

/// Edit one line. Returns the new line, or null when dismissed.
class _EditSheet extends StatefulWidget {
  const _EditSheet({required this.line});
  final InvoiceLine line;
  @override
  State<_EditSheet> createState() => _EditSheetState();
}

class _EditSheetState extends State<_EditSheet> {
  late final _name = TextEditingController(text: widget.line.name);
  late final _qty = TextEditingController(text: '${widget.line.qty}');
  late final _lot = TextEditingController(text: widget.line.lot);
  late final _expiry = TextEditingController(text: widget.line.expiry);
  String? _error;

  @override
  void dispose() {
    _name.dispose();
    _qty.dispose();
    _lot.dispose();
    _expiry.dispose();
    super.dispose();
  }

  void _submit() {
    final qty = int.tryParse(_qty.text.trim());
    if (_name.text.trim().isEmpty) {
      setState(() => _error = 'Le nom du produit est requis.');
      return;
    }
    if (qty == null || qty <= 0) {
      setState(() => _error = 'La quantité doit être un nombre positif.');
      return;
    }
    Navigator.pop(
      context,
      InvoiceLine(
        name: _name.text.trim(),
        qty: qty,
        unitPrice: widget.line.unitPrice,
        lot: _lot.text.trim(),
        expiry: _expiry.text.trim(),
        raw: widget.line.raw,
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final bottom = MediaQuery.viewInsetsOf(context).bottom;
    InputDecoration deco(String label) => InputDecoration(
          labelText: label,
          border: OutlineInputBorder(
            borderRadius: BorderRadius.circular(12),
            borderSide: const BorderSide(color: _hairline),
          ),
        );
    return Padding(
      padding: EdgeInsets.fromLTRB(24, 0, 24, 24 + bottom),
      child: Column(
        mainAxisSize: MainAxisSize.min,
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          const Text('Modifier la ligne',
              style: TextStyle(fontSize: 18, fontWeight: FontWeight.w600, color: _ink)),
          const SizedBox(height: 20),
          TextField(controller: _name, decoration: deco('Produit')),
          const SizedBox(height: 12),
          Row(children: [
            Expanded(
              child: TextField(
                controller: _qty,
                keyboardType: TextInputType.number,
                decoration: deco('Quantité'),
              ),
            ),
            const SizedBox(width: 12),
            Expanded(child: TextField(controller: _lot, decoration: deco('Lot'))),
          ]),
          const SizedBox(height: 12),
          TextField(controller: _expiry, decoration: deco('Péremption (MM/AAAA)')),
          if (_error != null) ...[
            const SizedBox(height: 12),
            Text(_error!, style: const TextStyle(color: Color(0xFF9F1239), fontSize: 13)),
          ],
          const SizedBox(height: 20),
          FilledButton(
            onPressed: _submit,
            style: FilledButton.styleFrom(
              backgroundColor: _ink,
              minimumSize: const Size.fromHeight(52),
              shape: const RoundedRectangleBorder(borderRadius: _radius),
            ),
            child: const Text('Enregistrer', style: TextStyle(fontWeight: FontWeight.w600)),
          ),
        ],
      ),
    );
  }
}
