// lib/features/psicologo/reports_dashboard.dart
import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:fl_chart/fl_chart.dart';
import 'package:flutter/material.dart';

class PsychReportsDashboardPage extends StatefulWidget {
  const PsychReportsDashboardPage({super.key});

  @override
  State<PsychReportsDashboardPage> createState() =>
      _PsychReportsDashboardPageState();
}

class _PsychReportsDashboardPageState extends State<PsychReportsDashboardPage>
    with SingleTickerProviderStateMixin {
  String? _selectedPatientUid;
  late final TabController _tab;

  @override
  void initState() {
    super.initState();
    _tab = TabController(length: 7, vsync: this); // 6 módulos + Global
  }

  @override
  void dispose() {
    _tab.dispose();
    super.dispose();
  }

  String get _uidPsic => FirebaseAuth.instance.currentUser!.uid;

  // Query básico
  Query<Map<String, dynamic>> _runsQuery(String uid, String moduleId) {
    final mid = int.tryParse(moduleId.replaceAll('mod', '')) ?? 0;
    return FirebaseFirestore.instance
        .collection('users')
        .doc(uid)
        .collection('runs')
        .where('moduleId', isEqualTo: mid)
        .orderBy('createdAt', descending: true); // Descending para ver lo más reciente arriba en la tabla
  }

  @override
  Widget build(BuildContext context) {
    final cs = Theme.of(context).colorScheme;

    return Scaffold(
      appBar: AppBar(
        title: const Text('Informes y estadísticas'),
        backgroundColor: Colors.transparent,
        foregroundColor: cs.onSurface,
        bottom: TabBar(
          controller: _tab,
          isScrollable: true,
          labelColor: cs.primary,
          unselectedLabelColor: cs.onSurface.withOpacity(.7),
          indicatorColor: cs.primary,
          tabs: const [
            Tab(text: 'M1: Situación'),
            Tab(text: 'M2: Pensamientos'),
            Tab(text: 'M3: Cambio'),
            Tab(text: 'M4: Acción'),
            Tab(text: 'M5: Progreso'),
            Tab(text: 'M6: Herramientas'),
            Tab(text: 'Global'),
          ],
        ),
      ),
      body: Column(
        children: [
          const SizedBox(height: 8),
          _PatientPicker(
            psicUid: _uidPsic,
            onChanged: (uid) => setState(() => _selectedPatientUid = uid),
            selectedUid: _selectedPatientUid,
          ),
          const Divider(height: 1),
          Expanded(
            child: _selectedPatientUid == null
                ? Center(
                    child: Text(
                      'Selecciona un paciente para ver informes.',
                      style: Theme.of(context).textTheme.titleMedium,
                    ),
                  )
                : TabBarView(
                    controller: _tab,
                    children: [
                      _ModuleTab(
                          moduleId: 'mod1',
                          title: 'Entiende tu mente',
                          uid: _selectedPatientUid!),
                      _ModuleTab(
                          moduleId: 'mod2',
                          title: 'Atrapa tus pensamientos',
                          uid: _selectedPatientUid!),
                      _ModuleTab(
                          moduleId: 'mod3',
                          title: 'Cambia tu forma de pensar',
                          uid: _selectedPatientUid!),
                      _ModuleTab(
                          moduleId: 'mod4',
                          title: 'Da el siguiente paso',
                          uid: _selectedPatientUid!),
                      _ModuleTab(
                          moduleId: 'mod5',
                          title: 'Mira tu progreso',
                          uid: _selectedPatientUid!),
                      _ModuleTab(
                          moduleId: 'mod6',
                          title: 'Tus herramientas',
                          uid: _selectedPatientUid!),
                      _GlobalCrossTab(
                        patientUid: _selectedPatientUid!,
                        runsQuery: _runsQuery,
                      ),
                    ],
                  ),
          ),
        ],
      ),
    );
  }
}

// -----------------------------------------------------------------------------
//  HELPERS DE EXTRACCIÓN (NUEVOS PARA TUS CAMPOS)
// -----------------------------------------------------------------------------

String _read(Map<String, dynamic> data, List<String> keys, {String fallback = '—'}) {
  final answers = data['answers'];
  if (answers is! Map) return fallback;
  
  for (final k in keys) {
    if (answers[k] != null && answers[k].toString().isNotEmpty) {
      return answers[k].toString();
    }
  }
  return fallback;
}

