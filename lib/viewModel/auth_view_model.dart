//----------------------------------------------------

import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:firebase_core/firebase_core.dart';
import 'package:firebase_messaging/firebase_messaging.dart';

class TermsState {
  final bool accepted;
  final String? version;
  const TermsState({required this.accepted, this.version});
}

class AuthViewModel {
  final FirebaseAuth _auth = FirebaseAuth.instance;
  final FirebaseFirestore _db = FirebaseFirestore.instance;

  // =========================
  // AUTH & PERFIL
  // =========================
  Stream<User?> authState$() => _auth.authStateChanges();

  /// Emite el perfil del usuario actual (normaliza campos faltantes)
  Stream<Map<String, dynamic>?> userProfile$() async* {
    await for (final u in _auth.authStateChanges()) {
      if (u == null) {
        yield null;
      } else {
        yield* _db.collection('users').doc(u.uid).snapshots().map((snap) {
          if (!snap.exists) {
            return {
              'uid': u.uid,
              'email': u.email,
              'role': null,
              'firstLogin': true,
              'onboardingDone': false,
              'forcePasswordChange': false,
              'termsAccepted': false,
              'termsVersion': null,
            };
          }
          final d = snap.data()!;
          final role = (d['role'] as String?)?.trim();
          final firstLogin = (d['firstLogin'] as bool?) ?? false;
          final onboardingDone = (d['onboardingDone'] as bool?) ?? !firstLogin;
          return {
            ...d,
            'role': role,
            'firstLogin': firstLogin,
            'onboardingDone': onboardingDone,
            'termsAccepted': (d['termsAccepted'] as bool?) ?? false,
            'termsVersion': d['termsVersion'],
            'forcePasswordChange': (d['forcePasswordChange'] as bool?) ?? false,
          };
        });
      }
    }
  }

  Future<String> createUserAccountWithEmailAndPassword(
    String name,
    String userEmail,
    String userPassword,
  ) async {
    try {
      // Crear usuario en Firebase Authentication
      final cred = await FirebaseAuth.instance.createUserWithEmailAndPassword(
        email: userEmail.trim(),
        password: userPassword,
      );

      final uid = cred.user!.uid;

      // Guardar datos en Firestore
      await storeUserData(
        uid: uid,
        name: name.trim(),
        userEmail: userEmail.trim(),
      );

      return "Registro y guardado exitoso";
    } on FirebaseAuthException catch (e) {
      // Mapear mensajes de error más amigables si quieres
      return e.message ?? "Error de autenticación.";
    } catch (e) {
      return "Error interno: $e";
    }
  }

  Future<void> storeUserData({
    required String uid,
    required String name,
    required String userEmail,
  }) async {
    print("Guardando usuario: $name con correo: $userEmail");

    final userData = {
      "name": name,
      "email": userEmail,
      "createdAt": FieldValue.serverTimestamp(), // mejor que DateTime.now()
    };

    try {
      await FirebaseFirestore.instance
          .collection("users")
          .doc(uid)
          .set(userData, SetOptions(merge: true));

      print("Datos guardados correctamente en Firestore");
    } catch (e) {
      print("Error al guardar en Firestore: $e");
    }
  }
  Future<Map<String, dynamic>?> getUserData() async {
    final uid = _auth.currentUser?.uid;
    if (uid == null) return null;
    final doc = await _db.collection('users').doc(uid).get();
    return doc.data();
  }

  /// 'psych' | 'patient' | null (soporta 'psychologist' como 'psych')
  Future<String?> getUserRole() async {
    final data = await getUserData();
    final r = (data?['role'] as String?)?.trim().toLowerCase();
    if (r == 'psychologist') return 'psych';
    if (r == 'psych' || r == 'patient') return r;
    return null;
  }

