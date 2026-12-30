import 'dart:io';

import 'package:file_picker/file_picker.dart';
import 'package:flutter/material.dart';
import 'package:google_mlkit_text_recognition/google_mlkit_text_recognition.dart';
import 'package:image_picker/image_picker.dart';
import 'package:share_plus/share_plus.dart';

import 'csv_io.dart';
import 'db.dart';
import 'invoice_parser.dart';
import 'theme.dart';

void main() => runApp(const PharmaApp());

class PharmaApp extends StatelessWidget {
  const PharmaApp({super.key});

  @override
  Widget build(BuildContext context) => MaterialApp(
        title: 'Pharmacie',
        debugShowCheckedModeBanner: false,
        theme: buildTheme(Brightness.light),
        darkTheme: buildTheme(Brightness.dark),
        themeMode: ThemeMode.system,
        home: const StockPage(),
      );
}

/// Tonal surface. Depth comes from the container ramp, not from outlines.
class _Surface extends StatelessWidget {
  const _Surface({
    required this.child,
    this.padding = const EdgeInsets.all(16),
    this.color,
    this.radius = AppRadius.card,
  });
  final Widget child;
  final EdgeInsetsGeometry padding;
  final Color? color;
  final BorderRadius radius;

  @override
  Widget build(BuildContext context) => Container(
        width: double.infinity,
        padding: padding,
        decoration: BoxDecoration(
          color: color ?? context.colors.surfaceContainer,
          borderRadius: radius,
        ),
        child: child,
      );
}

/// Small uppercase label that names a section.
class _Eyebrow extends StatelessWidget {
  const _Eyebrow(this.text);
  final String text;

  @override
  Widget build(BuildContext context) => Text(
        text.toUpperCase(),
        style: context.type.labelSmall?.copyWith(
          letterSpacing: 0.8,
          fontWeight: FontWeight.w600,
          color: context.colors.onSurfaceVariant,
        ),
      );
}

/// Status pill. Carries an icon as well as colour, so state is not colour-only.
class _AlertPill extends StatelessWidget {
  const _AlertPill(this.text, {required this.expired});
  final String text;
  final bool expired;

  @override
  Widget build(BuildContext context) {
    final a = context.alerts;
    final fg = expired ? a.dangerFg : a.warningFg;
    return DecoratedBox(
      decoration: BoxDecoration(
        color: expired ? a.dangerBg : a.warningBg,
        borderRadius: AppRadius.pill,
      ),
      child: Padding(
        padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 4),
        child: Row(
          mainAxisSize: MainAxisSize.min,
          children: [
            Icon(expired ? Icons.error_outline : Icons.schedule, size: 14, color: fg),
            const SizedBox(width: 4),
            Text(
              text,
              style: context.type.labelMedium?.copyWith(color: fg, fontWeight: FontWeight.w600),
            ),
          ],
        ),
      ),
    );
  }
}

/// Entrance for list items. Items settle in with a short cascade. Skipped when
/// the user has turned off animations.
class _Reveal extends StatelessWidget {
  const _Reveal({required this.index, required this.child});
  final int index;
  final Widget child;

  @override
  Widget build(BuildContext context) {
    if (context.motionOff) return child;
    final delay = AppMotion.staggerStep * index.clamp(0, 8);
    return TweenAnimationBuilder<double>(
      tween: Tween(begin: 0, end: 1),
      duration: AppMotion.reveal + delay,
      curve: AppMotion.curve,
      builder: (context, t, child) => Opacity(
        opacity: t,
        child: Transform.translate(offset: Offset(0, (1 - t) * 12), child: child),
      ),
      child: child,
    );
  }
}

/// Integer that counts up to its value. Shows the final value at once when
/// animations are off.
class _Counter extends StatelessWidget {
  const _Counter({required this.value, this.style});
  final int value;
  final TextStyle? style;