// Comunes
String getSituation(Map<String, dynamic> d) => _read(d, ['situacion', 'situation']);
String getEmotion(Map<String, dynamic> d) => _read(d, ['emocion', 'emotion']);
String getThought(Map<String, dynamic> d) => _read(d, ['pensamiento', 'thought']);
String getBehavior(Map<String, dynamic> d) => _read(d, ['conducta', 'behavior']);
String getAltThought(Map<String, dynamic> d) => _read(d, ['pensamiento_alternativo', 'alt_thought']);
int? getIntensity(Map<String, dynamic> d) {
  final v = d['intensity'] ?? (d['answers'] is Map ? d['answers']['intensidad'] : null);
  if (v is num) return v.round();
  return int.tryParse(v?.toString() ?? '');
}

// Modulo 3 Específicos
String getThoughtToWork(Map<String, dynamic> d) => _read(d, ['pensamiento_trabajar', 'thought_work']);
String getEvidenceFor(Map<String, dynamic> d) => _read(d, ['pruebas_favor', 'evidence_for']);
String getEvidenceAgainst(Map<String, dynamic> d) => _read(d, ['pruebas_contra', 'evidence_against']);
String getOtherExpl(Map<String, dynamic> d) => _read(d, ['otra_explicacion', 'other_explanation']);
String getFriendAdvice(Map<String, dynamic> d) => _read(d, ['amigo', 'friend_advice']);

// Modulo 4 Específicos
String getAction(Map<String, dynamic> d) => _read(d, ['accion', 'action_plan']);
String getObstacle(Map<String, dynamic> d) => _read(d, ['obstaculo', 'obstacle']);
String getOvercome(Map<String, dynamic> d) => _read(d, ['superar', 'overcome']);

// Modulo 5 Específicos
String getReflection(Map<String, dynamic> d) => _read(d, ['reflexion', 'reflection']);

// Modulo 6 Específicos
String getUsefulThought(Map<String, dynamic> d) => _read(d, ['pensamiento_util', 'useful_thought']);
String getHelpfulAction(Map<String, dynamic> d) => _read(d, ['accion_ayuda', 'helpful_action']);
String getFavPhrase(Map<String, dynamic> d) => _read(d, ['frase_favorita', 'fav_phrase']);
String getDiffSelection(Map<String, dynamic> d) => _read(d, ['momento_dificil', 'diff_selection']);

String formatDate(Timestamp? ts) {
  if (ts == null) return '-';
  final dt = ts.toDate();
  return '${dt.day}/${dt.month}/${dt.year} ${dt.hour}:${dt.minute.toString().padLeft(2, '0')}';
}

// -----------------------------------------------------------------------------
//  WIDGET PRINCIPAL DE PESTAÑA DE MÓDULO
// -----------------------------------------------------------------------------

class _ModuleTab extends StatelessWidget {
  final String moduleId;
  final String title;
  final String uid;

  const _ModuleTab({
    required this.moduleId,
    required this.title,
    required this.uid,
  });

  @override
  Widget build(BuildContext context) {
    // Reutilizamos la lógica de query
    final mid = int.tryParse(moduleId.replaceAll('mod', '')) ?? 0;
    final q = FirebaseFirestore.instance
        .collection('users')
        .doc(uid)
        .collection('runs')
        .where('moduleId', isEqualTo: mid)
        .orderBy('createdAt', descending: true);

    return StreamBuilder<QuerySnapshot<Map<String, dynamic>>>(
      stream: q.snapshots(),
      builder: (context, snap) {
        if (snap.hasError) return Center(child: Text('Error: ${snap.error}'));
        if (snap.connectionState == ConnectionState.waiting) {
          return const Center(child: CircularProgressIndicator());
        }

        final docs = snap.data?.docs ?? [];
        if (docs.isEmpty) return _EmptyState(text: 'Sin registros en $title');

        final dataList = docs.map((e) => e.data()).toList();

        // Determinar qué gráficas mostrar según el módulo
        final showIntensityChart = ['mod2', 'mod3'].contains(moduleId);
        final showEmotionChart = ['mod1', 'mod2', 'mod3'].contains(moduleId);

        return ListView(
          padding: const EdgeInsets.all(16),
          children: [
            _SectionTitle(title),
            const SizedBox(height: 10),
            
            // 1. Gráfica de Emociones (Solo si aplica)
            if (showEmotionChart) ...[
              _buildEmotionChart(context, dataList),
              const SizedBox(height: 20),
            ],

            // 2. Gráfica de Intensidad (Solo si aplica)
            if (showIntensityChart) ...[
              const _SectionTitle('Evolución de la Intensidad'),
              const SizedBox(height: 10),
              _buildIntensityChart(context, dataList),
              const SizedBox(height: 20),
            ],

            // 3. Tabla Específica
            const _SectionTitle('Registros Detallados'),
            const SizedBox(height: 10),
            _SpecificModuleTable(moduleId: moduleId, data: dataList),
            
            const SizedBox(height: 40),
          ],
        );
      },
    );
  }

