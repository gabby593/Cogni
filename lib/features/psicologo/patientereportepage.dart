import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:flutter/material.dart';
import 'package:intl/intl.dart';
import 'package:pdf/pdf.dart';
import 'package:pdf/widgets.dart' as pw;
import 'package:printing/printing.dart';

class PatientReportPage extends StatefulWidget {
  final String patientId;
  final String patientName;

  const PatientReportPage({
    super.key,
    required this.patientId,
    required this.patientName,
  });

  @override
  State<PatientReportPage> createState() => _PatientReportPageState();
}

class _PatientReportPageState extends State<PatientReportPage> {
  DateTime _month = DateTime(DateTime.now().year, DateTime.now().month);
  bool _loading = true;
  String? _error;

  int totalRegistros = 0;
  double intensidadPromedio = 0;
  Map<String, int> emociones = {};
  int modulosCompletados = 0;

  DateTime get _start => DateTime(_month.year, _month.month, 1);
  DateTime get _end => DateTime(_month.year, _month.month + 1, 0, 23, 59, 59, 999);

  @override
  void initState() {
    super.initState();
    _loadData();
  }

  Future<void> _loadData() async {
    setState(() {
      _loading = true;
      _error = null;
    });

    try {
      final emaQ = await FirebaseFirestore.instance
          .collection('users')
          .doc(widget.patientId)
          .collection('ema_entries')
          .where('fecha', isGreaterThanOrEqualTo: _start)
          .where('fecha', isLessThanOrEqualTo: _end)
          .get();

      double sumaInt = 0;
      emociones = {};
      for (final doc in emaQ.docs) {
        final data = doc.data();

        // emocion
        final emo = (data['emocion'] ?? 'otro').toString();
        emociones[emo] = (emociones[emo] ?? 0) + 1;

        // intensidad (segura)
        final rawInt = data['intensidad'];
        final inten = rawInt is num ? rawInt.toDouble() : double.tryParse('$rawInt') ?? 0.0;
        sumaInt += inten;
      }

      totalRegistros = emaQ.docs.length;
      intensidadPromedio = totalRegistros == 0 ? 0 : (sumaInt / totalRegistros);

      // (Opcional) Si tienes módulos:
      // final modsQ = await FirebaseFirestore.instance
      //     .collection('users').doc(widget.patientId)
      //     .collection('module_events')
      //     .where('fecha', isGreaterThanOrEqualTo: _start)
      //     .where('fecha', isLessThanOrEqualTo: _end)
      //     .get();
      // modulosCompletados = modsQ.docs.where((d) => (d['accion'] ?? '') == 'completado').length;

    } catch (e) {
      _error = 'Error cargando datos: $e';
    } finally {
      if (mounted) setState(() => _loading = false);
    }
  }

  Future<void> _exportPdf() async {
    try {
      final pdf = pw.Document();
      final mesTxt = DateFormat('MMMM yyyy', 'es').format(_start);

      pdf.addPage(
        pw.Page(
          pageFormat: PdfPageFormat.a4,
          build: (context) => pw.Column(
            crossAxisAlignment: pw.CrossAxisAlignment.start,
            children: [
              pw.Text('Informe mensual - ${widget.patientName}',
                  style: pw.TextStyle(fontSize: 18, fontWeight: pw.FontWeight.bold)),
              pw.SizedBox(height: 4),
              pw.Text('Mes: $mesTxt'),
              pw.SizedBox(height: 12),
              pw.Table.fromTextArray(
                headers: ['Métrica', 'Valor'],
                data: [
                  ['Registros EMA', '$totalRegistros'],
                  ['Intensidad promedio', intensidadPromedio.toStringAsFixed(2)],
                  ['Módulos completados', '$modulosCompletados'],
                ],
              ),
              pw.SizedBox(height: 12),
              pw.Text('Emociones (conteo)', style: pw.TextStyle(fontWeight: pw.FontWeight.bold)),
              pw.SizedBox(height: 6),
              ...emociones.entries.map((e) => pw.Row(
                    mainAxisAlignment: pw.MainAxisAlignment.spaceBetween,
                    children: [pw.Text(e.key), pw.Text('${e.value}')],
                  )),
            ],
          ),
        ),
      );

      await Printing.layoutPdf(onLayout: (format) async => pdf.save());
    } catch (e) {
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(content: Text('No se pudo exportar el PDF: $e')),
        );
      }
    }
  }

  Future<void> _pickMonth() async {
    final picked = await showDatePicker(
      context: context,
      initialDate: _month,
      firstDate: DateTime(DateTime.now().year - 2),
      lastDate: DateTime(DateTime.now().year + 1),
      helpText: 'Elegir mes',
    );
    if (picked != null) {
      setState(() => _month = DateTime(picked.year, picked.month));
      _loadData();
    }
  }

  @override
  Widget build(BuildContext context) {
    final mesTxt = DateFormat('MMMM yyyy', 'es').format(_start);

    return Scaffold(
      appBar: AppBar(
        title: Text('Informe de ${widget.patientName}'),
        actions: [
          IconButton(onPressed: _pickMonth, icon: const Icon(Icons.calendar_month)),
        ],
      ),
      body: _loading
          ? const Center(child: CircularProgressIndicator())
          : _error != null
              ? Center(child: Text(_error!))
              : ListView(
                  padding: const EdgeInsets.all(16),
                  children: [
                    Text('Mes: $mesTxt', style: Theme.of(context).textTheme.titleMedium),
                    const SizedBox(height: 12),
                    ListTile(
                      leading: const Icon(Icons.edit_note),
                      title: const Text('Registros EMA'),
                      trailing: Text('$totalRegistros'),
                    ),
                    ListTile(
                      leading: const Icon(Icons.monitor_heart),
                      title: const Text('Intensidad promedio'),
                      trailing: Text(intensidadPromedio.toStringAsFixed(2)),
                    ),
                    ListTile(
                      leading: const Icon(Icons.check_circle),
                      title: const Text('Módulos completados'),
                      trailing: Text('$modulosCompletados'),
                    ),
                    const SizedBox(height: 10),
                    const Text('Emociones registradas:'),
                    ...emociones.entries
                        .map((e) => ListTile(title: Text(e.key), trailing: Text('${e.value}')))
                        .toList(),
                    const SizedBox(height: 20),
                    ElevatedButton.icon(
                      onPressed: _exportPdf,
                      icon: const Icon(Icons.picture_as_pdf),
                      label: const Text('Exportar PDF'),
                    ),
                  ],
                ),
    );
  }
}
