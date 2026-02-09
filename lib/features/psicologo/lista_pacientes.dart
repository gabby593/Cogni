// lib/psych/patients_list_page.dart
import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:flutter/material.dart';

class ListaPacientePage extends StatefulWidget {
  const ListaPacientePage({super.key});

  @override
  State<ListaPacientePage> createState() => _ListaPacientePageState();
}

class _ListaPacientePageState extends State<ListaPacientePage> {
  final _searchCtrl = TextEditingController();
  final _listCtrl   = ScrollController(); // <- controlador del scroll
  String _q = '';

  @override
  void dispose() {
    _searchCtrl.dispose();
    _listCtrl.dispose(); // <- importante
    super.dispose();
  }

  Stream<QuerySnapshot<Map<String, dynamic>>> _patientsStream() {
    final uidPsic = FirebaseAuth.instance.currentUser?.uid;
    if (uidPsic == null) {
      return const Stream<QuerySnapshot<Map<String, dynamic>>>.empty();
    }

    return FirebaseFirestore.instance
        .collection('users')
        .where('role', isEqualTo: 'patient')
        .where('createdBy', isEqualTo: uidPsic)
        .orderBy('createdAt', descending: true)
        .snapshots();
  }

  Future<void> _refresh() async {
    // Truco: forzar un rebuild rápido (y si usas cache de Firestore no hace falta más)
    setState(() {});
    await Future.delayed(const Duration(milliseconds: 300));
  }