  Widget _buildEmotionChart(BuildContext context, List<Map<String, dynamic>> data) {
    final Map<String, int> counts = {};
    for (var d in data) {
      final e = getEmotion(d).trim();
      if (e != '—') {
        counts[e] = (counts[e] ?? 0) + 1;
      }
    }
    if (counts.isEmpty) return const SizedBox.shrink();

    final keys = counts.keys.toList();
    final cs = Theme.of(context).colorScheme;

    return AspectRatio(
      aspectRatio: 1.7,
      child: BarChart(
        BarChartData(
          barGroups: List.generate(keys.length, (i) {
            return BarChartGroupData(x: i, barRods: [
              BarChartRodData(
                toY: counts[keys[i]]!.toDouble(),
                color: cs.primary,
                width: 16,
                borderRadius: BorderRadius.circular(4),
              )
            ]);
          }),
          titlesData: FlTitlesData(
            topTitles: const AxisTitles(sideTitles: SideTitles(showTitles: false)),
            rightTitles: const AxisTitles(sideTitles: SideTitles(showTitles: false)),
            bottomTitles: AxisTitles(
              sideTitles: SideTitles(
                showTitles: true,
                getTitlesWidget: (val, meta) {
                  final idx = val.toInt();
                  if (idx >= keys.length) return const SizedBox.shrink();
                  return Padding(
                    padding: const EdgeInsets.only(top: 8.0),
                    child: Text(keys[idx], style: const TextStyle(fontSize: 10)),
                  );
                },
              ),
            ),
          ),
          borderData: FlBorderData(show: false),
          gridData: const FlGridData(show: true, drawVerticalLine: false),
        ),
      ),
    );
  }

  Widget _buildIntensityChart(BuildContext context, List<Map<String, dynamic>> data) {
    // Ordenar cronológicamente para la línea de tiempo
    final sorted = List<Map<String, dynamic>>.from(data);
    sorted.sort((a, b) {
      final tA = (a['createdAt'] as Timestamp?)?.toDate() ?? DateTime(2000);
      final tB = (b['createdAt'] as Timestamp?)?.toDate() ?? DateTime(2000);
      return tA.compareTo(tB);
    });

    final spots = <FlSpot>[];
    for (int i = 0; i < sorted.length; i++) {
      final val = getIntensity(sorted[i]);
      if (val != null) {
        spots.add(FlSpot(i.toDouble(), val.toDouble()));
      }
    }

    if (spots.isEmpty) return const SizedBox.shrink();
    final cs = Theme.of(context).colorScheme;

    return SizedBox(
      height: 180,
      child: LineChart(
        LineChartData(
          minY: 0, maxY: 100,
          lineBarsData: [
            LineChartBarData(
              spots: spots,
              isCurved: true,
              color: cs.secondary,
              barWidth: 3,
              dotData: const FlDotData(show: true),
            ),
          ],
          titlesData: const FlTitlesData(
             topTitles: AxisTitles(sideTitles: SideTitles(showTitles: false)),
             rightTitles: AxisTitles(sideTitles: SideTitles(showTitles: false)),
             bottomTitles: AxisTitles(sideTitles: SideTitles(showTitles: false)), // Ocultamos fechas x espacio
          ),
          gridData: const FlGridData(show: true, horizontalInterval: 20),
          borderData: FlBorderData(show: true, border: Border.all(color: Colors.black12)),
        ),
      ),
    );
  }
}

// -----------------------------------------------------------------------------
//  TABLA DINÁMICA ESPECÍFICA POR MÓDULO
// -----------------------------------------------------------------------------

class _SpecificModuleTable extends StatelessWidget {
  final String moduleId;
  final List<Map<String, dynamic>> data;

