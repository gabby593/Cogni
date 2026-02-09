// lib/features/psicologo/reports_export_page.dart
import 'dart:typed_data';
import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:flutter/material.dart';
import 'package:intl/intl.dart';
import 'package:pdf/pdf.dart';
import 'package:pdf/widgets.dart' as pw;
import 'package:printing/printing.dart';

/// ------------------------ Helpers de Extracción (Igual que en Dashboard) ------------------------
String _read(Map<String, dynamic> data, List<String> keys, {String fallback = '—'}) {
  final answers = data['answers'];
  if (answers is! Map) return fallback;
  for (final k in keys) {
    if (answers[k] != null && answers[k].toString().trim().isNotEmpty) {
      return answers[k].toString().trim();
    }
  }
  return fallback;
}

String getSituation(Map<String, dynamic> d) => _read(d, ['situacion', 'situation']);
String getEmotion(Map<String, dynamic> d) => _read(d, ['emocion', 'emotion']);
String getThought(Map<String, dynamic> d) => _read(d, ['pensamiento', 'thought']);
String getBehavior(Map<String, dynamic> d) => _read(d, ['conducta', 'behavior']);
String getAltThought(Map<String, dynamic> d) => _read(d, ['pensamiento_alternativo', 'alt_thought']);

// Módulo 3
String getThoughtToWork(Map<String, dynamic> d) => _read(d, ['pensamiento_trabajar', 'thought_work']);
String getEvidenceFor(Map<String, dynamic> d) => _read(d, ['pruebas_favor', 'evidence_for']);
String getEvidenceAgainst(Map<String, dynamic> d) => _read(d, ['pruebas_contra', 'evidence_against']);
String getFriendAdvice(Map<String, dynamic> d) => _read(d, ['amigo', 'friend_advice']);

// Módulo 4
String getAction(Map<String, dynamic> d) => _read(d, ['accion', 'action_plan']);
String getObstacle(Map<String, dynamic> d) => _read(d, ['obstaculo', 'obstacle']);
String getOvercome(Map<String, dynamic> d) => _read(d, ['superar', 'overcome']);

// Módulo 5
String getReflection(Map<String, dynamic> d) => _read(d, ['reflexion', 'reflection']);

// Módulo 6
String getUsefulThought(Map<String, dynamic> d) => _read(d, ['pensamiento_util', 'useful_thought']);
String getHelpfulAction(Map<String, dynamic> d) => _read(d, ['accion_ayuda', 'helpful_action']);
String getFavPhrase(Map<String, dynamic> d) => _read(d, ['frase_favorita', 'fav_phrase']);

int? getIntensity(Map<String, dynamic> d) {
  final v = d['intensity'] ?? (d['answers'] is Map ? (d['answers'] as Map)['intensidad'] : null);
  if (v is num) return v.round();
  return int.tryParse(v?.toString() ?? '');
}

/// ------------------------ Picker de pacientes ------------------------
class _PatientPicker extends StatelessWidget {
  final String psicUid;
  final String? selectedUid;
  final ValueChanged<String?> onChanged;

  const _PatientPicker({
    required this.psicUid,
    required this.selectedUid,
    required this.onChanged,
  });

  @override
  Widget build(BuildContext context) {
    final q = FirebaseFirestore.instance
        .collection('users')
        .where('role', isEqualTo: 'patient')
        .where('createdBy', isEqualTo: psicUid)
        .orderBy('name');

    return StreamBuilder<QuerySnapshot<Map<String, dynamic>>>(
      stream: q.snapshots(),
      builder: (context, snap) {
        if (snap.hasError) return Padding(padding: const EdgeInsets.all(16), child: Text('Error: ${snap.error}'));
        if (!snap.hasData) return const Padding(padding: EdgeInsets.all(16), child: LinearProgressIndicator());

        final docs = snap.data!.docs;
        if (docs.isEmpty) return const Padding(padding: EdgeInsets.all(16), child: Text('No hay pacientes.'));

        return Padding(
          padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 8),
          child: DropdownButtonFormField<String>(
            isExpanded: true,
            decoration: const InputDecoration(
              labelText: 'Paciente',
              prefixIcon: Icon(Icons.person),
              border: OutlineInputBorder(),
            ),
            items: docs.map((d) => DropdownMenuItem(
                  value: d.id,
                  child: Text((d.data()['name'] ?? '—') as String, overflow: TextOverflow.ellipsis),
                )).toList(),
            value: selectedUid,
            onChanged: onChanged,
          ),
        );
      },
    );
  }
}