  // =========================
  // LOGIN / REGISTER / LOGOUT
  // =========================
  Future<String> registerPsychologist({
    required String name,
    required String email,
    required String password,
  }) async {
    try {
      final cred = await _auth.createUserWithEmailAndPassword(
        email: email.trim(),
        password: password.trim(),
      );
      final uid = cred.user!.uid;

      await _db.collection('users').doc(uid).set({
        'uid': uid,
        'name': name.trim(),
        'email': email.trim(),
        'role': 'psych',
        'firstLogin': false,
        'onboardingDone': true,
        'forcePasswordChange': false,
        'createdAt': FieldValue.serverTimestamp(),
        'termsAccepted': false,
        'termsVersion': null,
      });

      return 'Psicólogo registrado correctamente';
    } on FirebaseAuthException catch (e) {
      return e.message ?? 'Error al registrar psicólogo';
    }
  }

  /// Login que asegura crear perfil mínimo si no existe (NO pisa role si ya existe)
  Future<String> loginWithEmailAndPassword(String email, String password) async {

    
    try {
      await _auth.signInWithEmailAndPassword(
        email: email.trim(),
        password: password.trim(),
      );

      final user = _auth.currentUser;
      if (user != null) {
        final ref = _db.collection('users').doc(user.uid);
        final snap = await ref.get();

        print('[LOGIN] exists=${snap.exists} data=${snap.data()}');

        if (!snap.exists) {
          await ref.set({
            
            'uid': user.uid,
            'email': user.email,
            'role': 'patient',
            'createdAt': FieldValue.serverTimestamp(),
            'firstLogin': true,
            'onboardingDone': false,
            'forcePasswordChange': false,
            'termsAccepted': false,
            'termsVersion': null,
            
          });
          print('[LOGIN] created minimal profile');
        } else {
          final d = snap.data()!;
          final toMerge = <String, dynamic>{};
          if (!d.containsKey('firstLogin')) toMerge['firstLogin'] = false;
          if (!d.containsKey('onboardingDone')) toMerge['onboardingDone'] = true;
          if (!d.containsKey('forcePasswordChange')) toMerge['forcePasswordChange'] = false;
          if (!d.containsKey('termsAccepted')) toMerge['termsAccepted'] = false;
          if (!d.containsKey('termsVersion')) toMerge['termsVersion'] = null;
          print('[LOGIN] toMerge=$toMerge');
          if (toMerge.isNotEmpty) await ref.set(toMerge, SetOptions(merge: true));
          print('[LOGIN] after merge -> ${(await ref.get()).data()}');
        }
      }

      return "Login Successful";
    } on FirebaseAuthException catch (e) {
      return e.message ?? "Error de autenticación.";
    }
  }

// Sustituye esta parte dentro de class AuthViewModel

Future<void> signOut() async {
  try {
    // 🔹 Si usas Firebase Cloud Messaging, desuscribe de los topics aquí:
    try {
      await FirebaseMessaging.instance.unsubscribeFromTopic('patients');
      await FirebaseMessaging.instance.unsubscribeFromTopic('psychologists');
    } catch (_) {
      // Ignoramos errores si el dispositivo no estaba suscrito
    }

    // 🔹 Cierra la sesión actual de Firebase
    await _auth.signOut();

    print('[LOGOUT] Sesión cerrada correctamente y topics limpiados.');
  } catch (e) {
    print('[LOGOUT ERROR] $e');
    rethrow;
  }
}

  Future<String> sendPasswordReset(String email) async {
    try {
      await _auth.sendPasswordResetEmail(email: email.trim());
      return 'Hemos enviado un correo para restablecer tu contraseña.';
    } on FirebaseAuthException catch (e) {
      return e.message ?? 'No se pudo enviar el correo de restablecimiento.';
    }
  }

  Future<String> updatePassword(String newPassword) async {
    try {
      await _auth.currentUser?.updatePassword(newPassword.trim());
      return 'Contraseña actualizada.';
    } on FirebaseAuthException catch (e) {
      return e.message ?? 'Error al actualizar la contraseña.';
    }
  }

  /// Quita el flag de "cambiar contraseña" tras completar la pantalla 1 sola vez.
  Future<void> clearForcePasswordChange() async {
    final uid = _auth.currentUser?.uid;
    if (uid == null) return;
    await _db.collection('users').doc(uid).set(
      {'forcePasswordChange': false},
      SetOptions(merge: true),
    );
  }

