// lib/features/psicologo/deactivate_patient.dart
import 'package:flutter/material.dart';
import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:firebase_auth/firebase_auth.dart';

import 'package:login/utils/theme.dart' show Styles, Borde;

enum PatientFilter { activos, inactivos, todos }

class PsychDeactivatePage extends StatefulWidget {
  const PsychDeactivatePage({super.key});

  @override
  State<PsychDeactivatePage> createState() => _PsychDeactivatePageState();
}

class _PsychDeactivatePageState extends State<PsychDeactivatePage> {
  final _searchCtrl = TextEditingController();
  PatientFilter _filter = PatientFilter.activos;

  String get _uidPsic => FirebaseAuth.instance.currentUser!.uid;

  Query<Map<String, dynamic>> _baseQuery() {
    final db = FirebaseFirestore.instance;
    Query<Map<String, dynamic>> q = db
        .collection('users')
        .where('role', isEqualTo: 'patient')
        .where('createdBy', isEqualTo: _uidPsic);

    switch (_filter) {
      case PatientFilter.activos:
        q = q.where('isActive', isEqualTo: true);
        break;
      case PatientFilter.inactivos:
        q = q.where('isActive', isEqualTo: false);
        break;
      case PatientFilter.todos:
        break;
    }

    q = q.orderBy('name', descending: false);
    return q;
  }

  @override
  void dispose() {
    _searchCtrl.dispose();
    super.dispose();
  }