/// ------------------------ Pantalla Exportar PDF ------------------------
class PsychReportsExportPage extends StatefulWidget {
  const PsychReportsExportPage({super.key});

  @override
  State<PsychReportsExportPage> createState() => _PsychReportsExportPageState();
}

class _PsychReportsExportPageState extends State<PsychReportsExportPage> {
  String? _patientUid;
  String? _patientName;
  DateTimeRange? _range;

  String get _psicUid => FirebaseAuth.instance.currentUser!.uid;

  Future<void> _showNiceDialog({
    required String title,
    required String message,
    IconData icon = Icons.info_outline,
    Color? iconColor,
  }) {
    final c = iconColor ?? Theme.of(context).colorScheme.primary;
    return showDialog<void>(
      context: context,
      builder: (_) => AlertDialog(
        title: Row(children: [Icon(icon, color: c), const SizedBox(width: 8), Expanded(child: Text(title))]),
        content: Text(message),
        actions: [TextButton(onPressed: () => Navigator.of(context).maybePop(), child: const Text('Entendido'))],
      ),
    );
  }

  Future<void> _pickRange() async {
    final now = DateTime.now();
    final r = await showDateRangePicker(
      context: context,
      firstDate: DateTime(now.year - 1),
      lastDate: DateTime(now.year + 1),
      initialDateRange: _range ?? DateTimeRange(start: now.subtract(const Duration(days: 30)), end: now),
    );
    if (r != null) setState(() => _range = r);
  }

  // --------------------------------------------------------------------------
  //  Lógica de Construcción del PDF
  // --------------------------------------------------------------------------
  
