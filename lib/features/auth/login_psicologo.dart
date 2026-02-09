// lib/features/auth/login_psicologo.dart
import 'package:flutter/material.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:login/viewModel/auth_view_model.dart';
import 'package:login/utils/theme.dart' show AppButtons, Styles, TextStyles, Borde;

class LoginPsicologoPage extends StatefulWidget {
  const LoginPsicologoPage({super.key});

  @override
  State<LoginPsicologoPage> createState() => _LoginPsicologoPageState();
}

class _LoginPsicologoPageState extends State<LoginPsicologoPage> {
  final _formKey = GlobalKey<FormState>();
  final _emailCtl = TextEditingController();
  final _passCtl  = TextEditingController();
  final _authVM   = AuthViewModel();

  bool _loading = false;
  bool _obscure = true;

  @override
  void dispose() {
    _emailCtl.dispose();
    _passCtl.dispose();
    super.dispose();
  }

 

  Future<void> _showErrorDialog({
    required String title,
    required String message,
  }) {
    return showDialog<void>(
      context: context,
      barrierDismissible: true,
      builder: (_) => AlertDialog(
        shape: const RoundedRectangleBorder(borderRadius: Borde.radius12),
        title: Row(
          children: [
            const Icon(Icons.error_outline, color: Colors.red),
            const SizedBox(width: 8),
            Expanded(
              child: Text(
                title,
                style: const TextStyle(fontWeight: FontWeight.w600),
              ),
            ),
          ],
        ),
        content: Text(message),
        actions: [
          TextButton(
            onPressed: () => Navigator.of(context).maybePop(),
            child: const Text('Cerrar'),
          ),
        ],
      ),
    );
  }

  // --------- Validaciones ----------
  String? _validateEmail(String? v) {
    if (v == null || v.trim().isEmpty) return 'El correo no puede estar vacío';
    final ok = RegExp(r'^[^@\s]+@[^@\s]+\.[^@\s]+$').hasMatch(v.trim());
    return ok ? null : 'Formato de correo inválido';
  }

  String? _validatePassword(String? v) {
    if (v == null || v.isEmpty) return 'Ingresa tu contraseña';
    if (v.length < 8) return 'Mínimo 8 caracteres';
    return null;
  }

  // --------- Mensajes de error amigables ----------
  String _mapAuthError(FirebaseAuthException e) {
    switch (e.code) {
      case 'wrong-password':
      case 'invalid-credential':
      case 'invalid-login-credentials':
        return 'Correo o contraseña incorrectos.';
      case 'user-not-found':
        return 'No existe una cuenta con ese correo.';
      case 'invalid-email':
        return 'El correo no tiene un formato válido.';
      case 'user-disabled':
        return 'Esta cuenta ha sido deshabilitada.';
      case 'too-many-requests':
        return 'Demasiados intentos. Intenta nuevamente más tarde.';
      case 'network-request-failed':
        return 'Sin conexión a internet. Verifica tu red.';
      default:
        return 'No se pudo iniciar sesión. (${e.code})';
    }
  }

  // --------- Login ----------
  Future<void> _login() async {
    if (!_formKey.currentState!.validate()) return;
    FocusScope.of(context).unfocus();

    setState(() => _loading = true);
    try {
      // 1) Login con FirebaseAuth para capturar código exacto
      await FirebaseAuth.instance.signInWithEmailAndPassword(
        email: _emailCtl.text.trim(),
        password: _passCtl.text.trim(),
      );

      // 2) Asegurar perfil/rol
      await _authVM.ensureUserProfile(assumedRole: 'psych');
      final data = await _authVM.getUserData();
      final role = (data?['role'] as String?)?.trim().toLowerCase();

      if (role != 'psych' && role != 'psychologist') {
        await _authVM.signOut();
        await _showErrorDialog(
          title: 'Acceso denegado',
          message: 'Esta cuenta no es de psicólogo. Usa el acceso de Paciente.',
        );
        return;
      }

      if (!mounted) return;
      Navigator.pushReplacementNamed(context, '/home-psych');
    } on FirebaseAuthException catch (e) {
      await _showErrorDialog(
        title: 'No se pudo iniciar sesión',
        message: _mapAuthError(e),
      );
    } catch (_) {
      await _showErrorDialog(
        title: 'Error inesperado',
        message: 'Ocurrió un error. Intenta otra vez.',
      );
    } finally {
      if (mounted) setState(() => _loading = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: Styles.fondo,
      appBar: AppBar(title: const Text('Iniciar sesión (Psicólogo)')),
      body: Center(
        child: SingleChildScrollView(
          padding: const EdgeInsets.all(24),
          child: ConstrainedBox(
            constraints: const BoxConstraints(maxWidth: 480),
            child: Card(
              child: Padding(
                padding: const EdgeInsets.all(20),
                child: Form(
                  key: _formKey,
                  child: Column(
                    children: [
                      Image.asset('images/iniciarSesionPsicologo.png',
                          width: 160, fit: BoxFit.contain),
                      const SizedBox(height: 16),
                      Text('INICIAR SESIÓN PSICÓLOGO',
                          textAlign: TextAlign.center,
                          style: TextStyles.titulo1),
                      const SizedBox(height: 20),
                      TextFormField(
                        controller: _emailCtl,
                        keyboardType: TextInputType.emailAddress,
                        autofillHints: const [AutofillHints.email],
                        validator: _validateEmail,
                        decoration: const InputDecoration(
                          labelText: 'Correo',
                          prefixIcon: Icon(Icons.email),
                        ),
                      ),
                      const SizedBox(height: 12),
                      TextFormField(
                        controller: _passCtl,
                        obscureText: _obscure,
                        autofillHints: const [AutofillHints.password],
                        validator: _validatePassword,
                        onFieldSubmitted: (_) => _loading ? null : _login(),
                        decoration: InputDecoration(
                          labelText: 'Contraseña',
                          prefixIcon: const Icon(Icons.lock),
                          suffixIcon: IconButton(
                            onPressed: () =>
                                setState(() => _obscure = !_obscure),
                            icon: Icon(
                              _obscure ? Icons.visibility : Icons.visibility_off,
                            ),
                          ),
                        ),
                      ),
                      const SizedBox(height: 22),
                      SizedBox(
                        width: double.infinity,
                        height: 56,
                        child: ElevatedButton(
                          style: AppButtons.psych,
                          onPressed: _loading ? null : _login,
                          child: _loading
                              ? const SizedBox(
                                  width: 22,
                                  height: 22,
                                  child: CircularProgressIndicator(strokeWidth: 2.6),
                                )
                              : const Text('Entrar'),
                        ),
                      ),
                      const SizedBox(height: 12),
                      TextButton(
                        onPressed: _loading
                            ? null
                            : () => Navigator.pushNamed(context, '/register-psych'),
                        child: const Text('¿No tienes cuenta? Regístrate'),
                      ),
                    ],
                  ),
                ),
              ),
            ),
          ),
        ),
      ),
    );
  }
}