  /// Crear paciente SIN cambiar la sesión del psicólogo (app secundaria)
  Future<String> createPatientSafe({
    required String name,
    required String email,
    required String password,
    required String createdBy, // uid del psicólogo
  }) async {
    final primary = Firebase.app();
    final secondary = await Firebase.initializeApp(
      name: 'secondary',
      options: primary.options,
    );

    try {
      final secondaryAuth = FirebaseAuth.instanceFor(app: secondary);

      final cred = await secondaryAuth.createUserWithEmailAndPassword(
        email: email.trim(),
        password: password.trim(),
      );
      final uid = cred.user!.uid;

      await _db.collection("users").doc(uid).set({
        "uid": uid,
        "name": name.trim(),
        "email": email.trim(),
        "role": "patient",
        "firstLogin": true,
        "onboardingDone": false,
        "forcePasswordChange": false, // <- mantener en false para evitar loops
        "createdBy": createdBy,
        "termsAccepted": false,
        "termsVersion": null,
        "createdAt": FieldValue.serverTimestamp(),
      });

      return 'Paciente creado correctamente';
    } on FirebaseAuthException catch (e) {
      return e.message ?? 'Error al crear paciente';
    } finally {
      await secondary.delete();
    }
  }

  /// Onboarding completado (llámalo al finalizar)
  Future<void> markOnboardingDone() async {
    final uid = _auth.currentUser?.uid;
    if (uid == null) return;
    await _db.collection('users').doc(uid).set(
      {'firstLogin': false, 'onboardingDone': true},
      SetOptions(merge: true),
    );
  }

  // =========================
  // TÉRMINOS Y CONDICIONES
  // =========================

  Future<void> acceptTerms({required String version}) async {
    final uid = _auth.currentUser?.uid;
    if (uid == null) return;

    await _db.collection('users').doc(uid).set({
      'termsAccepted': true,
      'termsVersion': version,
      'termsAt': FieldValue.serverTimestamp(),
    }, SetOptions(merge: true));
  }

  // =========================
  // UTILIDADES
  // =========================
  String? get currentUid => _auth.currentUser?.uid;

  Future<bool> isPsychologist() async => (await getUserRole()) == 'psych';
  Future<bool> isPatient() async => (await getUserRole()) == 'patient';

  Future<Map<String, dynamic>> getSessionFlags() async {
    final uid = _auth.currentUser?.uid;
    if (uid == null) {
      return {
        'isLoggedIn': false,
        'role': null,
        'forcePasswordChange': false,
        'termsAccepted': false,
        'onboardingDone': false,
      };
    }
    final doc = await _db.collection('users').doc(uid).get();
    final d = doc.data() ?? {};
    final firstLogin = (d['firstLogin'] as bool?) ?? false;
    final onboardingDone = (d['onboardingDone'] as bool?) ?? !firstLogin;
    return {
      'isLoggedIn': true,
      'role': (d['role'] as String?)?.trim(),
      'forcePasswordChange': (d['forcePasswordChange'] ?? false) as bool,
      'termsAccepted': (d['termsAccepted'] ?? false) as bool,
      'onboardingDone': onboardingDone,
    };
  }

  Future<void> ensureUserProfile({required String assumedRole}) async {
    final user = _auth.currentUser;
    if (user == null) return;

    final uid = user.uid;
    final ref = _db.collection('users').doc(uid);
    final snap = await ref.get();

    if (!snap.exists) {
      await ref.set({
        'uid': uid,
        'email': user.email ?? '',
        'name': user.displayName ?? '',
        'role': assumedRole,
        'firstLogin': assumedRole == 'patient',
        'onboardingDone': assumedRole == 'patient' ? false : true,
        'forcePasswordChange': false,
        'createdAt': FieldValue.serverTimestamp(),
        'termsAccepted': false,
        'termsVersion': null,
      });
      return;
    }

    final data = snap.data()!;
    final hasRole = (data['role'] as String?)?.trim().isNotEmpty == true;

    final toMerge = <String, dynamic>{};
    if (!hasRole) toMerge['role'] = assumedRole;
    if (!data.containsKey('firstLogin')) {
      toMerge['firstLogin'] = assumedRole == 'patient';
    }
    if (!data.containsKey('onboardingDone')) {
      toMerge['onboardingDone'] = assumedRole == 'patient' ? false : true;
    }
    if (!data.containsKey('forcePasswordChange')) {
      toMerge['forcePasswordChange'] = false;
    }
    if (!data.containsKey('termsAccepted')) {
      toMerge['termsAccepted'] = false;
    }
    if (!data.containsKey('termsVersion')) {
      toMerge['termsVersion'] = null;
    }

    if (toMerge.isNotEmpty) {
      await ref.set(toMerge, SetOptions(merge: true));
    }
  }
}

