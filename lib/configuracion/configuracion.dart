// lib/features/widgets/configuracion.dart
import 'package:flutter/material.dart';
import 'package:login/utils/theme.dart';
import 'package:login/viewModel/auth_view_model.dart';

class ConfiguracionPage extends StatelessWidget {
  const ConfiguracionPage({super.key});

  Future<void> _signOut(BuildContext context) async {
    final ok = await showDialog<bool>(
      context: context,
      builder: (ctx) => AlertDialog(
        title: const Text('Cerrar sesión'),
        content: const Text('¿Seguro que quieres salir de la aplicación?'),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(ctx, false),
            child: const Text('Cancelar'),
          ),
          FilledButton(
            onPressed: () => Navigator.pop(ctx, true),
            child: const Text('Salir'),
          ),
        ],
      ),
    );
    if (ok != true) return;

    await AuthViewModel().signOut();
    if (context.mounted) {
      Navigator.pushNamedAndRemoveUntil(context, '/login-patient', (r) => false);
    }
  }

  @override
  Widget build(BuildContext context) {
    final cardColor = Theme.of(context).cardColor;
    final authVM = AuthViewModel();

    return Scaffold(
      appBar: AppBar(title: const Text('Configuraciones')),
      body: FutureBuilder<String?>(
        future: authVM.getUserRole(),
        builder: (context, snapshot) {
          if (snapshot.connectionState == ConnectionState.waiting) {
            return const Center(child: CircularProgressIndicator());
          }

          final role = snapshot.data; // 'psych' | 'patient' | null
          final isPatient = role == 'patient';
          final iconColor = isPatient ? Styles.colorUno : Styles.colorDos;

          return SingleChildScrollView(
            padding: const EdgeInsets.all(20),
            child: Column(
              children: [
                const SizedBox(height: 8),

                // === Cambiar contraseña (todos) ===
                Card(
                  color: cardColor,
                  shape: RoundedRectangleBorder(
                    borderRadius: BorderRadius.circular(12),
                  ),
                  child: ListTile(
                    leading: Icon(
                      Icons.lock_reset_outlined,
                      color: iconColor,
                      size: 40,
                    ),
                    title: const Text(
                      "Cambiar contraseña",
                      style: TextStyle(fontWeight: FontWeight.bold),
                    ),
                    subtitle: const Text("Actualiza tu contraseña de acceso"),
                    trailing: const Icon(Icons.chevron_right),
                    onTap: () => Navigator.pushNamed(context, '/change-password'),
                  ),
                ),

                const SizedBox(height: 14),

                // === Notificaciones (solo pacientes) ===
                if (isPatient)
                  Card(
                    color: cardColor,
                    shape: RoundedRectangleBorder(
                      borderRadius: BorderRadius.circular(12),
                    ),
                    child: ListTile(
                      leading: Icon(
                        Icons.notifications_active_outlined,
                        color: iconColor,
                        size: 40,
                      ),
                      title: const Text(
                        'Notificaciones',
                        style: TextStyle(fontWeight: FontWeight.bold),
                      ),
                      subtitle: const Text('Configura recordatorios diarios'),
                      trailing: const Icon(Icons.chevron_right),
                      onTap: () =>
                          Navigator.pushNamed(context, '/patient-notifications'),
                    ),
                  ),

                if (isPatient) const SizedBox(height: 14),

                // === Salir de la aplicación (todos) ===
                Card(
                  color: cardColor,
                  shape: RoundedRectangleBorder(
                    borderRadius: BorderRadius.circular(12),
                  ),
                  child: ListTile(
                    leading: Icon(
                      Icons.exit_to_app,
                      color: iconColor,
                      size: 40,
                    ),
                    title: const Text(
                      "Cerrar sesión",
                      style: TextStyle(fontWeight: FontWeight.bold),
                    ),
                    trailing: const Icon(Icons.chevron_right),
                    onTap: () => _signOut(context),
                  ),
                ),
              ],
            ),
          );
        },
      ),
    );
  }
}
