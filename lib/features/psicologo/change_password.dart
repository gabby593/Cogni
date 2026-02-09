import 'package:flutter/material.dart';
import 'package:firebase_auth/firebase_auth.dart';

import 'package:login/viewModel/auth_view_model.dart';
import 'package:login/utils/theme.dart' show AppButtons;

class ChangePasswordPage extends StatefulWidget {
  final AuthViewModel auth;
  const ChangePasswordPage({super.key, required this.auth});

  @override
  State<ChangePasswordPage> createState() => _ChangePasswordPageState();
}

class _ChangePasswordPageState extends State<ChangePasswordPage> {
  final _formKey = GlobalKey<FormState>();
  final _currentCtrl = TextEditingController();
  final _newCtrl = TextEditingController();
  final _confirmCtrl = TextEditingController();

  bool _obscureCurrent = true;
  bool _obscureNew = true;
  bool _obscureConfirm = true;

  bool _loading = false;

  String? _email;
  bool _providerIsPassword = true;

  @override
  void initState() {
    super.initState();
    final u = FirebaseAuth.instance.currentUser;
    _email = u?.email;
    _providerIsPassword = (u?.providerData.any((p) => p.providerId == 'password') ?? false);
  }

  @override
  void dispose() {
    _currentCtrl.dispose();
    _newCtrl.dispose();
    _confirmCtrl.dispose();
    super.dispose();
  }

  void _showSnack(String msg) {
    ScaffoldMessenger.of(context).showSnackBar(SnackBar(content: Text(msg)));
  }

  Future<void> _doChange(String email) async {
    if (!_formKey.currentState!.validate()) return;

    setState(() => _loading = true);
    final msg = await widget.auth.changePasswordWithReauth(
      email: email,
      currentPassword: _currentCtrl.text,
      newPassword: _newCtrl.text,
    );

    if (!mounted) return;
    setState(() => _loading = false);
    _showSnack(msg);

    if (msg == 'Contraseña actualizada.') {
      await widget.auth.markOnboardingDone();
      await widget.auth.clearForcePasswordChange();

      _currentCtrl.clear();
      _newCtrl.clear();
      _confirmCtrl.clear();
      if (!mounted) return;
      Navigator.pop(context, true);
    }
  }

  Future<void> _sendReset(String email) async {
    setState(() => _loading = true);
    final msg = await widget.auth.sendPasswordReset(email);
    if (!mounted) return;
    setState(() => _loading = false);
    _showSnack(msg);
  }