  Future<void> _togglePatient({
    required String patientUid,
    required bool nextActive,
  }) async {
    final db = FirebaseFirestore.instance;
    final docRef = db.collection('users').doc(patientUid);

    try {
      await db.runTransaction((tx) async {
        final snap = await tx.get(docRef);
        if (!snap.exists) throw Exception('El paciente ya no existe.');
        final data = snap.data() as Map<String, dynamic>;
        if (data['createdBy'] != _uidPsic) {
          throw Exception('No tienes permiso para cambiar a este paciente.');
        }

        final update = <String, dynamic>{
          'isActive': nextActive,
          if (!nextActive) 'disabledAt': FieldValue.serverTimestamp(),
          if (nextActive) 'reactivatedAt': FieldValue.serverTimestamp(),
        };
        tx.update(docRef, update);
      });

      if (!mounted) return;
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text(nextActive
              ? 'Paciente reactivado correctamente.'
              : 'Paciente inhabilitado correctamente.'),
        ),
      );
    } catch (e) {
      if (!mounted) return;
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text('Error: $e')),
      );
    }
  }

  Future<void> _confirmAndToggle({
    required String patientUid,
    required String name,
    required bool currentActive,
  }) async {
    final nextActive = !currentActive;

    final ok = await showDialog<bool>(
      context: context,
      builder: (_) => AlertDialog(
        title: Text(nextActive ? 'Reactivar paciente' : 'Inhabilitar paciente'),
        content: Text(
          nextActive
              ? '¿Deseas reactivar a "$name"? Podrá volver a iniciar sesión y usar los módulos.'
              : '¿Deseas inhabilitar a "$name"? No podrá iniciar sesión ni usar los módulos hasta que lo reactives.',
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context, false),
            child: const Text('Cancelar'),
          ),
          FilledButton(
            onPressed: () => Navigator.pop(context, true),
            child: Text(nextActive ? 'Reactivar' : 'Inhabilitar'),
          ),
        ],
      ),
    );

    if (ok == true) {
      await _togglePatient(patientUid: patientUid, nextActive: nextActive);
    }
  }

  @override
  Widget build(BuildContext context) {
    final t = Theme.of(context);
    final screenWidth = MediaQuery.of(context).size.width;
    final isSmallScreen = screenWidth < 600;
    final isMediumScreen = screenWidth >= 600 && screenWidth < 900;

    return Scaffold(
      appBar: AppBar(
        title: Text(
          isSmallScreen ? 'Gestionar pacientes' : 'Dar de baja / Reactivar pacientes',
          style: TextStyle(fontSize: isSmallScreen ? 16 : 20),
        ),
      ),
      body: SafeArea(
        child: Column(
          children: [
            // Buscador
            Padding(
              padding: EdgeInsets.fromLTRB(
                isSmallScreen ? 12 : 16,
                isSmallScreen ? 12 : 16,
                isSmallScreen ? 12 : 16,
                8,
              ),
              child: TextField(
                controller: _searchCtrl,
                decoration: InputDecoration(
                  labelText: 'Buscar por nombre o correo',
                  labelStyle: TextStyle(fontSize: isSmallScreen ? 14 : 16),
                  prefixIcon: Icon(Icons.search, size: isSmallScreen ? 20 : 24),
                  border: const OutlineInputBorder(borderRadius: Borde.radius12),
                ),
                onChanged: (_) => setState(() {}),
              ),
            ),

            // Filtro
            Padding(
              padding: EdgeInsets.symmetric(
                horizontal: isSmallScreen ? 12 : 16,
                vertical: 4,
              ),
              child: isSmallScreen
                  ? SingleChildScrollView(
                      scrollDirection: Axis.horizontal,
                      child: SegmentedButton<PatientFilter>(
                        segments: const [
                          ButtonSegment(
                            value: PatientFilter.activos,
                            label: Text('Activos'),
                            icon: Icon(Icons.verified_user, size: 18),
                          ),
                          ButtonSegment(
                            value: PatientFilter.inactivos,
                            label: Text('Inactivos'),
                            icon: Icon(Icons.person_off, size: 18),
                          ),
                          ButtonSegment(
                            value: PatientFilter.todos,
                            label: Text('Todos'),
                            icon: Icon(Icons.all_inclusive, size: 18),
                          ),
                        ],
                        selected: <PatientFilter>{_filter},
                        onSelectionChanged: (sel) {
                          setState(() => _filter = sel.first);
                        },
                      ),
                    )
                  : SegmentedButton<PatientFilter>(
                      segments: const [
                        ButtonSegment(
                          value: PatientFilter.activos,
                          label: Text('Activos'),
                          icon: Icon(Icons.verified_user),
                        ),
                        ButtonSegment(
                          value: PatientFilter.inactivos,
                          label: Text('Inactivos'),
                          icon: Icon(Icons.person_off),
                        ),
                        ButtonSegment(
                          value: PatientFilter.todos,
                          label: Text('Todos'),
                          icon: Icon(Icons.all_inclusive),
                        ),
                      ],
                      selected: <PatientFilter>{_filter},
                      onSelectionChanged: (sel) {
                        setState(() => _filter = sel.first);
                      },
                    ),
            ),
            SizedBox(height: isSmallScreen ? 6 : 8),

            // Lista
            Expanded(
              child: StreamBuilder<QuerySnapshot<Map<String, dynamic>>>(
                stream: _baseQuery().snapshots(),
                builder: (context, snapshot) {
                  if (snapshot.connectionState == ConnectionState.waiting) {
                    return const Center(child: CircularProgressIndicator());
                  }
                  if (snapshot.hasError) {
                    return Center(child: Text('Error: ${snapshot.error}'));
                  }

                  final docs = snapshot.data?.docs ?? [];
                  final term = _searchCtrl.text.trim().toLowerCase();

                  final filtered = docs.where((d) {
                    final data = d.data();
                    final name = (data['name'] ?? '').toString().toLowerCase();
                    final email = (data['email'] ?? '').toString().toLowerCase();
                    if (term.isEmpty) return true;
                    return name.contains(term) || email.contains(term);
                  }).toList();

                  if (filtered.isEmpty) {
                    return const Center(child: Text('No hay resultados.'));
                  }

                  return ListView.separated(
                    padding: EdgeInsets.fromLTRB(
                      isSmallScreen ? 12 : 16,
                      8,
                      isSmallScreen ? 12 : 16,
                      isSmallScreen ? 16 : 24,
                    ),
                    itemBuilder: (_, i) {
                      final doc = filtered[i];
                      final data = doc.data();
                      final uid = doc.id;
                      final name = (data['name'] ?? 'Sin nombre').toString();
                      final email = (data['email'] ?? '').toString();
                      final isActive = (data['isActive'] ?? true) == true;

                      return Card(
                        color: t.cardTheme.color ?? Styles.fondocontenedores,
                        shape: const RoundedRectangleBorder(borderRadius: Borde.radius12),
                        elevation: t.cardTheme.elevation ?? 0,
                        child: isSmallScreen
                            ? _buildCompactTile(context, uid, name, email, isActive)
                            : _buildFullTile(context, uid, name, email, isActive, isMediumScreen),
                      );
                    },
                    separatorBuilder: (_, __) => SizedBox(height: isSmallScreen ? 6 : 8),
                    itemCount: filtered.length,
                  );
                },
              ),
            ),
          ],
        ),
      ),
    );
  }

  // Tile compacto para pantallas pequeñas
  Widget _buildCompactTile(
    BuildContext context,
    String uid,
    String name,
    String email,
    bool isActive,
  ) {
    return Padding(
      padding: const EdgeInsets.all(12),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              CircleAvatar(
                radius: 20,
                child: Icon(isActive ? Icons.person : Icons.person_off, size: 20),
              ),
              const SizedBox(width: 12),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      name,
                      style: const TextStyle(fontWeight: FontWeight.w700, fontSize: 15),
                    ),
                    const SizedBox(height: 2),
                    Text(
                      email,
                      style: const TextStyle(fontSize: 12, color: Colors.grey),
                      overflow: TextOverflow.ellipsis,
                    ),
                  ],
                ),
              ),
            ],
          ),
          const SizedBox(height: 10),
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              Container(
                padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
                decoration: BoxDecoration(
                  color: isActive
                      ? Colors.green.withOpacity(0.15)
                      : Colors.red.withOpacity(0.15),
                  borderRadius: Borde.radius12,
                ),
                child: Text(
                  isActive ? 'Activo' : 'Inactivo',
                  style: TextStyle(
                    color: isActive ? Colors.green.shade700 : Colors.red.shade700,
                    fontWeight: FontWeight.w600,
                    fontSize: 12,
                  ),
                ),
              ),
              FilledButton.tonalIcon(
                onPressed: () => _confirmAndToggle(
                  patientUid: uid,
                  name: name,
                  currentActive: isActive,
                ),
                icon: Icon(isActive ? Icons.block : Icons.refresh, size: 18),
                label: Text(isActive ? 'Inhabilitar' : 'Reactivar', style: const TextStyle(fontSize: 13)),
              ),
            ],
          ),
        ],
      ),
    );
  }

  // Tile completo para pantallas grandes
  Widget _buildFullTile(
    BuildContext context,
    String uid,
    String name,
    String email,
    bool isActive,
    bool isMediumScreen,
  ) {
    return ListTile(
      contentPadding: EdgeInsets.symmetric(
        horizontal: isMediumScreen ? 12 : 16,
        vertical: isMediumScreen ? 6 : 8,
      ),
      leading: CircleAvatar(
        radius: isMediumScreen ? 22 : 24,
        child: Icon(isActive ? Icons.person : Icons.person_off, size: isMediumScreen ? 22 : 24),
      ),
      title: Text(
        name,
        style: TextStyle(
          fontWeight: FontWeight.w700,
          fontSize: isMediumScreen ? 15 : 16,
        ),
      ),
      subtitle: Text(email, style: TextStyle(fontSize: isMediumScreen ? 13 : 14)),
      trailing: Wrap(
        spacing: isMediumScreen ? 6 : 8,
        crossAxisAlignment: WrapCrossAlignment.center,
        children: [
          Container(
            padding: EdgeInsets.symmetric(
              horizontal: isMediumScreen ? 6 : 8,
              vertical: 4,
            ),
            decoration: BoxDecoration(
              color: isActive
                  ? Colors.green.withOpacity(0.15)
                  : Colors.red.withOpacity(0.15),
              borderRadius: Borde.radius12,
            ),
            child: Text(
              isActive ? 'Activo' : 'Inactivo',
              style: TextStyle(
                color: isActive ? Colors.green.shade700 : Colors.red.shade700,
                fontWeight: FontWeight.w600,
                fontSize: isMediumScreen ? 12 : 13,
              ),
            ),
          ),
          FilledButton.tonalIcon(
            onPressed: () => _confirmAndToggle(
              patientUid: uid,
              name: name,
              currentActive: isActive,
            ),
            icon: Icon(
              isActive ? Icons.block : Icons.refresh,
              size: isMediumScreen ? 18 : 20,
            ),
            label: Text(
              isActive ? 'Inhabilitar' : 'Reactivar',
              style: TextStyle(fontSize: isMediumScreen ? 13 : 14),
            ),
          ),
        ],
      ),
    );
  }
}