  const _SpecificModuleTable({required this.moduleId, required this.data});

  @override
  Widget build(BuildContext context) {
    // Definimos las columnas y la función de construcción de filas según el módulo
    List<DataColumn> columns = [];
    List<DataRow> rows = [];

    switch (moduleId) {
      case 'mod1':
        columns = const [
          DataColumn(label: Text('Fecha')),
          DataColumn(label: Text('Situación')),
          DataColumn(label: Text('Emoción')),
          DataColumn(label: Text('Pensamiento')),
          DataColumn(label: Text('Conducta')),
        ];
        rows = data.map((d) => DataRow(cells: [
          _cell(formatDate(d['createdAt'])),
          _cell(getSituation(d), width: 150),
          _cell(getEmotion(d)),
          _cell(getThought(d), width: 150),
          _cell(getBehavior(d), width: 150),
        ])).toList();
        break;

      case 'mod2':
        columns = const [
          DataColumn(label: Text('Fecha')),
          DataColumn(label: Text('Situación')),
          DataColumn(label: Text('Emoción')),
          DataColumn(label: Text('Pensamiento')),
          DataColumn(label: Text('Conducta')),
          DataColumn(label: Text('Intensidad')),
        ];
        rows = data.map((d) => DataRow(cells: [
          _cell(formatDate(d['createdAt'])),
          _cell(getSituation(d), width: 120),
          _cell(getEmotion(d)),
          _cell(getThought(d), width: 120),
          _cell(getBehavior(d), width: 120),
          _cell(getIntensity(d)?.toString() ?? '-', isBold: true),
        ])).toList();
        break;

      case 'mod3':
        columns = const [
          DataColumn(label: Text('Fecha')),
          DataColumn(label: Text('Pensamiento a trabajar')),
          DataColumn(label: Text('Pruebas a favor')),
          DataColumn(label: Text('Pruebas en contra')),
          DataColumn(label: Text('Otra explicación')),
          DataColumn(label: Text('Dirías a un amigo')),
          DataColumn(label: Text('P. Alternativo')),
          DataColumn(label: Text('Nueva Intensidad')),
        ];
        rows = data.map((d) => DataRow(cells: [
          _cell(formatDate(d['createdAt'])),
          _cell(getThoughtToWork(d), width: 140),
          _cell(getEvidenceFor(d), width: 140),
          _cell(getEvidenceAgainst(d), width: 140),
          _cell(getOtherExpl(d), width: 140),
          _cell(getFriendAdvice(d), width: 140),
          _cell(getAltThought(d), width: 140, isBold: true),
          _cell(getIntensity(d)?.toString() ?? '-', isBold: true),
        ])).toList();
        break;

      case 'mod4':
        columns = const [
          DataColumn(label: Text('Fecha')),
          DataColumn(label: Text('Acción pequeña')),
          DataColumn(label: Text('Obstáculo')),
          DataColumn(label: Text('Cómo superarlo')),
        ];
        rows = data.map((d) => DataRow(cells: [
          _cell(formatDate(d['createdAt'])),
          _cell(getAction(d), width: 180),
          _cell(getObstacle(d), width: 180),
          _cell(getOvercome(d), width: 180),
        ])).toList();
        break;

      case 'mod5':
        columns = const [
          DataColumn(label: Text('Fecha')),
          DataColumn(label: Text('Reflexión del progreso')),
        ];
        rows = data.map((d) => DataRow(cells: [
          _cell(formatDate(d['createdAt'])),
          _cell(getReflection(d), width: 300),
        ])).toList();
        break;

      case 'mod6':
        columns = const [
          DataColumn(label: Text('Fecha')),
          DataColumn(label: Text('Pensamiento útil')),
          DataColumn(label: Text('Acción ayuda')),
          DataColumn(label: Text('Frase fav.')),
          DataColumn(label: Text('En dificultad')),
        ];
        rows = data.map((d) => DataRow(cells: [
          _cell(formatDate(d['createdAt'])),
          _cell(getUsefulThought(d), width: 150),
          _cell(getHelpfulAction(d), width: 150),
          _cell(getFavPhrase(d), width: 150),
          _cell(getDiffSelection(d), width: 150),
        ])).toList();
        break;
      
      default:
        return const Text('Módulo desconocido');
    }

    // Scroll horizontal para tablas anchas
    return SingleChildScrollView(
      scrollDirection: Axis.horizontal,
      child: DataTable(
        headingRowColor: MaterialStateProperty.all(
          Theme.of(context).colorScheme.surfaceVariant.withOpacity(0.3),
        ),
        dataRowMinHeight: 30,
        dataRowMaxHeight: double.infinity, // Permitir que las celdas crezcan verticalmente
        columnSpacing: 20,
        columns: columns,
        rows: rows,
      ),
    );
  }

