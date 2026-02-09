// lib/features/psicologo/home_psicologo.dart
import 'package:flutter/foundation.dart';
import 'package:flutter/material.dart';

// Firebase (solo si quieres usar el quick test y la verificación de rol)
import 'package:firebase_core/firebase_core.dart';
import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:firebase_auth/firebase_auth.dart';

// 🎨 Tema central
import 'package:login/utils/theme.dart' show Styles, Borde;

// ViewModel para asegurar el perfil
import 'package:login/viewModel/auth_view_model.dart';

/// (Opcional) Utilidad rápida para probar reglas en Firestore
Future<void> quickFirestoreTest() async {
  final app = Firebase.app();
  debugPrint('PROJECT -> ${app.options.projectId}');
  final uidPsic = FirebaseAuth.instance.currentUser?.uid;
  final db = FirebaseFirestore.instance;

  final myDoc = await db.collection('users').doc(uidPsic).get();
  debugPrint('MYDOC exists=${myDoc.exists} data=${myDoc.data()}');

  final dummyId = 'test_${DateTime.now().millisecondsSinceEpoch}';
  final data = {
    'uid': dummyId,
    'name': 'Paciente Prueba',
    'email': 'paciente@test.com',
    'role': 'patient',
    'createdBy': uidPsic,
    'firstLogin': true,
    'createdAt': FieldValue.serverTimestamp(),
  };

  try {
    await db.collection('users').doc(dummyId).set(data);
    debugPrint('TEST WRITE: ALLOW ✅');
  } on FirebaseException catch (e) {
    debugPrint('TEST WRITE: DENY ❌  code=${e.code} message=${e.message}');
  }
}

class HomePsicologoPage extends StatefulWidget {
  const HomePsicologoPage({super.key});

  @override
  State<HomePsicologoPage> createState() => _HomePsicologoPageState();
}

class _HomePsicologoPageState extends State<HomePsicologoPage> {
  final _authVM = AuthViewModel();
  bool _ensured = false;
  String? _roleDebug;

  @override
  void initState() {
    super.initState();
    _ensurePsychRole();
  }

  Future<void> _ensurePsychRole() async {
    // Crea/complete el doc del psicólogo si falta y fija role='psych' si estaba vacío.
    await _authVM.ensureUserProfile(assumedRole: 'psych');

    // DEBUG: lee lo que quedó grabado y muéstralo en consola
    final uid = FirebaseAuth.instance.currentUser?.uid;
    if (uid != null) {
      final snap = await FirebaseFirestore.instance.collection('users').doc(uid).get();
      final role = (snap.data()?['role'] as String?)?.trim();
      if (kDebugMode) {
        print('YO -> uid=$uid role=$role exists=${snap.exists}');
      }
      setState(() {
        _roleDebug = role;
        _ensured = true;
      });
    } else {
      setState(() => _ensured = true);
    }
  }

  Widget _card({
    required IconData icon,
    required String title,
    String? subtitle,
    required VoidCallback onTap,
  }) {
    final t = Theme.of(context);
    return Padding(
      padding: const EdgeInsets.all(8.0),
      child: Card(
        color: t.cardTheme.color ?? Styles.fondocontenedores,
        shape: t.cardTheme.shape ?? const RoundedRectangleBorder(borderRadius: Borde.radius12),
        elevation: t.cardTheme.elevation ?? 0,
        child: ListTile(
          leading: Icon(icon, color: Styles.colorDos, size: 36),
          title: Text(title, style: const TextStyle(fontWeight: FontWeight.w700)),
          subtitle: (subtitle != null) ? Text(subtitle) : null,
          onTap: onTap,
        ),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    // Mientras aseguramos el rol, evita que el usuario pulse la lista (para no chocar con reglas)
    if (!_ensured) {
      return const Scaffold(
        body: Center(child: CircularProgressIndicator()),
      );
    }

    return Scaffold(
      appBar: AppBar(
        title: const Text('Panel del psicólogo'),
        actions: [
          if (kDebugMode && _roleDebug != null)
            Padding(
              padding: const EdgeInsets.only(right: 12),
              child: Center(
                child: Text(
                  'rol: $_roleDebug',
                  style: const TextStyle(fontSize: 12),
                ),
              ),
            ),
          const Padding(
            padding: EdgeInsets.only(right: 12),
            child: Icon(Icons.person, size: 24),
          ),
        ],
      ),
      body: SafeArea(
        child: SingleChildScrollView(
          padding: const EdgeInsets.all(20.0),
          child: Column(
            children: [
              if (kDebugMode) const SizedBox(height: 4),
              const Text('Bienvenido', style: TextStyle(fontSize: 24, fontWeight: FontWeight.w700)),
              const SizedBox(height: 16),

              _card(
                icon: Icons.person_add,
                title: 'Crear paciente',
                subtitle: 'Registrar un nuevo paciente',
                onTap: () => Navigator.pushNamed(context, '/psych-create-patient'),
              ),

              _card(
                icon: Icons.people,
                title: 'Lista de pacientes',
                subtitle: 'Pacientes y acceso a sus módulos',
                onTap: () => Navigator.pushNamed(context, '/psych-patients'),
              ),

              _card(
                icon: Icons.person_off,
                title: 'Dar de baja a un paciente',
                subtitle: 'Inhabilitar sin eliminar',
                onTap: () => Navigator.pushNamed(context, '/psych-deactivate'),
              ),

              _card(
                icon: Icons.stacked_line_chart,
                title: 'Ver informes',
                subtitle: 'Panel con estadísticas por módulo',
                onTap: () => Navigator.pushNamed(context, '/psych-reports-dashboard'),
              ),

              _card(
                icon: Icons.download_rounded,
                title: 'Descargar informes',
                subtitle: 'Generar y compartir PDF por paciente',
                onTap: () => Navigator.pushNamed(context, '/psych-reports-export'),
              ),

              _card(
                icon: Icons.settings,
                title: 'Configuración',
                subtitle: 'Preferencias de la cuenta',
                onTap: () => Navigator.pushNamed(context, '/psych-settings'),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