// ===============================
// EXTENSIONES: reauth + cambio pass
// ===============================
extension AuthExtras on AuthViewModel {
  Future<String?> reauthenticateWithPassword({
    required String email,
    required String currentPassword,
  }) async {
    final user = FirebaseAuth.instance.currentUser;
    if (user == null) return 'No hay sesión activa.';
    try {
      final cred = EmailAuthProvider.credential(
        email: email.trim(),
        password: currentPassword.trim(),
      );
      await user.reauthenticateWithCredential(cred);
      return null; // ok
    } on FirebaseAuthException catch (e) {
      switch (e.code) {
        case 'wrong-password':
          return 'La contraseña actual no es correcta.';
        case 'user-mismatch':
        case 'user-not-found':
          return 'No se pudo validar la sesión actual.';
        case 'too-many-requests':
          return 'Demasiados intentos. Intenta más tarde.';
        default:
          return e.message ?? 'Error al reautenticar.';
      }
    }
  }

  Future<String> changePasswordWithReauth({
    required String email,
    required String currentPassword,
    required String newPassword,
  }) async {
    final user = FirebaseAuth.instance.currentUser;
    if (user == null) return 'No hay sesión activa.';

    if (newPassword.trim().length < 8) {
      return 'La nueva contraseña debe tener al menos 8 caracteres.';
    }

    final reauthErr = await reauthenticateWithPassword(
      email: email,
      currentPassword: currentPassword,
    );
    if (reauthErr != null) return reauthErr;

    try {
      await user.updatePassword(newPassword.trim());
      return 'Contraseña actualizada.';
    } on FirebaseAuthException catch (e) {
      switch (e.code) {
        case 'weak-password':
          return 'Contraseña muy débil (mínimo 8 caracteres).';
        case 'requires-recent-login':
          return 'Vuelve a iniciar sesión e inténtalo otra vez.';
        default:
          return e.message ?? 'Error al actualizar la contraseña.';
      }
    }
  }
}









