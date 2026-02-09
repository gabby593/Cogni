// lib/features/auth/terminos_page.dart
import 'package:flutter/material.dart';
import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:firebase_auth/firebase_auth.dart';

import 'package:login/viewModel/auth_view_model.dart';
import 'package:login/utils/theme.dart' show AppButtons;

class TermsPage extends StatefulWidget {
  const TermsPage({super.key});

  @override
  State<TermsPage> createState() => _TermsPageState();
}

class _TermsPageState extends State<TermsPage> {
  static const String _kTermsVersion = '1.0';
  static const String _kTermsDate = '2025-01-01';

  final _authVM = AuthViewModel();

  bool _checking = true;
  bool _loading = false;

  @override
  void initState() {
    super.initState();
    _skipIfAlreadyAccepted();
  }

  Future<void> _skipIfAlreadyAccepted() async {
    final uid = FirebaseAuth.instance.currentUser?.uid;

    if (uid == null) {
      if (!mounted) return;
      Navigator.pushReplacementNamed(context, '/login-patient');
      return;
    }

    try {
      final ref = FirebaseFirestore.instance.collection('users').doc(uid);

      DocumentSnapshot<Map<String, dynamic>> snap;
      try {
        snap = await ref.get(const GetOptions(source: Source.server));
      } catch (_) {
        snap = await ref.get(const GetOptions(source: Source.cache));
      }

      final d = snap.data() ?? {};
      final accepted = d['termsAccepted'] == true;

     

      if (!accepted && snap.metadata.isFromCache) {
        try {
          final fresh = await ref.get(const GetOptions(source: Source.server));
          final fd = fresh.data() ?? {};
          final fAccepted = fd['termsAccepted'] == true;

          if (fAccepted) {
            if (!mounted) return;
            Navigator.pushNamedAndRemoveUntil(context, '/splash', (_) => false);
            return;
          }
        } catch (_) {}
      }

      if (accepted) {
        if (!mounted) return;
        Navigator.pushNamedAndRemoveUntil(context, '/splash', (_) => false);
        return;
      }
    } catch (e) {
      // Error handling
    }

    if (!mounted) return;
    setState(() => _checking = false);
  }

  Future<void> _accept() async {
    if (_loading) return;
    setState(() => _loading = true);
    try {
      await _authVM.acceptTerms(version: _kTermsVersion);
      if (!mounted) return;
      Navigator.pushNamedAndRemoveUntil(context, '/splash', (_) => false);
    } catch (e) {
      if (!mounted) return;
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text('No se pudo registrar la aceptación: $e')),
      );
    } finally {
      if (mounted) setState(() => _loading = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    if (_checking) {
      return const Scaffold(
        body: Center(child: CircularProgressIndicator()),
      );
    }

    final cs = Theme.of(context).colorScheme;
    final screenWidth = MediaQuery.of(context).size.width;
    final isSmallScreen = screenWidth < 600;
    final isMediumScreen = screenWidth >= 600 && screenWidth < 900;

    // Padding adaptable
    final horizontalPadding = isSmallScreen ? 16.0 : (isMediumScreen ? 24.0 : 32.0);
    final verticalPadding = isSmallScreen ? 12.0 : 16.0;

    return Scaffold(
      appBar: AppBar(
        title: Text(
          'Términos y Condiciones',
          style: TextStyle(fontSize: isSmallScreen ? 18 : 20),
        ),
      ),
      body: SafeArea(
        child: Center(
          child: ConstrainedBox(
            constraints: const BoxConstraints(maxWidth: 800),
            child: Padding(
              padding: EdgeInsets.fromLTRB(
                horizontalPadding,
                verticalPadding,
                horizontalPadding,
                isSmallScreen ? 16 : 24,
              ),
              child: Column(
                children: [
                  // Encabezado con versión y fecha
                  Align(
                    alignment: Alignment.centerLeft,
                    child: Text(
                      'Versión piloto UDA-SALUD\n'
                      'Versión: $_kTermsVersion — Fecha: $_kTermsDate',
                      style: Theme.of(context).textTheme.labelMedium?.copyWith(
                            fontSize: isSmallScreen ? 11 : 13,
                          ),
                    ),
                  ),
                  SizedBox(height: isSmallScreen ? 10 : 12),

                  // Contenido de términos
                  Expanded(
                    child: Container(
                      padding: EdgeInsets.all(isSmallScreen ? 12 : 16),
                      decoration: BoxDecoration(
                        color: cs.surfaceContainerHighest,
                        borderRadius: BorderRadius.circular(12),
                        border: Border.all(color: cs.outline.withAlpha((0.3 * 255).round())),
                      ),
                      child: Scrollbar(
                        child: SingleChildScrollView(
                          child: Text(
                            _kTermsText,
                            textAlign: TextAlign.justify,
                            style: TextStyle(
                              fontSize: isSmallScreen ? 13 : (isMediumScreen ? 14 : 15),
                              height: isSmallScreen ? 1.4 : 1.5,
                            ),
                          ),
                        ),
                      ),
                    ),
                  ),

                  SizedBox(height: isSmallScreen ? 12 : 16),

                  // Botón Aceptar
                  if (_loading)
                    const CircularProgressIndicator()
                  else
                    SizedBox(
                      width: double.infinity,
                      height: isSmallScreen ? 50 : 56,
                      child: ElevatedButton(
                        onPressed: _accept,
                        style: AppButtons.patient,
                        child: Text(
                          'Acepto los Términos',
                          style: TextStyle(
                            fontSize: isSmallScreen ? 15 : 16,
                            fontWeight: FontWeight.bold,
                          ),
                        ),
                      ),
                    ),
                ],
              ),
            ),
          ),
        ),
      ),
    );
  }
}