  @override
  Widget build(BuildContext context) => TweenAnimationBuilder<int>(
        tween: IntTween(begin: 0, end: value),
        duration: context.motionOff ? Duration.zero : AppMotion.count,
        curve: AppMotion.curve,
        builder: (context, v, _) => Text('$v', style: style),
      );
}

/// Hero block: the one expressive moment on the stock screen.
class _Hero extends StatelessWidget {
  const _Hero({required this.total, required this.alerts, required this.expired});
  final int total;
  final int alerts;
  final int expired;

  @override
  Widget build(BuildContext context) {
    final cs = context.colors;
    return _Surface(
      color: cs.surfaceContainerHigh,
      radius: AppRadius.hero,
      padding: const EdgeInsets.all(24),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          const _Eyebrow('Stock'),
          const SizedBox(height: 16),
          Row(
            crossAxisAlignment: CrossAxisAlignment.end,
            children: [
              Expanded(
                child: _Counter(
                  value: total,
                  style: context.type.displaySmall
                      ?.copyWith(fontWeight: FontWeight.w600, letterSpacing: -1)
                      .tabular,
                ),
              ),
              if (alerts > 0)
                _AlertPill('$alerts à traiter', expired: expired > 0)
              else
                Text(
                  'Aucune alerte',
                  style: context.type.labelLarge?.copyWith(color: cs.onSurfaceVariant),
                ),
            ],
          ),
          const SizedBox(height: 4),
          Text(
            'produits référencés',
            style: context.type.bodyMedium?.copyWith(color: cs.onSurfaceVariant),
          ),
        ],
      ),
    );
  }
}

String _dash(String v) => v.isEmpty ? '—' : v;

/// 2 = expired, 1 = needs attention, 0 = fine. Drives the sort order.
int _urgency(Map<String, Object?> row, DateTime today) {
  final a = alertFor(row, today);
  if (a == null) return 0;
  return a == 'périmé' ? 2 : 1;
}

class StockPage extends StatefulWidget {
  const StockPage({super.key});
  @override
  State<StockPage> createState() => _StockPageState();
}

