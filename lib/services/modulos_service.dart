// lib/services/modules_service.dart
import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:firebase_auth/firebase_auth.dart';

class ModulesService {
  final _db = FirebaseFirestore.instance;
  final _auth = FirebaseAuth.instance;

  /// Colección de módulos de un paciente
  CollectionReference<Map<String, dynamic>> modulesCol(String patientUid) {
    return _db.collection('users').doc(patientUid).collection('modules');
  }

  /// Stream de módulos (docId = "1"..."6"), cada doc: { enabled: bool, title: string... }
  Stream<QuerySnapshot<Map<String, dynamic>>> modules$(String patientUid) {
    return modulesCol(patientUid).orderBy(FieldPath.documentId).snapshots();
  }

  /// Semilla inicial si no hay documentos
  Future<void> seedIfEmpty(String patientUid, List<String> titles) async {
    final col = modulesCol(patientUid);
    final snap = await col.limit(1).get();
    if (snap.docs.isNotEmpty) return;

    final batch = _db.batch();
    for (var i = 1; i <= titles.length; i++) {
      batch.set(col.doc('$i'), {
        'enabled': false,
        'title': titles[i - 1],
        'updatedBy': _auth.currentUser?.uid,
        'updatedAt': FieldValue.serverTimestamp(),
      });
    }
    await batch.commit();
  }

  /// Habilitar/Deshabilitar (USO: psicólogo)
  Future<void> setEnabled({
    required String patientUid,
    required int moduleId,
    required bool enabled,
    required String title,
  }) async {
    final doc = modulesCol(patientUid).doc('$moduleId');
    await doc.set({
      'enabled': enabled,
      'title': title,
      'updatedBy': _auth.currentUser?.uid,
      'updatedAt': FieldValue.serverTimestamp(),
    }, SetOptions(merge: true));
  }
}