  @override
  Widget build(BuildContext context) {
    final isDark = Theme.of(context).brightness == Brightness.dark;
    final colorScheme = Theme.of(context).colorScheme;

    return Scaffold(
      appBar: AppBar(
        title: const Text('Pacientes'),
        actions: [
          IconButton(
            tooltip: 'Refrescar',
            onPressed: () => setState(() {}),
            icon: const Icon(Icons.refresh),
          ),
        ],
      ),
      body: Column(
        children: [
          Padding(
            padding: const EdgeInsets.fromLTRB(16, 12, 16, 8),
            child: TextField(
              controller: _searchCtrl,
              decoration: InputDecoration(
                hintText: 'Buscar por nombre o email…',
                prefixIcon: const Icon(Icons.search),
                isDense: true,
                contentPadding:
                    const EdgeInsets.symmetric(horizontal: 12, vertical: 10),
                border:
                    OutlineInputBorder(borderRadius: BorderRadius.circular(12)),
              ),
              onChanged: (v) => setState(() => _q = v.trim().toLowerCase()),
            ),
          ),
          Expanded(
            child: StreamBuilder<QuerySnapshot<Map<String, dynamic>>>(
              stream: _patientsStream(),
              builder: (context, snap) {
                if (snap.connectionState == ConnectionState.waiting) {
                  return const Center(child: CircularProgressIndicator());
                }
                if (snap.hasError) {
                  return Center(
                    child: Padding(
                      padding: const EdgeInsets.all(24),
                      child: Text(
                        'Error cargando pacientes:\n${snap.error}',
                        textAlign: TextAlign.center,
                        style: TextStyle(color: colorScheme.error),
                      ),
                    ),
                  );
                }

                final docs = snap.data?.docs ?? [];
                final filtered = docs.where((d) {
                  final data = d.data();
                  final name =
                      (data['name'] ?? '').toString().toLowerCase();
                  final email =
                      (data['email'] ?? '').toString().toLowerCase();
                  if (_q.isEmpty) return true;
                  return name.contains(_q) || email.contains(_q);
                }).toList();

                if (filtered.isEmpty) {
                  return Center(
                    child: Padding(
                      padding: const EdgeInsets.all(24),
                      child: Text(
                        _q.isEmpty
                            ? 'Aún no has registrado pacientes.'
                            : 'Sin resultados para "$_q".',
                        textAlign: TextAlign.center,
                        style: TextStyle(
                          color: colorScheme.onSurface.withOpacity(0.6),
                        ),
                      ),
                    ),
                  );
                }

                // ✅ Scrollbar visible + pull-to-refresh
                return Scrollbar(
                  controller: _listCtrl,
                  thumbVisibility: true,              // <- muestra el “thumb”
                  interactive: true,
                  child: RefreshIndicator(
                    onRefresh: _refresh,
                    child: ListView.separated(
                      controller: _listCtrl,         // <- conecta el controller
                      physics: const AlwaysScrollableScrollPhysics(),
                      padding: const EdgeInsets.fromLTRB(16, 8, 16, 24),
                      itemCount: filtered.length,
                      separatorBuilder: (_, __) => const SizedBox(height: 10),
                      itemBuilder: (context, i) {
                        final doc = filtered[i];
                        final data = doc.data();
                        final patientUid = (data['uid'] as String?) ?? doc.id;
                        final name = (data['name'] ?? 'Sin nombre').toString();
                        final email = (data['email'] ?? '').toString();
                        final firstLogin = data['firstLogin'] == true;
                        final termsAccepted = data['termsAccepted'] == true;

                        return Card(
                          elevation: isDark ? 0 : 1,
                          shape: RoundedRectangleBorder(
                            borderRadius: BorderRadius.circular(14),
                            side: BorderSide(
                              color: isDark
                                  ? Colors.grey.shade700
                                  : Colors.grey.shade200,
                            ),
                          ),
                          child: Padding(
                            padding:
                                const EdgeInsets.fromLTRB(14, 12, 14, 8),
                            child: Column(
                              crossAxisAlignment: CrossAxisAlignment.start,
                              children: [
                                Row(
                                  crossAxisAlignment:
                                      CrossAxisAlignment.center,
                                  children: [
                                    CircleAvatar(
                                      radius: 20,
                                      backgroundColor: colorScheme.primary
                                          .withOpacity(.15),
                                      child: Icon(
                                        Icons.person,
                                        color: colorScheme.primary,
                                      ),
                                    ),
                                    const SizedBox(width: 12),
                                    Expanded(
                                      child: Column(
                                        crossAxisAlignment:
                                            CrossAxisAlignment.start,
                                        children: [
                                          Text(
                                            name,
                                            style: TextStyle(
                                              fontWeight: FontWeight.w700,
                                              fontSize: 16,
                                              color: colorScheme.onSurface,
                                            ),
                                          ),
                                          if (email.isNotEmpty)
                                            Text(
                                              email,
                                              style: TextStyle(
                                                color: colorScheme.onSurface
                                                    .withOpacity(0.7),
                                                fontSize: 13,
                                              ),
                                            ),
                                        ],
                                      ),
                                    ),
                                  ],
                                ),
                                const SizedBox(height: 8),
                                Wrap(
                                  spacing: 6,
                                  runSpacing: -6,
                                  children: [
                                    Chip(
                                      label: Text(
                                        firstLogin
                                            ? 'Primer inicio pendiente'
                                            : 'Bienvenida ok',
                                        style: TextStyle(
                                          fontSize: 12,
                                          color: firstLogin
                                              ? (isDark
                                                  ? Colors.orange.shade200
                                                  : Colors.orange.shade900)
                                              : (isDark
                                                  ? Colors.green.shade200
                                                  : Colors.green.shade900),
                                        ),
                                      ),
                                      backgroundColor: firstLogin
                                          ? (isDark
                                              ? Colors.orange.shade900
                                                  .withOpacity(0.3)
                                              : Colors.orange.shade50)
                                          : (isDark
                                              ? Colors.green.shade900
                                                  .withOpacity(0.3)
                                              : Colors.green.shade50),
                                      side: BorderSide(
                                        color: firstLogin
                                            ? (isDark
                                                ? Colors.orange.shade700
                                                : Colors.orange.shade200)
                                            : (isDark
                                                ? Colors.green.shade700
                                                : Colors.green.shade200),
                                      ),
                                      visualDensity:
                                          VisualDensity.compact,
                                      padding: EdgeInsets.zero,
                                    ),
                                    Chip(
                                      label: Text(
                                        termsAccepted
                                            ? 'Términos aceptados'
                                            : 'Términos pendientes',
                                        style: TextStyle(
                                          fontSize: 12,
                                          color: termsAccepted
                                              ? (isDark
                                                  ? Colors.blue.shade200
                                                  : Colors.blue.shade900)
                                              : colorScheme.onSurface
                                                  .withOpacity(0.7),
                                        ),
                                      ),
                                      backgroundColor: termsAccepted
                                          ? (isDark
                                              ? Colors.blue.shade900
                                                  .withOpacity(0.3)
                                              : Colors.blue.shade50)
                                          : colorScheme.surface,
                                      side: BorderSide(
                                        color: termsAccepted
                                            ? (isDark
                                                ? Colors.blue.shade700
                                                : Colors.blue.shade200)
                                            : (isDark
                                                ? Colors.grey.shade600
                                                : Colors.grey.shade300),
                                      ),
                                      visualDensity:
                                          VisualDensity.compact,
                                      padding: EdgeInsets.zero,
                                    ),
                                  ],
                                ),
                                const SizedBox(height: 10),
                                Divider(
                                  height: 1,
                                  color: colorScheme.onSurface
                                      .withOpacity(0.1),
                                ),
                                ButtonBar(
                                  alignment:
                                      MainAxisAlignment.spaceBetween,
                                  buttonPadding:
                                      const EdgeInsets.symmetric(
                                          horizontal: 8),
                                  children: [
                                    TextButton.icon(
                                      icon: const Icon(Icons.apps),
                                      label: const Text('Ver módulos'),
                                      onPressed: () {
                                        Navigator.pushNamed(
                                          context,
                                          '/psych/patient-modules',
                                          arguments: {
                                            'uid': patientUid,
                                            'name': name
                                          },
                                        );
                                      },
                                    ),
                                    TextButton.icon(
                                      icon: const Icon(
                                          Icons.description_outlined),
                                      label: const Text('Ver informe'),
                                      onPressed: () {
                                        Navigator.pushNamed(
                                          context,
                                          '/psych-reports-dashboard',
                                          arguments: {'uid': patientUid},
                                        );
                                      },
                                    ),
                                  ],
                                ),
                              ],
                            ),
                          ),
                        );
                      },
                    ),
                  ),
                );
              },
            ),
          ),
        ],
      ),

      // Botón para volver al inicio de la lista (opcional)
      floatingActionButton: FloatingActionButton(
        tooltip: 'Subir',
        onPressed: () => _listCtrl.animateTo(
          0,
          duration: const Duration(milliseconds: 350),
          curve: Curves.easeOut,
        ),
        child: const Icon(Icons.arrow_upward),
      ),
    );
  }
}