class _StockPageState extends State<StockPage> {
  StockDb? _db;
  List<Map<String, Object?>> _rows = [];
  bool _busy = false; // loading state: OCR or import in progress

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
    if (photo == null || !mounted) return;
    setState(() => _busy = true);
    try {
      final recognizer = TextRecognizer(script: TextRecognitionScript.latin);
      final text = await recognizer.processImage(InputImage.fromFilePath(photo.path));
      await recognizer.close();
      final parsed = parseInvoiceText(text.text);
      if (!mounted) return;
      if (parsed.lines.isEmpty && parsed.unmatched.isEmpty) {
        _toast('Aucun texte détecté. Reprenez la photo, bien éclairée et droite.');
        return;
      }
      await Navigator.push(
        context,
        MaterialPageRoute(
          builder: (_) => ReviewPage(lines: parsed.lines, unmatched: parsed.unmatched, db: _db!),
        ),
      );
      await _reload();
    } catch (_) {
      _toast('Lecture impossible. Réessayez.');
    } finally {
      if (mounted) setState(() => _busy = false);
    }
  }

  Future<void> _import() async {
    final picked = await FilePicker.platform
        .pickFiles(type: FileType.custom, allowedExtensions: ['csv']);
    final path = picked?.files.single.path;
    if (path == null) return;
    setState(() => _busy = true);
    try {
      final result = importLinesCsv(await File(path).readAsString());
      await _db!.addLines(result.lines);
      await _reload();
      _toast('${result.lines.length} importé(s) · ${result.rejected.length} rejeté(s)');
    } catch (_) {
      _toast('Fichier CSV illisible.');
    } finally {
      if (mounted) setState(() => _busy = false);
    }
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
    // Most urgent first, so the screen answers "what needs me now" before anything else.
    final sorted = [..._rows]..sort((a, b) {
        final d = _urgency(b, today) - _urgency(a, today);
        return d != 0 ? d : '${a['name']}'.compareTo('${b['name']}');
      });
    final alerts = sorted.where((r) => _urgency(r, today) > 0).length;
    final expired = sorted.where((r) => _urgency(r, today) == 2).length;
    final cs = context.colors;

    return Scaffold(
      appBar: AppBar(
        title: const Text('Stock'),
        bottom: _busy
            ? const PreferredSize(
                preferredSize: Size.fromHeight(2),
                child: LinearProgressIndicator(minHeight: 2),
              )
            : null,
        actions: [
          IconButton(
            tooltip: 'Importer CSV',
            onPressed: _busy ? null : _import,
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
                _Reveal(
                  index: 0,
                  child: Padding(
                    padding: const EdgeInsets.only(bottom: 24),
                    child: _Hero(total: _rows.length, alerts: alerts, expired: expired),
                  ),
                ),
                const Padding(
                  padding: EdgeInsets.only(left: 4, bottom: 12),
                  child: _Eyebrow('Par urgence'),
                ),
                for (var i = 0; i < sorted.length; i++)
                  _Reveal(
                    index: i + 1,
                    child: Padding(
                      padding: const EdgeInsets.only(bottom: 10),
                      child: Dismissible(
                        key: ValueKey(sorted[i]['id']),
                        direction: DismissDirection.endToStart,
                        onDismissed: (_) => _delete(sorted[i]),
                        background: DecoratedBox(
                          decoration: BoxDecoration(
                            color: context.alerts.dangerBg,
                            borderRadius: AppRadius.card,
                          ),
                          child: Align(
                            alignment: Alignment.centerRight,
                            child: Padding(
                              padding: const EdgeInsets.only(right: 24),
                              child: Icon(Icons.delete_outline, color: context.alerts.dangerFg),
                            ),
                          ),
                        ),
                        child: _StockTile(
                          row: sorted[i],
                          today: today,
                          onDelete: () => _delete(sorted[i]),
                        ),
                      ),
                    ),
                  ),
              ],
            ),
      floatingActionButton: FloatingActionButton.extended(
        onPressed: _busy ? null : _scan,
        elevation: 0,
        highlightElevation: 0,
        icon: const Icon(Icons.document_scanner_outlined),
        label: Text(
          _busy ? 'Lecture…' : 'Scanner une facture',
          style: const TextStyle(fontWeight: FontWeight.w600),
        ),
        backgroundColor: cs.primary,
        foregroundColor: cs.onPrimary,
      ),
      floatingActionButtonLocation: FloatingActionButtonLocation.centerFloat,
    );
  }
}

class _StockTile extends StatelessWidget {
  const _StockTile({required this.row, required this.today, required this.onDelete});
  final Map<String, Object?> row;
  final DateTime today;
  final VoidCallback onDelete;

