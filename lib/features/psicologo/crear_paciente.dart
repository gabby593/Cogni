import 'package:firebase_auth/firebase_auth.dart';
import 'package:flutter/material.dart';

import 'package:login/utils/theme.dart';
import 'package:login/viewModel/auth_view_model.dart';

class CrearPacientePage extends StatefulWidget {
  const CrearPacientePage({super.key});

  @override
  State<CrearPacientePage> createState() => _CrearPacientePageState();
}

class _CrearPacientePageState extends State<CrearPacientePage> {
  final _formKey = GlobalKey<FormState>();

  final _nombreCtl     = TextEditingController();
  final _apellidoCtl   = TextEditingController();
  final _correoCtl     = TextEditingController();
  final _contrasenaCtl = TextEditingController();

  final _vm = AuthViewModel();

  bool _isLoading = false;
  bool _obscure   = true;

  @override
  void dispose() {
    _nombreCtl.dispose();
    _apellidoCtl.dispose();
    _correoCtl.dispose();
    _contrasenaCtl.dispose();
    super.dispose();
  }

  // ---------- UI helpers ----------
  void _snack(String msg, {Color? color}) {
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(content: Text(msg), backgroundColor: color),
    );
  }

  void _goHomePsych() {
    if (!mounted) return;
    Navigator.pushNamedAndRemoveUntil(context, '/home-psych', (_) => false);
  }

  // ---------- Validadores ----------
  String? _valNombre(String? v) {
    if (v == null || v.trim().isEmpty) return 'El nombre no puede estar vacío';
    if (v.trim().length < 2) return 'Ingresa al menos 2 caracteres';
    return null;
  }

  String? _valApellido(String? v) {
    if (v == null || v.trim().isEmpty) return 'El apellido no puede estar vacío';
    if (v.trim().length < 2) return 'Ingresa al menos 2 caracteres';
    return null;
  }

  String? _valCorreo(String? v) {
    if (v == null || v.trim().isEmpty) return 'El correo no puede estar vacío';
    final email = v.trim();
    final ok = RegExp(r'^[^@\s]+@[^@\s]+\.[^@\s]+$').hasMatch(email);
    if (!ok) return 'Ingresa un correo válido (usuario@dominio.com)';
    return null;
  }

  String? _valPass(String? v) {
    if (v == null || v.isEmpty) return 'La contraseña no puede estar vacía';
    if (v.length < 8) return 'La contraseña debe tener mínimo 8 caracteres';
    return null;
  }

  // ---------- Acción principal ----------
  Future<void> _registrarPaciente() async {
    FocusScope.of(context).unfocus();
    if (!_formKey.currentState!.validate()) return;

    final uidPsicologo = FirebaseAuth.instance.currentUser?.uid;
    if (uidPsicologo == null) {
      _snack('Debes iniciar sesión como psicólogo.', color: Colors.red);
      return;
    }
    
    final esPsicologo = await _vm.isPsychologist();
    if (!esPsicologo) {
      _snack('Debes iniciar sesión como PSICÓLOGO para crear pacientes.', color: Colors.red);
      return;
    }

    setState(() => _isLoading = true);
    try {
      final nombre     = _nombreCtl.text.trim();
      final apellido   = _apellidoCtl.text.trim();
      final emailLower = _correoCtl.text.trim().toLowerCase();
      final pass       = _contrasenaCtl.text.trim();
      final fullName   = '$nombre $apellido'.trim();

      debugPrint('Voy a crear paciente con createdBy=$uidPsicologo');
      debugPrint('Payload: name=$fullName email=$emailLower pass(L)=${pass.length}');

      final res = await _vm.createPatientSafe(
        name: fullName,
        email: emailLower,
        password: pass,
        createdBy: uidPsicologo,
      );

      if (!mounted) return;
      final ok = res.toLowerCase().contains('paciente creado');

      if (ok) {
        await showDialog<void>(
          context: context,
          builder: (_) => AlertDialog(
            shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
            title: const Text('Paciente creado'),
            content: Text('Se registró a $fullName correctamente.'),
            actions: [
              TextButton(
                onPressed: () => Navigator.pop(context),
                child: const Text('OK'),
              ),
            ],
          ),
        );
        _goHomePsych();
      } else {
        _snack(res, color: Colors.red);
      }
    } on FirebaseAuthException catch (e) {
      if (!mounted) return;
      String msg;
      switch (e.code) {
        case 'email-already-in-use':
          msg = 'El correo ya está en uso.'; break;
        case 'invalid-email':
          msg = 'El correo no es válido.'; break;
        case 'weak-password':
          msg = 'La contraseña es demasiado débil.'; break;
        case 'operation-not-allowed':
          msg = 'Operación no permitida en Firebase.'; break;
        case 'network-request-failed':
          msg = 'Sin conexión. Intenta nuevamente.'; break;
        default:
          msg = e.message ?? 'Error de autenticación.';
      }
      _snack(msg, color: Colors.red);
    } catch (e) {
      if (!mounted) return;
      _snack('Error inesperado: $e', color: Colors.red);
    } finally {
      if (mounted) setState(() => _isLoading = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    final bottomInset = MediaQuery.of(context).viewInsets.bottom;

    return Scaffold(
      appBar: AppBar(
        leading: IconButton(
          icon: const Icon(Icons.arrow_back),
          onPressed: () => Navigator.maybePop(context),
        ),
        title: const Text('Crear Paciente'),
      ),
      body: SafeArea(
        child: LayoutBuilder(
          builder: (context, ctr) {
            return SingleChildScrollView(
              padding: EdgeInsets.only(left: 24, right: 24, bottom: bottomInset),
              child: ConstrainedBox(
                constraints: BoxConstraints(minHeight: ctr.maxHeight),
                child: IntrinsicHeight(
                  child: Center(
                    child: Padding(
                      padding: const EdgeInsets.only(top: 24),
                      child: Container(
                        decoration: AppDecorations.cardWithBorder(context),
                        child: Padding(
                          padding: const EdgeInsets.fromLTRB(20, 24, 20, 20),
                          child: Form(
                            key: _formKey,
                            child: Column(
                              mainAxisSize: MainAxisSize.min,
                              children: [
                                CircleAvatar(
                                  radius: 30,
                                  backgroundColor: Theme.of(context)
                                      .colorScheme
                                      .secondary
                                      .withOpacity(.18),
                                  child: Icon(
                                    Icons.person_add_alt_1,
                                    size: 34,
                                    color: Theme.of(context).colorScheme.onSurface,
                                  ),
                                ),
                                const SizedBox(height: 12),
                                Text(
                                  'CREAR PACIENTE',
                                  textAlign: TextAlign.center,
                                  style: Theme.of(context)
                                      .textTheme
                                      .titleMedium
                                      ?.copyWith(fontWeight: FontWeight.w700),
                                ),
                                const SizedBox(height: 4),
                                Text(
                                  'Registra un nuevo paciente a tu cargo',
                                  textAlign: TextAlign.center,
                                  style: Theme.of(context).textTheme.labelMedium,
                                ),
                                const SizedBox(height: 20),

                                // Nombre
                                TextFormField(
                                  controller: _nombreCtl,
                                  textInputAction: TextInputAction.next,
                                  autofillHints: const [AutofillHints.givenName],
                                  validator: _valNombre,
                                  decoration: const InputDecoration(
                                    labelText: 'Nombre',
                                    hintText: 'Ingresa su nombre',
                                    prefixIcon: Icon(Icons.person),
                                  ),
                                ),
                                const SizedBox(height: 12),

                                // Apellido
                                TextFormField(
                                  controller: _apellidoCtl,
                                  textInputAction: TextInputAction.next,
                                  autofillHints: const [AutofillHints.familyName],
                                  validator: _valApellido,
                                  decoration: const InputDecoration(
                                    labelText: 'Apellido',
                                    hintText: 'Ingresa su apellido',
                                    prefixIcon: Icon(Icons.person_outline),
                                  ),
                                ),
                                const SizedBox(height: 12),

                                // Correo
                                TextFormField(
                                  controller: _correoCtl,
                                  textInputAction: TextInputAction.next,
                                  keyboardType: TextInputType.emailAddress,
                                  autofillHints: const [AutofillHints.email],
                                  validator: _valCorreo,
                                  decoration: const InputDecoration(
                                    labelText: 'Correo electrónico',
                                    hintText: 'usuario@dominio.com',
                                    prefixIcon: Icon(Icons.email),
                                  ),
                                ),
                                const SizedBox(height: 12),

                                // Contraseña
                                TextFormField(
                                  controller: _contrasenaCtl,
                                  textInputAction: TextInputAction.done,
                                  obscureText: _obscure,
                                  validator: _valPass,
                                  onFieldSubmitted: (_) {
                                    if (!_isLoading) _registrarPaciente();
                                  },
                                  decoration: InputDecoration(
                                    labelText: 'Contraseña',
                                    hintText: 'Mínimo 8 caracteres',
                                    prefixIcon: const Icon(Icons.lock),
                                    suffixIcon: IconButton(
                                      onPressed: () => setState(() => _obscure = !_obscure),
                                      icon: Icon(_obscure ? Icons.visibility : Icons.visibility_off),
                                    ),
                                  ),
                                ),

                                const SizedBox(height: 20),

                                // Botón principal (psicólogo)
                                SizedBox(
                                  width: double.infinity,
                                  height: 52,
                                  child: ElevatedButton(
                                    onPressed: _isLoading ? null : _registrarPaciente,
                                    style: AppButtons.psych,
                                    child: _isLoading
                                        ? const SizedBox(
                                            width: 22,
                                            height: 22,
                                            child: CircularProgressIndicator(
                                              strokeWidth: 2.4,
                                              valueColor: AlwaysStoppedAnimation(Colors.white),
                                            ),
                                          )
                                        : const Text('Registrar Paciente'),
                                  ),
                                ),

                                const SizedBox(height: 8),

                                // Regresar
                                TextButton.icon(
                                  onPressed: () => Navigator.maybePop(context),
                                  icon: const Icon(Icons.arrow_back),
                                  label: const Text('Regresar'),
                                ),
                              ],
                            ),
                          ),
                        ),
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