  DataCell _cell(String text, {double? width, bool isBold = false}) {
    return DataCell(
      Container(
        width: width, // Si es null, se ajusta al contenido (pero cuidado con tablas anchas)
        padding: const EdgeInsets.symmetric(vertical: 8),
        child: Text(
          text,
          style: TextStyle(
            fontWeight: isBold ? FontWeight.bold : FontWeight.normal,
            fontSize: 13,
          ),
          maxLines: 10, // Permitir varias líneas
          overflow: TextOverflow.ellipsis,
        ),
      ),
    );
  }
}

// -----------------------------------------------------------------------------
//  OTROS COMPONENTES UI (Picker, EmptyState, etc)
// -----------------------------------------------------------------------------

class _PatientPicker extends StatelessWidget {
  final String psicUid;
  final String? selectedUid;
  final ValueChanged<String?> onChanged;

  const _PatientPicker({
    required this.psicUid,
    required this.onChanged,
    required this.selectedUid,
  });

  @override
  Widget build(BuildContext context) {
    // Nota: Asegúrate de tener el índice compuesto en Firestore si usas múltiples where/orderBy
    final q = FirebaseFirestore.instance
        .collection('users')
        .where('role', isEqualTo: 'patient')
        .where('createdBy', isEqualTo: psicUid); 
        // .orderBy('name'); // A veces requiere índice compuesto, quitar si da error.

    final cs = Theme.of(context).colorScheme;

    return StreamBuilder<QuerySnapshot<Map<String, dynamic>>>(
      stream: q.snapshots(),
      builder: (context, snap) {
        if (!snap.hasData) return const LinearProgressIndicator();
        final docs = snap.data!.docs;
        if (docs.isEmpty) return const Padding(padding: EdgeInsets.all(16), child: Text('No tienes pacientes asignados.'));

        return Padding(
          padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
          child: DropdownButtonFormField<String>(
            decoration: InputDecoration(
              labelText: 'Seleccionar Paciente',
              prefixIcon: const Icon(Icons.person_search),
              border: OutlineInputBorder(borderRadius: BorderRadius.circular(12)),
              filled: true,
              fillColor: cs.surface,
              contentPadding: const EdgeInsets.symmetric(horizontal: 12, vertical: 12)
            ),
            items: docs.map((d) {
              final data = d.data();
              return DropdownMenuItem(
                value: d.id,
                child: Text(data['name'] ?? 'Sin nombre'),
              );
            }).toList(),
            value: selectedUid,
            onChanged: onChanged,
          ),
        );
      },
    );
  }
}

class _EmptyState extends StatelessWidget {
  final String text;
  const _EmptyState({required this.text});
  @override
  Widget build(BuildContext context) {
    return Center(
      child: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          Icon(Icons.inbox, size: 48, color: Theme.of(context).disabledColor),
          const SizedBox(height: 8),
          Text(text, style: TextStyle(color: Theme.of(context).disabledColor)),
        ],
      ),
    );
  }
}

class _SectionTitle extends StatelessWidget {
  final String text;
  const _SectionTitle(this.text);
  @override
  Widget build(BuildContext context) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          text,
          style: Theme.of(context).textTheme.titleMedium?.copyWith(
                fontWeight: FontWeight.bold,
                color: Theme.of(context).colorScheme.primary,
              ),
        ),
        const Divider(),
      ],
    );
  }
}

// -----------------------------------------------------------------------------
//  TAB GLOBAL (Sin cambios mayores, solo integración)
// -----------------------------------------------------------------------------

class _GlobalCrossTab extends StatelessWidget {
  final String patientUid;
  final Function(String, String) runsQuery;

  const _GlobalCrossTab({
    required this.patientUid,
    required this.runsQuery,
  });

  @override
  Widget build(BuildContext context) {
    // Implementación simplificada para el ejemplo
    return const Center(child: Text('Aquí irían las estadísticas globales cruzadas.'));
  }
}