  Future<Uint8List> _buildPdfBytes() async {
    if (_patientUid == null) throw 'Selecciona un paciente.';

    // 1. Organizar datos por módulo en un Mapa
    final Map<int, List<Map<String, dynamic>>> dataByModule = {
      1: [], 2: [], 3: [], 4: [], 5: [], 6: []
    };
    
    // KPI Globales
    int totalRuns = 0;
    final Map<String, int> emoCount = {};

    for (int m = 1; m <= 6; m++) {
      var q = FirebaseFirestore.instance
          .collection('users')
          .doc(_patientUid)
          .collection('runs')
          .where('moduleId', isEqualTo: m);

      if (_range != null) {
        q = q
            .where('createdAt', isGreaterThanOrEqualTo: Timestamp.fromDate(_range!.start))
            .where('createdAt', isLessThanOrEqualTo: Timestamp.fromDate(
                DateTime(_range!.end.year, _range!.end.month, _range!.end.day, 23, 59, 59)));
      }

      final qs = await q.orderBy('createdAt', descending: false).get(); // Orden cronológico para reporte
      
      for (final doc in qs.docs) {
        final data = doc.data();
        dataByModule[m]!.add(data);
        
        // Acumular para KPIs globales
        final e = getEmotion(data).toLowerCase();
        if (e != '—') emoCount[e] = (emoCount[e] ?? 0) + 1;
        totalRuns++;
      }
    }

    // 2. Preparar PDF
    final doc = pw.Document();
    final now = DateTime.now();
    final dateFmt = DateFormat('dd/MM/yyyy');
    final timeFmt = DateFormat('HH:mm');
    
    // Estilos PDF
    final titleStyle = pw.TextStyle(fontSize: 14, fontWeight: pw.FontWeight.bold, color: PdfColors.blue800);
    final headerStyle = pw.TextStyle(fontSize: 10, fontWeight: pw.FontWeight.bold, color: PdfColors.white);
    const cellStyle = pw.TextStyle(fontSize: 9);

    // Helper para formatear fecha de un doc
    String fmtDt(dynamic ts) {
      if (ts is Timestamp) return '${dateFmt.format(ts.toDate())}\n${timeFmt.format(ts.toDate())}';
      return '-';
    }

    // Construcción de páginas
    doc.addPage(
      pw.MultiPage(
        pageFormat: PdfPageFormat.a4,
        margin: const pw.EdgeInsets.all(32),
        build: (ctx) {
          return [
            // --- HEADER ---
            pw.Header(
              level: 0,
              child: pw.Row(
                mainAxisAlignment: pw.MainAxisAlignment.spaceBetween,
                children: [
                  pw.Column(crossAxisAlignment: pw.CrossAxisAlignment.start, children: [
                    pw.Text('Informe Clínico TCC', style: pw.TextStyle(fontSize: 22, fontWeight: pw.FontWeight.bold)),
                    pw.SizedBox(height: 4),
                    pw.Text('Paciente: ${_patientName ?? "N/A"}'),
                    pw.Text('Generado: ${dateFmt.format(now)}'),
                    if (_range != null)
                      pw.Text('Periodo: ${dateFmt.format(_range!.start)} - ${dateFmt.format(_range!.end)}'),
                  ]),
                  // Logo placeholder o Info Psicólogo
                  pw.Container(
                    padding: const pw.EdgeInsets.all(8),
                    decoration: pw.BoxDecoration(border: pw.Border.all(color: PdfColors.grey)),
                    child: pw.Text('Psicólogo/a', style: const pw.TextStyle(fontSize: 10, color: PdfColors.grey600)),
                  ),
                ],
              ),
            ),
            pw.SizedBox(height: 20),

            // --- KPIS GLOBALES ---
            pw.Row(
              mainAxisAlignment: pw.MainAxisAlignment.spaceAround,
              children: [
                _kpiBox('Total Registros', '$totalRuns'),
                _kpiBox('Emociones Únicas', '${emoCount.length}'),
                _kpiBox('Módulo más activo', _getMostActiveModule(dataByModule)),
              ],
            ),
            pw.SizedBox(height: 20),

            // --- TABLA RESUMEN EMOCIONES ---
            if (emoCount.isNotEmpty) ...[
               pw.Text('Frecuencia Emocional', style: titleStyle),
               pw.SizedBox(height: 5),
               _buildEmotionTable(emoCount, headerStyle, cellStyle),
               pw.SizedBox(height: 20),
            ],

            // --- TABLAS POR MÓDULO (Aquí recuperamos las estadísticas específicas) ---
            
            // Módulo 1
            if (dataByModule[1]!.isNotEmpty) ...[
              pw.Text('Módulo 1: Entiende tu mente', style: titleStyle),
              pw.SizedBox(height: 5),
              pw.TableHelper.fromTextArray(
                headers: ['Fecha', 'Situación', 'Emoción', 'Pensamiento', 'Conducta'],
                data: dataByModule[1]!.map((d) => [
                  fmtDt(d['createdAt']),
                  getSituation(d),
                  getEmotion(d),
                  getThought(d),
                  getBehavior(d),
                ]).toList(),
                headerStyle: headerStyle,
                cellStyle: cellStyle,
                headerDecoration: const pw.BoxDecoration(color: PdfColors.blue600),
                columnWidths: {
                  0: const pw.FixedColumnWidth(50), // Fecha
                  1: const pw.FlexColumnWidth(2),   // Situacion
                  2: const pw.FlexColumnWidth(1),   // Emocion
                  3: const pw.FlexColumnWidth(2),   // Pensamiento
                  4: const pw.FlexColumnWidth(2),   // Conducta
                },
              ),
              pw.SizedBox(height: 15),
            ],

            // Módulo 2 (Con Intensidad)
            if (dataByModule[2]!.isNotEmpty) ...[
              pw.Text('Módulo 2: Atrapa tus pensamientos', style: titleStyle),
              pw.SizedBox(height: 5),
              pw.TableHelper.fromTextArray(
                headers: ['Fecha', 'Situación', 'Pensamiento', 'Emoción', 'Intensidad'],
                data: dataByModule[2]!.map((d) => [
                  fmtDt(d['createdAt']),
                  getSituation(d),
                  getThought(d),
                  getEmotion(d),
                  '${getIntensity(d) ?? '-'}%',
                ]).toList(),
                headerStyle: headerStyle,
                cellStyle: cellStyle,
                headerDecoration: const pw.BoxDecoration(color: PdfColors.teal600),
                columnWidths: {
                   0: const pw.FixedColumnWidth(50),
                   4: const pw.FixedColumnWidth(40),
                }
              ),
              pw.SizedBox(height: 15),
            ],

            // Módulo 3 (Reestructuración - EL MÁS COMPLEJO)
            if (dataByModule[3]!.isNotEmpty) ...[
              pw.Text('Módulo 3: Cambia tu forma de pensar', style: titleStyle),
              pw.SizedBox(height: 5),
              // Usamos una tabla custom porque tiene muchas columnas
              pw.Table(
                border: pw.TableBorder.all(color: PdfColors.grey300),
                columnWidths: {
                  0: const pw.FixedColumnWidth(45), // Fecha
                  1: const pw.FlexColumnWidth(2),   // Pensamiento Auto
                  2: const pw.FlexColumnWidth(2),   // Pruebas
                  3: const pw.FlexColumnWidth(2),   // Alternativo
                  4: const pw.FixedColumnWidth(35), // Nuevo %
                },
                children: [
                  // Header
                  pw.TableRow(
                    decoration: const pw.BoxDecoration(color: PdfColors.orange600),
                    children: [
                      _th('Fecha', headerStyle),
                      _th('P. Trabajar / Pruebas', headerStyle), // Combinamos columnas visualmente si es necesario
                      _th('Contra / Amigo', headerStyle),
                      _th('P. Alternativo', headerStyle),
                      _th('Int.', headerStyle),
                    ]
                  ),
                  // Filas
                  ...dataByModule[3]!.map((d) {
                    return pw.TableRow(
                      children: [
                        _td(fmtDt(d['createdAt']), cellStyle),
                        _td('Trabajar: ${getThoughtToWork(d)}\n\nFavor: ${getEvidenceFor(d)}', cellStyle),
                        _td('Contra: ${getEvidenceAgainst(d)}\n\nAmigo: ${getFriendAdvice(d)}', cellStyle),
                        _td(getAltThought(d), cellStyle),
                        _td('${getIntensity(d) ?? '-'}%', cellStyle, align: pw.TextAlign.center),
                      ]
                    );
                  })
                ]
              ),
              pw.SizedBox(height: 15),
            ],

            // Módulo 4 (Plan de Acción)
            if (dataByModule[4]!.isNotEmpty) ...[
              pw.Text('Módulo 4: Da el siguiente paso', style: titleStyle),
              pw.SizedBox(height: 5),
              pw.TableHelper.fromTextArray(
                headers: ['Fecha', 'Acción Pequeña', 'Obstáculo', 'Cómo superarlo'],
                data: dataByModule[4]!.map((d) => [
                  fmtDt(d['createdAt']),
                  getAction(d),
                  getObstacle(d),
                  getOvercome(d),
                ]).toList(),
                headerStyle: headerStyle,
                cellStyle: cellStyle,
                headerDecoration: const pw.BoxDecoration(color: PdfColors.purple600),
                 columnWidths: {
                   0: const pw.FixedColumnWidth(50),
                }
              ),
              pw.SizedBox(height: 15),
            ],

            // Módulo 5 (Progreso)
            if (dataByModule[5]!.isNotEmpty) ...[
              pw.Text('Módulo 5: Mira tu progreso', style: titleStyle),
              pw.SizedBox(height: 5),
              pw.TableHelper.fromTextArray(
                headers: ['Fecha', 'Reflexión del progreso'],
                data: dataByModule[5]!.map((d) => [
                  fmtDt(d['createdAt']),
                  getReflection(d),
                ]).toList(),
                headerStyle: headerStyle,
                cellStyle: cellStyle,
                headerDecoration: const pw.BoxDecoration(color: PdfColors.indigo600),
                columnWidths: {
                   0: const pw.FixedColumnWidth(50),
                }
              ),
              pw.SizedBox(height: 15),
            ],

            // Módulo 6 (Herramientas)
            if (dataByModule[6]!.isNotEmpty) ...[
              pw.Text('Módulo 6: Tus herramientas', style: titleStyle),
              pw.SizedBox(height: 5),
              pw.TableHelper.fromTextArray(
                headers: ['Fecha', 'Pensamiento Útil', 'Acción Ayuda', 'Frase'],
                data: dataByModule[6]!.map((d) => [
                  fmtDt(d['createdAt']),
                  getUsefulThought(d),
                  getHelpfulAction(d),
                  getFavPhrase(d),
                ]).toList(),
                headerStyle: headerStyle,
                cellStyle: cellStyle,
                headerDecoration: const pw.BoxDecoration(color: PdfColors.green600),
                columnWidths: {
                   0: const pw.FixedColumnWidth(50),
                }
              ),
              pw.SizedBox(height: 15),
            ],
            
            // Footer final
             pw.Padding(
               padding: const pw.EdgeInsets.only(top: 20),
               child: pw.Text('Fin del informe.', style: const pw.TextStyle(fontSize: 10, color: PdfColors.grey500)),
             ),
          ];
        },
      ),
    );

    return await doc.save();
  }

