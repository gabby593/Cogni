import 'package:firebase_auth/firebase_auth.dart';
import 'package:firebase_messaging/firebase_messaging.dart';
import 'package:flutter/material.dart';

import 'package:login/utils/theme.dart';
import 'package:login/viewModel/auth_view_model.dart';

class LoginPatientPage extends StatefulWidget {
  const LoginPatientPage({super.key});

  @override
  State<LoginPatientPage> createState() => _LoginPatientPageState();
}

class _LoginPatientPageState extends State<LoginPatientPage> {
  final _formKey = GlobalKey<FormState>();
  final _emailCtl = TextEditingController();
  final _passCtl = TextEditingController();
  final _authVM = AuthViewModel();

  bool _isLoading = false;
  bool _obscure = true;

  @override
  void dispose() {
    _emailCtl.dispose();
    _passCtl.dispose();
    super.dispose();
  }

  // ----------------- Diálogos -----------------
  Future<void> _showInfoDialog({
    required String title,
    required String message,
  }) {
    return showDialog<void>(
      context: context,
      barrierDismissible: true,
      builder: (_) => AlertDialog(
        shape: RoundedRectangleBorder(borderRadius: Borde.radius12),
        title: Row(
          children: [
            const Icon(Icons.info_outline, color: Colors.blue),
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
            child: const Text('OK'),
          ),
        ],
      ),
    );
  }