/*

// lib/viewModel/auth_view_model.dart
import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:firebase_auth/firebase_auth.dart';
// NO metas material.dart aquí
import 'package:firebase_core/firebase_core.dart';

class TermsState {
  final bool accepted;
  final String? version;
  const TermsState({required this.accepted, this.version});
}

class AuthViewModel {
  final FirebaseAuth _auth = FirebaseAuth.instance;
  final FirebaseFirestore _db = FirebaseFirestore.instance;

  // ---------- AUTH STATE ----------
  Stream<User?> authState$() => _auth.authStateChanges();

  Future<Map<String, dynamic>?> getUserData() async {
    final uid = _auth.currentUser?.uid;
    if (uid == null) return null;
    final doc = await _db.collection('users').doc(uid).get();
    return doc.data();
  }

  Future<String?> getUserRole() async {
    final data = await getUserData();
    final r = (data?['role'] as String?)?.trim().toLowerCase();
    if (r == 'psychologist') return 'psych';
    if (r == 'psych' || r == 'patient') return r;
    return null;
  }

  // ---------- LOGIN ----------
  Future<String> loginWithEmailAndPassword(String email, String password) async {
    try {
      await _auth.signInWithEmailAndPassword(
        email: email.trim(),
        password: password.trim(),
      );

      final user = _auth.currentUser;
      if (user != null) {
        final ref = _db.collection('users').doc(user.uid);
        final snap = await ref.get();

        if (!snap.exists) {
          await ref.set({
            'uid': user.uid,
            'email': user.email,
            'role': 'patient',
            'createdAt': FieldValue.serverTimestamp(),
            'firstLogin': true,
            'onboardingDone': false,
            'forcePasswordChange': false,
            'termsAccepted': false,
            'termsVersion': null,
          });
        } else {
          final d = snap.data()!;
          final toMerge = <String, dynamic>{};
          if (!d.containsKey('firstLogin')) toMerge['firstLogin'] = false;
          if (!d.containsKey('onboardingDone')) toMerge['onboardingDone'] = true;
          if (!d.containsKey('forcePasswordChange')) toMerge['forcePasswordChange'] = false;
          if (!d.containsKey('termsAccepted')) toMerge['termsAccepted'] = false;
          if (!d.containsKey('termsVersion')) toMerge['termsVersion'] = null;
          if (toMerge.isNotEmpty) await ref.set(toMerge, SetOptions(merge: true));
        }
      }

      return "Login Successful";
    } on FirebaseAuthException catch (e) {
      return e.message ?? "Error de autenticación.";
    }
  }

  // ---------- LOGOUT LIMPIO (sin UI) ----------
  /// Desuscribe de topics (si quieres hacerlo aquí) y cierra sesión.
  Future<void> signOutAndCleanup({
    bool unsubscribePatients = true,
    bool unsubscribePsychologists = true,
  }) async {
    // Si quieres desuscribir aquí, descomenta y añade firebase_messaging:
    // import 'package:firebase_messaging/firebase_messaging.dart';
    // if (unsubscribePatients) {
    //   await FirebaseMessaging.instance.unsubscribeFromTopic('patients');
    // }
    // if (unsubscribePsychologists) {
    //   await FirebaseMessaging.instance.unsubscribeFromTopic('psychologists');
    // }
    await _auth.signOut();
  }
  // dentro de class AuthViewModel
Future<void> signOut() async {
  await FirebaseAuth.instance.signOut();
}

  // ---------- UTILIDADES ----------
  String? get currentUid => _auth.currentUser?.uid;

  Future<bool> isPsychologist() async => (await getUserRole()) == 'psych';
  Future<bool> isPatient() async => (await getUserRole()) == 'patient';

  Future<void> ensureUserProfile({required String assumedRole}) async {
    final user = _auth.currentUser;
    if (user == null) return;

    final uid = user.uid;
    final ref = _db.collection('users').doc(uid);
    final snap = await ref.get();

    if (!snap.exists) {
      await ref.set({
        'uid': uid,
        'email': user.email ?? '',
        'name': user.displayName ?? '',
        'role': assumedRole,
        'firstLogin': assumedRole == 'patient',
        'onboardingDone': assumedRole == 'patient' ? false : true,
        'forcePasswordChange': false,
        'createdAt': FieldValue.serverTimestamp(),
        'termsAccepted': false,
        'termsVersion': null,
      });
      return;
    }

    final data = snap.data()!;
    final toMerge = <String, dynamic>{};
    if (!data.containsKey('role') || (data['role'] as String?)?.trim().isEmpty == true) {
      toMerge['role'] = assumedRole;
    }
    if (!data.containsKey('firstLogin')) {
      toMerge['firstLogin'] = assumedRole == 'patient';
    }
    if (!data.containsKey('onboardingDone')) {
      toMerge['onboardingDone'] = assumedRole == 'patient' ? false : true;
    }
    if (!data.containsKey('forcePasswordChange')) {
      toMerge['forcePasswordChange'] = false;
    }
    if (!data.containsKey('termsAccepted')) {
      toMerge['termsAccepted'] = false;
    }
    if (!data.containsKey('termsVersion')) {
      toMerge['termsVersion'] = null;
    }
    if (toMerge.isNotEmpty) {
      await ref.set(toMerge, SetOptions(merge: true));
    }
  }
}*/