  // --- Widgets internos para el PDF ---

  pw.Widget _kpiBox(String label, String value) {
    return pw.Container(
      padding: const pw.EdgeInsets.symmetric(horizontal: 12, vertical: 8),
      decoration: pw.BoxDecoration(
        border: pw.Border.all(color: PdfColors.grey400),
        borderRadius: pw.BorderRadius.circular(5),
      ),
      child: pw.Column(children: [
        pw.Text(value, style: pw.TextStyle(fontSize: 18, fontWeight: pw.FontWeight.bold, color: PdfColors.blue800)),
        pw.Text(label, style: const pw.TextStyle(fontSize: 9, color: PdfColors.grey700)),
      ]),
    );
  }

  pw.Widget _buildEmotionTable(Map<String, int> counts, pw.TextStyle header, pw.TextStyle cell) {
    final sorted = counts.entries.toList()..sort((a, b) => b.value.compareTo(a.value));
    return pw.TableHelper.fromTextArray(
      headers: ['Emoción', 'Frecuencia'],
      data: sorted.map((e) => [e.key, e.value.toString()]).toList(),
      headerStyle: header,
      cellStyle: cell,
      headerDecoration: const pw.BoxDecoration(color: PdfColors.grey700),
      cellAlignment: pw.Alignment.centerLeft,
      columnWidths: {0: const pw.FlexColumnWidth(2), 1: const pw.FlexColumnWidth(1)},
    );
  }