  Future<void> _showErrorDialog({
    required String title,
    required String message,
  }) {
    return showDialog<void>(
      context: context,
      barrierDismissible: true,
      builder: (_) => AlertDialog(
        shape: RoundedRectangleBorder(borderRadius: Borde.radius12),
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

  // ----------------- Validaciones / errores -----------------
  String? _validateEmail(String? v) {
    if (v == null || v.trim().isEmpty) return 'El correo no puede estar vacío';
    final email = v.trim();
    final ok = RegExp(r'^[^@\s]+@[^@\s]+\.[^@\s]+$').hasMatch(email);
    if (!ok) return 'Correo no válido';
    return null;
  }

  String? _validatePassword(String? v) {
    if (v == null || v.isEmpty) return 'La contraseña no puede estar vacía';
    if (v.length < 8) return 'Mínimo 8 caracteres';
    return null;
  }

  String _mapAuthError(FirebaseAuthException e) {
    switch (e.code) {
      case 'wrong-password':
      case 'invalid-credential':
      case 'invalid-login-credentials':
        return 'Correo o contraseña incorrectos.';
      case 'invalid-email':
        return 'El formato del correo no es válido.';
      case 'user-disabled':
        return 'Esta cuenta ha sido deshabilitada.';
      case 'user-not-found':
        return 'No existe una cuenta con ese correo.';
      case 'too-many-requests':
        return 'Demasiados intentos. Intenta más tarde.';
      case 'network-request-failed':
        return 'Sin conexión a internet. Verifica tu red.';
      default:
        return e.message ?? 'Ha ocurrido un error desconocido.';
    }
  }

  // ----------------- Login -----------------
  Future<void> _onLoginPressed() async {
    FocusScope.of(context).unfocus();
    if (!_formKey.currentState!.validate()) return;

    setState(() => _isLoading = true);
    try {
      // 1) Login directo con FirebaseAuth
      await FirebaseAuth.instance.signInWithEmailAndPassword(
        email: _emailCtl.text.trim(),
        password: _passCtl.text.trim(),
      );

      // 2) Asegurar perfil mínimo como paciente (si falta)
      await _authVM.ensureUserProfile(assumedRole: 'patient');

      // 3) Verificar que NO sea psicólogo
      final data = await _authVM.getUserData();
      final role = (data?['role'] as String?)?.trim().toLowerCase();
      
      if (role == 'psych' || role == 'psychologist') {
        await _authVM.signOut();
        if (!mounted) return;
        await _showErrorDialog(
          title: 'Acceso denegado',
          message: 'Este correo pertenece a un psicólogo. '
              'Usa el acceso para Psicólogos o verifica tus credenciales.',
        );
        return;
      }

      // 4) Suscribir al topic "patients" (FCM)
      await FirebaseMessaging.instance.subscribeToTopic('patients');
      print('[FCM] Suscrito a topic patients');

      // 5) Navegar
      if (!mounted) return;
      Navigator.pushNamedAndRemoveUntil(context, '/splash', (_) => false);

    } on FirebaseAuthException catch (e) {
      final msg = _mapAuthError(e);
      if (!mounted) return;
      await _showErrorDialog(
        title: 'No se pudo iniciar sesión', 
        message: msg,
      );
    } catch (e) {
      if (!mounted) return;
      await _showErrorDialog(
        title: 'Error inesperado',
        message: 'Ocurrió un problema. Inténtalo de nuevo.',
      );
    } finally {
      if (mounted) setState(() => _isLoading = false);
    }
  }

  // ----------------- UI -----------------
  @override
  Widget build(BuildContext context) {
    final size = MediaQuery.of(context).size;
    final bottomInset = MediaQuery.of(context).viewInsets.bottom;
    
    // Responsive: ajustar padding y tamaños según ancho de pantalla
    final isSmallScreen = size.width < 360;
    final isMediumScreen = size.width < 600;
    
    final horizontalPadding = isSmallScreen ? 16.0 : (isMediumScreen ? 24.0 : 30.0);
    final imageSize = isSmallScreen ? 100.0 : (isMediumScreen ? 130.0 : 150.0);
    final buttonHeight = isSmallScreen ? 50.0 : 56.0;
    final formPadding = isSmallScreen ? 12.0 : 20.0;
    
    // Limitar ancho máximo en pantallas grandes
    final maxWidth = size.width > 600 ? 500.0 : double.infinity;

    return Scaffold(
      backgroundColor: Theme.of(context).scaffoldBackgroundColor,
      resizeToAvoidBottomInset: true,
      body: SafeArea(
        child: LayoutBuilder(
          builder: (context, ctr) {
            return SingleChildScrollView(
              padding: EdgeInsets.only(bottom: bottomInset),
              child: ConstrainedBox(
                constraints: BoxConstraints(minHeight: ctr.maxHeight),
                child: IntrinsicHeight(
                  child: Center(
                    child: Container(
                      constraints: BoxConstraints(maxWidth: maxWidth),
                      padding: EdgeInsets.all(horizontalPadding),
                      child: Column(
                        children: [
                          SizedBox(height: isSmallScreen ? 20 : 40),

                          // ====== CONTENEDOR 1: Formulario Paciente ======
                          Container(
                            width: double.infinity,
                            decoration: BoxDecoration(
                              color: Theme.of(context).cardColor,
                              border: Border.all(
                                color: Theme.of(context)
                                    .dividerColor
                                    .withOpacity(0.4),
                                width: 1,
                              ),
                              borderRadius: Borde.radius12,
                            ),
                            child: Column(
                              crossAxisAlignment: CrossAxisAlignment.center,
                              children: [
                                SizedBox(height: isSmallScreen ? 16 : 20),
                                Image.asset(
                                  'images/iniciarSesionPaciente.png',
                                  width: imageSize,
                                ),
                                SizedBox(height: isSmallScreen ? 12 : 20),
                                Padding(
                                  padding: EdgeInsets.symmetric(
                                    horizontal: formPadding,
                                  ),
                                  child: Text(
                                    'INICIAR SESIÓN PACIENTE',
                                    textAlign: TextAlign.center,
                                    style: TextStyles.titulo1.copyWith(
                                      fontSize: isSmallScreen ? 18 : null,
                                    ),
                                  ),
                                ),
                                SizedBox(height: isSmallScreen ? 24 : 40),

                                Form(
                                  key: _formKey,
                                  child: Column(
                                    children: [
                                      // Email
                                      Padding(
                                        padding: EdgeInsets.symmetric(
                                          horizontal: formPadding,
                                        ),
                                        child: TextFormField(
                                          controller: _emailCtl,
                                          keyboardType:
                                              TextInputType.emailAddress,
                                          autofillHints: const [
                                            AutofillHints.username,
                                            AutofillHints.email,
                                          ],
                                          validator: _validateEmail,
                                          decoration: const InputDecoration(
                                            labelText: 'Correo electrónico',
                                            hintText: 'Ingresa tu correo',
                                            prefixIcon: Icon(Icons.email),
                                          ),
                                        ),
                                      ),
                                      SizedBox(height: isSmallScreen ? 12 : 15),

                                      // Password
                                      Padding(
                                        padding: EdgeInsets.symmetric(
                                          horizontal: formPadding,
                                        ),
                                        child: TextFormField(
                                          controller: _passCtl,
                                          obscureText: _obscure,
                                          autofillHints: const [
                                            AutofillHints.password,
                                          ],
                                          validator: _validatePassword,
                                          decoration: InputDecoration(
                                            labelText: 'Contraseña',
                                            hintText: 'Ingresa tu contraseña',
                                            prefixIcon: const Icon(Icons.lock),
                                            suffixIcon: IconButton(
                                              onPressed: () => setState(
                                                () => _obscure = !_obscure,
                                              ),
                                              icon: Icon(
                                                _obscure
                                                    ? Icons.visibility
                                                    : Icons.visibility_off,
                                              ),
                                            ),
                                          ),
                                          onFieldSubmitted: (_) {
                                            if (!_isLoading) _onLoginPressed();
                                          },
                                        ),
                                      ),
                                      SizedBox(height: isSmallScreen ? 20 : 24),

                                      // Botón Entrar
                                      Padding(
                                        padding: EdgeInsets.symmetric(
                                          horizontal: formPadding,
                                        ),
                                        child: SizedBox(
                                          width: double.infinity,
                                          height: buttonHeight,
                                          child: ElevatedButton(
                                            onPressed: _isLoading
                                                ? null
                                                : _onLoginPressed,
                                            style: AppButtons.patient,
                                            child: _isLoading
                                                ? const SizedBox(
                                                    width: 22,
                                                    height: 22,
                                                    child:
                                                        CircularProgressIndicator(
                                                      strokeWidth: 2.6,
                                                      valueColor:
                                                          AlwaysStoppedAnimation(
                                                        Colors.white,
                                                      ),
                                                    ),
                                                  )
                                                : Text(
                                                    'Iniciar Sesión',
                                                    style: TextStyle(
                                                      fontSize: isSmallScreen ? 14 : 16,
                                                    ),
                                                  ),
                                          ),
                                        ),
                                      ),
                                      SizedBox(height: isSmallScreen ? 16 : 24),

                                      // Olvidé contraseña
                                      TextButton(
                                        onPressed: _isLoading
                                            ? null
                                            : () async {
                                                final email =
                                                    _emailCtl.text.trim();
                                                if (email.isEmpty) {
                                                  await _showInfoDialog(
                                                    title:
                                                        'Recuperar contraseña',
                                                    message:
                                                        'Ingresa tu correo para enviarte el enlace de restablecimiento.',
                                                  );
                                                  return;
                                                }
                                                try {
                                                  final msg = await _authVM
                                                      .sendPasswordReset(email);
                                                  if (!mounted) return;
                                                  await _showInfoDialog(
                                                    title: 'Correo enviado',
                                                    message: msg,
                                                  );
                                                } on FirebaseAuthException catch (e) {
                                                  if (!mounted) return;
                                                  await _showErrorDialog(
                                                    title:
                                                        'No se pudo enviar',
                                                    message: _mapAuthError(e),
                                                  );
                                                }
                                              },
                                        child: Text(
                                          '¿Olvidaste tu contraseña?',
                                          style: TextStyle(
                                            fontSize: isSmallScreen ? 13 : 14,
                                          ),
                                        ),
                                      ),
                                      SizedBox(height: isSmallScreen ? 16 : 20),
                                    ],
                                  ),
                                ),
                              ],
                            ),
                          ),

                          SizedBox(height: isSmallScreen ? 20 : 30),

                          // ====== CONTENEDOR 2: Acceso para Psicólogos ======
                          Container(
                            width: double.infinity,
                            decoration: BoxDecoration(
                              color: Theme.of(context).cardColor,
                              border: Border.all(
                                color: Theme.of(context)
                                    .dividerColor
                                    .withOpacity(0.4),
                                width: 1,
                              ),
                              borderRadius: Borde.radius12,
                            ),
                            child: Padding(
                              padding: EdgeInsets.symmetric(
                                horizontal: formPadding,
                                vertical: isSmallScreen ? 24.0 : 40.0,
                              ),
                              child: SizedBox(
                                width: double.infinity,
                                height: buttonHeight,
                                child: ElevatedButton.icon(
                                  onPressed: _isLoading
                                      ? null
                                      : () {
                                          Navigator.pushNamed(
                                            context,
                                            '/login-psych',
                                          );
                                        },
                                  icon: const Icon(
                                    Icons.health_and_safety,
                                    color: Styles.iconoUno,
                                  ),
                                  label: Text(
                                    'Acceso para Psicólogos',
                                    style: TextStyle(
                                      fontSize: isSmallScreen ? 14 : 16,
                                    ),
                                  ),
                                  style: AppButtons.psych,
                                ),
                              ),
                            ),
                          ),
                          
                          SizedBox(height: isSmallScreen ? 20 : 0),
                        ],
                      ),
                    ),
                  ),
                ),
              ),
            );
          },
        ),
      ),
    );
  }
}