const String _kTermsText = '''
Condiciones de Uso de la Aplicación de Reestructuración Cognitiva
Versión piloto UDA-SALUD

1. Responsable del tratamiento
La Universidad del Azuay (UDA-SALUD) actúa como responsable del tratamiento de datos personales recolectados a través de esta aplicación.
Contacto: udasalud@es.uazuay.edu.ec | 4091000 | Av. 24 de Mayo 7-77 y Hernán Malo.

2. Finalidad de la aplicación
Aplicación de apoyo psicológico en el marco de la Terapia Cognitivo-Conductual (TCC) para reconocer, registrar y reestructurar pensamientos automáticos, y dar seguimiento al progreso.
No sustituye atención psicológica/psiquiátrica ni intervenciones de urgencia.
Uso en programa piloto UDA-SALUD para evaluar intervenciones digitales en salud mental.

3. Población usuaria y voluntariedad
Dirigida a mayores de 18 años que reciben atención psicológica en UDA-SALUD.
Uso voluntario; puede interrumpirse en cualquier momento sin afectar la atención clínica habitual.

4. Uso responsable
El usuario usará la aplicación como apoyo a su proceso terapéutico.
Ante riesgo suicida, consumo problemático o crisis graves, contactar de inmediato a un profesional o servicios de emergencia.
La aplicación no maneja urgencias.

5. Datos personales tratados (minimización)
Se tratan solo los datos necesarios: identificación básica (p. ej., nombre y correo), registros clínicos de apoyo (EMA, estados de ánimo, pensamientos y ejercicios), y datos de uso (fechas/horas, módulos/técnicas utilizadas).
No se solicitarán categorías especiales sin justificación clínica y consentimiento previo.

6. Base legal y consentimiento informado digital
Al registrarse o acceder, el usuario:
• Ha leído y comprendido estas Condiciones.
• Autoriza el uso de sus datos con fines clínicos (seguimiento de su proceso).
• Autoriza que sus datos se utilicen únicamente para investigación interna de UDA-SALUD y de forma anonimizada.
• Puede retirar su consentimiento y solicitar eliminación de sus datos en cualquier momento.

7. Conservación (retención) y eliminación
La cuenta del usuario podrá darse de baja en cualquier momento. Al dar de baja, se desactiva el acceso y se cierra la cuenta.
Los datos registrados en la aplicación se conservarán únicamente por el tiempo necesario para las finalidades clínicas declaradas. Una vez cumplidas dichas finalidades, los datos se eliminarán o se anonimizarán de forma irreversible, conforme a la normativa aplicable.
Con fines de investigación interna del programa piloto, los datos podrán conservarse en formato anonimizado, sin identificadores personales y aplicando medidas que eviten la reidentificación.
Si, por disposiciones sanitarias, determinados registros pasaran a formar parte de la historia clínica institucional, su conservación se ajustará a los plazos y reglas establecidas por la autoridad sanitaria vigente. En esos casos, el tratamiento seguirá la regulación sectorial correspondiente.
El usuario puede solicitar la eliminación de sus datos personales de la base de la aplicación cuando no exista otra base legal de conservación, sin perjuicio de las copias anonimizadas para investigación interna o de las obligaciones legales de archivo que resulten aplicables.

8. Investigación y anonimización
Datos usados para evaluar la eficacia del piloto, exclusivamente en investigación interna UDA-SALUD.
La información se anonimiza (sin identificadores directos y evitando reidentificación).
No se comparten datos con terceros ajenos a UDA-SALUD sin consentimiento expreso.

9. Seguridad de la información
Almacenamiento seguro en infraestructura institucional y/o nube contratada, con medidas técnicas y organizativas: control de acceso, cifrado en tránsito y en reposo, copias de seguridad y auditoría de accesos.
Acceso limitado a equipo clínico y técnico autorizado bajo confidencialidad.

10. Transferencias y encargados
Si se usan encargados de tratamiento o servicios en la nube, se formalizan contratos con obligaciones equivalentes a LOPDP y principios tipo GDPR.
No hay transferencias a terceros no autorizados ni con fines comerciales.

11. Derechos de los usuarios (acceso, rectificación, portabilidad, eliminación)
El usuario puede ejercer acceso, rectificación, actualización, portabilidad y eliminación de datos; retirar consentimiento u oponerse al tratamiento no esencial.
Canal: udasalud@es.uazuay.edu.ec  Los pedidos se atienden en los plazos legales aplicables.

12. Limitaciones de la aplicación
La aplicación no realiza diagnósticos ni prescribe tratamientos. Las recomendaciones y ejercicios son complementarios al acompañamiento profesional.
La responsabilidad terapéutica recae en el profesional tratante.

13. Condiciones de uso y conducta
Se prohíbe usar con fines distintos a los descritos, compartir cuentas, acceder a datos de terceros, copiar o extraer información no autorizada, o interferir con la seguridad del sistema.

14. Soporte y contacto
Soporte técnico: udasalud@es.uazuay.edu.ec / teléfono del equipo técnico.
Consultas clínicas: psicólogo tratante o servicio UDA-SALUD.

15. Modificaciones
UDA-SALUD puede actualizar estas Condiciones por seguridad, cumplimiento normativo o mejoras. Se anunciarán en la aplicación con fecha de vigencia. El uso continuado implica aceptación de la versión vigente.
''';