  pw.Widget _th(String text, pw.TextStyle style) => pw.Padding(
    padding: const pw.EdgeInsets.all(5),
    child: pw.Text(text, style: style, textAlign: pw.TextAlign.center),
  );

  pw.Widget _td(String text, pw.TextStyle style, {pw.TextAlign align = pw.TextAlign.left}) => pw.Padding(
    padding: const pw.EdgeInsets.all(5),
    child: pw.Text(text, style: style, textAlign: align),
  );

  String _getMostActiveModule(Map<int, List> data) {
    int maxId = 0;
    int maxCount = 0;
    data.forEach((k, v) {
      if (v.length > maxCount) {
        maxCount = v.length;
        maxId = k;
      }
    });
    if (maxCount == 0) return '-';
    return 'Módulo $maxId ($maxCount regs)';
  }

  // --------------------------------------------------------------------------
  //  UI Pantalla
  // --------------------------------------------------------------------------

  Future<void> _onPreview() async {
    if (_patientUid == null) {
      await _showNiceDialog(title: 'Selecciona un paciente', message: 'Elige un paciente primero.');
      return;
    }
    try {
      final bytes = await _buildPdfBytes();
      await Printing.layoutPdf(onLayout: (_) async => bytes);
    } catch (e) {
      if (!mounted) return;
      await _showNiceDialog(title: 'Error', message: '$e', iconColor: Colors.red);
    }
  }

