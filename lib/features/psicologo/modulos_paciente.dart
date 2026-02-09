// lib/features/psicologo/modulos_paciente.dart
import 'package:flutter/material.dart';
import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:login/services/modulos_service.dart';

//Aqui se gestionan que modulos esatn disponibles para un paciente 
//-*----------------------------------
/// Pantalla: el psicólogo habilita/deshabilita los módulos de un paciente.
class PsychPatientModulesPage extends StatefulWidget {
  final String patientUid;
  final String patientName;

  const PsychPatientModulesPage({
    super.key,
    required this.patientUid,
    required this.patientName,
  });

  @override
  State<PsychPatientModulesPage> createState() =>
      _PsychPatientModulesPageState();
}

class _PsychPatientModulesPageState extends State<PsychPatientModulesPage> {
  final _svc = ModulesService();
  bool _seeding = false;

  // Nombres que verán ambos (psicólogo/paciente).
  static const _titles = <String>[
    'Entiende tu mente',
    'Atrapa tus pensamientos',
    'Piensa diferente',
    'Da el siguiente paso',
    'Mira tu progreso',
    'Lleva tus herramientas contigo',
  ];

  @override
  void initState() {
    super.initState();
    _seedIfEmpty();
  }

  Future<void> _seedIfEmpty() async {
    setState(() => _seeding = true);
    try {
      await _svc.seedIfEmpty(widget.patientUid, _titles);
    } finally {
      if (mounted) setState(() => _seeding = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title:
            Text('Módulos de ${widget.patientName.isEmpty ? "Paciente" : widget.patientName}'),
      ),
      body: _seeding
          ? const Center(child: CircularProgressIndicator())
          : StreamBuilder<QuerySnapshot<Map<String, dynamic>>>(
              stream: _svc.modules$(widget.patientUid),
              builder: (context, snap) {
                if (snap.connectionState == ConnectionState.waiting) {
                  return const Center(child: CircularProgressIndicator());
                }
                if (snap.hasError) {
                  return Center(
                    child: Padding(
                      padding: const EdgeInsets.all(24),
                      child: Text(
                        'Error cargando módulos:\n${snap.error}',
                        textAlign: TextAlign.center,
                        style: const TextStyle(color: Colors.red),
                      ),
                    ),
                  );
                }

                final docs = snap.data?.docs ?? [];

                // Si por algún motivo aún no hay docs, mostramos un botón para sembrar.
                if (docs.isEmpty) {
                  return Center(
                    child: Column(
                      mainAxisSize: MainAxisSize.min,
                      children: [
                        const Text(
                          'Este paciente todavía no tiene switches de módulos.',
                          textAlign: TextAlign.center,
                        ),
                        const SizedBox(height: 12),
                        FilledButton(
                          onPressed: _seedIfEmpty,
                          child: const Text('Crear switches iniciales'),
                        ),
                      ],
                    ),
                  );
                }

                return ListView.separated(
                  padding: const EdgeInsets.fromLTRB(16, 12, 16, 24),
                  itemBuilder: (context, index) {
                    final d = docs[index];
                    final id = int.tryParse(d.id) ?? (index + 1);
                    final data = d.data();
                    final enabled = data['enabled'] == true;

                    // Título: si Firestore trae "title" úsalo; si no, toma el del arreglo local
                    final title = (data['title'] as String?) ??
                        (id >= 1 && id <= _titles.length
                            ? _titles[id - 1]
                            : 'Módulo $id');

                    return SwitchListTile.adaptive(
                      title: Text(title),
                      subtitle: Text('ID $id • ${enabled ? "Habilitado" : "Deshabilitado"}'),
                      value: enabled,
                      onChanged: (val) async {
                        await _svc.setEnabled(
                          patientUid: widget.patientUid,
                          moduleId: id,
                          enabled: val,
                          title: title,
                        );
                      },
                    );
                  },
                  separatorBuilder: (_, __) => const Divider(height: 1),
                  itemCount: docs.length,
                );
              },
            ),
    );
  }
}
