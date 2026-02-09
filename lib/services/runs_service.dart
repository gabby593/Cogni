// lib/services/runs_service.dart
/*import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:firebase_auth/firebase_auth.dart';

class RunsService {
  final _db = FirebaseFirestore.instance;
  final _auth = FirebaseAuth.instance;

  /// Guarda una ejecución (respuesta de un módulo/EMA)
  Future<void> addRun({
    required int moduleId,         // 1..6
    required String type,          // "module" | "ema"
    required Map<String, dynamic> payload, // los campos del formulario
  }) async {
    final uid = _auth.currentUser?.uid;
    if (uid == null) throw Exception('No autenticado');

    final col = _db.collection('users').doc(uid).collection('runs');
    await col.add({
      'moduleId': moduleId,
      'type': type,
      'payload': payload,
      'createdBy': uid,
      'createdAt': FieldValue.serverTimestamp(),
    });
  }
}*/

// lib/services/runs_service.dart
import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:firebase_auth/firebase_auth.dart';

class RunsService {
  final _db = FirebaseFirestore.instance;
  final _auth = FirebaseAuth.instance;

  /// /users/{uid}/runs
  CollectionReference<Map<String, dynamic>> _runsCol(String uid) {
    return _db.collection('users').doc(uid).collection('runs');
  }

  /// Crea un run con los valores contestados en un módulo
  Future<void> createRun({
    required String uid,
    required int moduleId,
    required Map<String, dynamic> answers,
  }) async {
    final now = FieldValue.serverTimestamp();
    await _runsCol(uid).add({
      'moduleId': moduleId,
      'answers': answers,
      'createdAt': now,
      'updatedAt': now,
      'createdBy': _auth.currentUser?.uid,
    });
  }

  /// Actualiza un run existente (si prefieres editar)
  Future<void> updateRun({
    required String uid,
    required String runId,
    required Map<String, dynamic> answers,
  }) async {
    await _runsCol(uid).doc(runId).set({
      'answers': answers,
      'updatedAt': FieldValue.serverTimestamp(),
    }, SetOptions(merge: true));
  }

  /// Stream de runs por módulo (para informes)
  Stream<QuerySnapshot<Map<String, dynamic>>> runsByModule$({
    required String uid,
    required int moduleId,
  }) {
    return _runsCol(uid)
        .where('moduleId', isEqualTo: moduleId)
        .orderBy('createdAt', descending: true)
        .snapshots();
  }
}