  @override
  Widget build(BuildContext context) {
    final alert = alertFor(row, today);
    final muted = context.type.bodySmall?.copyWith(color: context.colors.onSurfaceVariant);
    return _Surface(
      padding: const EdgeInsets.only(left: 16, right: 4, top: 12, bottom: 12),
      child: Row(
        children: [
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  '${row['name']}',
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                  style: context.type.titleMedium?.copyWith(fontWeight: FontWeight.w600),
                ),
                const SizedBox(height: 2),
                Text(
                  'Lot ${_dash('${row['lot']}')}  ·  Péremption ${_dash('${row['expiry']}')}',
                  style: muted,
                ),
                if (alert != null) ...[
                  const SizedBox(height: 8),
                  _AlertPill(alert, expired: alert == 'périmé'),
                ],
              ],
            ),
          ),
          const SizedBox(width: 8),
          Text(
            '${row['qty']}',
            style: context.type.titleLarge?.copyWith(fontWeight: FontWeight.w600).tabular,
          ),
          const SizedBox(width: 4),
          IconButton(
            tooltip: 'Supprimer',
            onPressed: onDelete,
            icon: Icon(Icons.delete_outline, color: context.colors.onSurfaceVariant),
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
            children: [
              Icon(Icons.inventory_2_outlined, size: 48, color: context.colors.onSurfaceVariant),
              const SizedBox(height: 16),
              Text('Aucun produit',
                  style: context.type.titleMedium?.copyWith(fontWeight: FontWeight.w600)),
              const SizedBox(height: 6),
              Text(
                'Scannez une facture ou importez un fichier CSV pour commencer.',
                textAlign: TextAlign.center,
                style: context.type.bodyMedium?.copyWith(color: context.colors.onSurfaceVariant),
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
      backgroundColor: context.colors.surfaceContainerLow,
      shape: const RoundedRectangleBorder(borderRadius: AppRadius.sheet),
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
    final muted = context.type.bodySmall?.copyWith(color: context.colors.onSurfaceVariant);
    return Scaffold(
      appBar: AppBar(
        title: const Text('Vérifier'),
        actions: [
          Center(
            child: Padding(
              padding: const EdgeInsets.only(right: 16),
              child: Text('$count ligne${count > 1 ? 's' : ''}', style: muted),
            ),
          ),
        ],
      ),
      body: ListView(
        padding: const EdgeInsets.fromLTRB(20, 8, 20, 120),
        children: [
          if (widget.unmatched.isNotEmpty) ...[
            _Surface(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    '${widget.unmatched.length} ligne(s) non reconnues',
                    style: context.type.titleSmall?.copyWith(fontWeight: FontWeight.w600),
                  ),
                  const SizedBox(height: 4),
                  Text('Non ajoutées au stock. Vérifiez la facture.', style: muted),
                  const SizedBox(height: 10),
                  for (final u in widget.unmatched)
                    Padding(
                      padding: const EdgeInsets.only(bottom: 4),
                      child: Text(u, style: muted),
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
                borderRadius: AppRadius.card,
                onTap: () => _edit(i),
                child: _Surface(
                  padding: const EdgeInsets.only(left: 16, right: 4, top: 12, bottom: 12),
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
                              style: context.type.titleMedium?.copyWith(fontWeight: FontWeight.w600),
                            ),
                            const SizedBox(height: 2),
                            Text(
                              'Lot ${_dash(_lines[i].lot)}  ·  Péremption ${_dash(_lines[i].expiry)}',
                              style: muted,
                            ),
                          ],
                        ),
                      ),
                      Text('${_lines[i].qty}',
                          style: context.type.titleLarge
                              ?.copyWith(fontWeight: FontWeight.w600)
                              .tabular),
                      IconButton(
                        tooltip: 'Retirer',
                        onPressed: () => setState(() => _lines.removeAt(i)),
                        icon: Icon(Icons.close, color: context.colors.onSurfaceVariant),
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
              minimumSize: const Size.fromHeight(54),
              shape: const RoundedRectangleBorder(borderRadius: AppRadius.card),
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
            borderRadius: AppRadius.field,
            borderSide: BorderSide(color: context.colors.outlineVariant),
          ),
        );
    return Padding(
      padding: EdgeInsets.fromLTRB(24, 0, 24, 24 + bottom),
      child: Column(
        mainAxisSize: MainAxisSize.min,
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Text('Modifier la ligne',
              style: context.type.titleLarge?.copyWith(fontWeight: FontWeight.w600)),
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
            Text(_error!, style: context.type.bodyMedium?.copyWith(color: context.colors.error)),
          ],
          const SizedBox(height: 20),
          FilledButton(
            onPressed: _submit,
            style: FilledButton.styleFrom(
              minimumSize: const Size.fromHeight(52),
              shape: const RoundedRectangleBorder(borderRadius: AppRadius.card),
            ),
            child: const Text('Enregistrer', style: TextStyle(fontWeight: FontWeight.w600)),
          ),
        ],
      ),
    );
  }
}