  @override
  Widget build(BuildContext context) {
    final t = Theme.of(context);
    final viewInsets = MediaQuery.of(context).viewInsets;
    final screenWidth = MediaQuery.of(context).size.width;
    final isSmallScreen = screenWidth < 600;

    return Scaffold(
      appBar: AppBar(
        title: const Text('Cambiar contraseña'),
        leading: IconButton(
          icon: const Icon(Icons.arrow_back),
          onPressed: () => Navigator.pop(context),
        ),
      ),
      body: SafeArea(
        child: StreamBuilder<Map<String, dynamic>?>(
          stream: widget.auth.userProfile$(),
          builder: (context, snap) {
            final profile = snap.data;
            final role = (profile?['role'] as String?) ?? 'desconocido';
            final firstLogin = profile?['firstLogin'] == true;

            final isPsych = role == 'psych' || role == 'psychologist';
            final primaryBtnStyle = isPsych ? AppButtons.psych : AppButtons.patient;

            if (!_providerIsPassword) {
              return SingleChildScrollView(
                padding: EdgeInsets.only(
                  left: isSmallScreen ? 16 : 24,
                  right: isSmallScreen ? 16 : 24,
                  top: 20,
                  bottom: viewInsets.bottom + 20,
                ),
                child: Center(
                  child: ConstrainedBox(
                    constraints: const BoxConstraints(maxWidth: 560),
                    child: Column(
                      mainAxisAlignment: MainAxisAlignment.center,
                      children: [
                        Text(
                          'Contraseña de ${isPsych ? 'psicólogo' : (role == 'patient' ? 'paciente' : 'usuario')}',
                          style: t.textTheme.titleLarge?.copyWith(
                            fontSize: isSmallScreen ? 20 : 24,
                          ),
                          textAlign: TextAlign.center,
                        ),
                        const SizedBox(height: 10),
                        if (firstLogin) _FirstLoginBanner(cs: t.colorScheme, role: role),
                        const SizedBox(height: 10),
                        Text(
                          'Tu cuenta usa un proveedor externo (Google/Apple). '
                          'Para cambiar la contraseña, gestiona el cambio directamente en ese proveedor.',
                          textAlign: TextAlign.center,
                          style: TextStyle(fontSize: isSmallScreen ? 14 : 16),
                        ),
                      ],
                    ),
                  ),
                ),
              );
            }

            final email = _email ?? FirebaseAuth.instance.currentUser?.email;
            if (email == null) {
              return const Center(child: Text('No hay correo asociado a la sesión.'));
            }

            return SingleChildScrollView(
              padding: EdgeInsets.only(
                left: isSmallScreen ? 16 : 24,
                right: isSmallScreen ? 16 : 24,
                top: 20,
                bottom: viewInsets.bottom + 20,
              ),
              child: Center(
                child: ConstrainedBox(
                  constraints: const BoxConstraints(maxWidth: 560),
                  child: Form(
                    key: _formKey,
                    child: Column(
                      mainAxisAlignment: MainAxisAlignment.center,
                      children: [
                        Text(
                          'Contraseña de ${isPsych ? 'psicólogo' : (role == 'patient' ? 'paciente' : 'usuario')}',
                          style: t.textTheme.titleLarge?.copyWith(
                            fontSize: isSmallScreen ? 20 : 24,
                          ),
                          textAlign: TextAlign.center,
                        ),
                        const SizedBox(height: 10),
                        if (firstLogin) _FirstLoginBanner(cs: t.colorScheme, role: role),
                        Text(
                          'Usuario: $email',
                          textAlign: TextAlign.center,
                          style: t.textTheme.labelMedium?.copyWith(
                            fontSize: isSmallScreen ? 12 : 14,
                          ),
                        ),
                        SizedBox(height: isSmallScreen ? 24 : 40),

                        TextFormField(
                          controller: _currentCtrl,
                          obscureText: _obscureCurrent,
                          validator: (v) => (v == null || v.isEmpty) ? 'Ingresa tu contraseña actual' : null,
                          decoration: InputDecoration(
                            labelText: 'Contraseña actual',
                            hintText: 'Ingresa tu contraseña actual',
                            prefixIcon: const Icon(Icons.lock_open),
                            suffixIcon: IconButton(
                              onPressed: () => setState(() => _obscureCurrent = !_obscureCurrent),
                              icon: Icon(_obscureCurrent ? Icons.visibility_off : Icons.visibility),
                            ),
                          ),
                        ),
                        SizedBox(height: isSmallScreen ? 12 : 15),

                        TextFormField(
                          controller: _newCtrl,
                          obscureText: _obscureNew,
                          validator: (v) {
                            if (v == null || v.isEmpty) return 'Ingresa la nueva contraseña';
                            if (v.length < 8) return 'Mínimo 8 caracteres';
                            if (v == _currentCtrl.text) return 'La nueva contraseña no puede ser igual a la actual';
                            return null;
                          },
                          decoration: InputDecoration(
                            labelText: 'Nueva contraseña',
                            hintText: 'Ingresa tu nueva contraseña',
                            prefixIcon: const Icon(Icons.lock),
                            suffixIcon: IconButton(
                              onPressed: () => setState(() => _obscureNew = !_obscureNew),
                              icon: Icon(_obscureNew ? Icons.visibility_off : Icons.visibility),
                            ),
                          ),
                        ),
                        SizedBox(height: isSmallScreen ? 12 : 15),

                        TextFormField(
                          controller: _confirmCtrl,
                          obscureText: _obscureConfirm,
                          validator: (v) => (v != _newCtrl.text) ? 'Las contraseñas no coinciden' : null,
                          decoration: InputDecoration(
                            labelText: 'Confirmar nueva contraseña',
                            hintText: 'Repite tu nueva contraseña',
                            prefixIcon: const Icon(Icons.lock_outline),
                            suffixIcon: IconButton(
                              onPressed: () => setState(() => _obscureConfirm = !_obscureConfirm),
                              icon: Icon(_obscureConfirm ? Icons.visibility_off : Icons.visibility),
                            ),
                          ),
                        ),

                        SizedBox(height: isSmallScreen ? 24 : 40),

                        if (_loading) const CircularProgressIndicator() else
                          SizedBox(
                            width: double.infinity,
                            height: isSmallScreen ? 50 : 60,
                            child: ElevatedButton(
                              onPressed: () => _doChange(email),
                              style: primaryBtnStyle,
                              child: Text(
                                'Actualizar contraseña',
                                style: TextStyle(
                                  fontSize: isSmallScreen ? 16 : 18,
                                  fontWeight: FontWeight.bold,
                                ),
                              ),
                            ),
                          ),

                        const SizedBox(height: 16),

                        TextButton(
                          onPressed: _loading ? null : () => _sendReset(email),
                          child: Text(
                            'Enviar correo de restablecimiento',
                            style: TextStyle(fontSize: isSmallScreen ? 14 : 16),
                          ),
                        ),
                      ],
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

class _FirstLoginBanner extends StatelessWidget {
  const _FirstLoginBanner({required this.cs, required this.role});
  final ColorScheme cs;
  final String role;

  @override
  Widget build(BuildContext context) {
    final screenWidth = MediaQuery.of(context).size.width;
    final isSmallScreen = screenWidth < 600;

    final msg = (role == 'patient')
        ? 'Por seguridad, cambia tu contraseña en tu primer inicio de sesión.'
        : 'Recomendación: usa una contraseña robusta y única.';
    return Container(
      width: double.infinity,
      margin: const EdgeInsets.only(top: 8, bottom: 12),
      padding: EdgeInsets.all(isSmallScreen ? 10 : 12),
      decoration: BoxDecoration(
        color: cs.secondaryContainer,
        borderRadius: BorderRadius.circular(12),
      ),
      child: Row(
        children: [
          Icon(Icons.info_outline, size: isSmallScreen ? 20 : 24),
          SizedBox(width: isSmallScreen ? 6 : 8),
          Expanded(
            child: Text(
              msg,
              style: TextStyle(fontSize: isSmallScreen ? 13 : 14),
            ),
          ),
        ],
      ),
    );
  }
}