  Future<void> _onShare() async {
    if (_patientUid == null) {
      await _showNiceDialog(title: 'Selecciona un paciente', message: 'Elige un paciente primero.');
      return;
    }
    try {
      final bytes = await _buildPdfBytes();
      final dateFmt = DateFormat('dd-MM-yyyy');
      final now = DateTime.now();
      await Printing.sharePdf(bytes: bytes, filename: 'informe_${_patientName ?? "paciente"}_${dateFmt.format(now)}.pdf');
    } catch (e) {
      if (!mounted) return;
      await _showNiceDialog(title: 'Error', message: '$e', iconColor: Colors.red);
    }
  }

  @override
  Widget build(BuildContext context) {
    final isPhone = MediaQuery.of(context).size.width < 600;

    return Scaffold(
      appBar: AppBar(title: const Text('Descargar Informes (PDF)')),
      body: Center(
        child: ConstrainedBox(
          constraints: const BoxConstraints(maxWidth: 800),
          child: ListView(
            padding: const EdgeInsets.all(24),
            children: [
              _PatientPicker(
                psicUid: _psicUid,
                selectedUid: _patientUid,
                onChanged: (uid) async {
                  setState(() { _patientUid = uid; _patientName = null; });
                  if (uid != null) {
                    final d = await FirebaseFirestore.instance.collection('users').doc(uid).get();
                    setState(() => _patientName = d.data()?['name'] ?? 'Pac');
                  }
                },
              ),
              const SizedBox(height: 16),
              ListTile(
                title: const Text('Rango de fechas (Opcional)'),
                subtitle: Text(_range == null 
                  ? 'Todo el historial' 
                  : '${DateFormat('dd/MM/yyyy').format(_range!.start)} - ${DateFormat('dd/MM/yyyy').format(_range!.end)}'),
                trailing: const Icon(Icons.calendar_today),
                onTap: _pickRange,
                shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(8), side: BorderSide(color: Colors.grey.shade300)),
              ),
              const SizedBox(height: 32),
              
              Wrap(
                spacing: 16, runSpacing: 16,
                alignment: WrapAlignment.center,
                children: [
                  SizedBox(
                    width: isPhone ? double.infinity : 250,
                    height: 50,
                    child: FilledButton.icon(
                      onPressed: _onPreview,
                      icon: const Icon(Icons.print),
                      label: const Text('Vista Previa / Imprimir'),
                    ),
                  ),
                  SizedBox(
                    width: isPhone ? double.infinity : 250,
                    height: 50,
                    child: OutlinedButton.icon(
                      onPressed: _onShare,
                      icon: const Icon(Icons.share),
                      label: const Text('Compartir PDF'),
                    ),
                  ),
                ],
              ),
              const SizedBox(height: 24),
              const Text(
                'Nota: El informe genera tablas detalladas específicas para cada módulo (ej. Plan de acción en Módulo 4, Reestructuración en Módulo 3) además de un resumen de emociones.',
                textAlign: TextAlign.center,
                style: TextStyle(color: Colors.grey, fontSize: 12),
              )
            ],
          ),
        ),
      ),
    );
  }
}