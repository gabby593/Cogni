import 'package:flutter/material.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:cloud_firestore/cloud_firestore.dart';

import 'package:login/features/paciente/onboarding/onboarding_content.dart';
import 'package:login/utils/theme.dart' show Styles, AppButtons;

class OnboardingCarouselPage extends StatefulWidget {
  const OnboardingCarouselPage({super.key});

  @override
  State<OnboardingCarouselPage> createState() => _OnboardingCarouselPageState();
}

class _OnboardingCarouselPageState extends State<OnboardingCarouselPage> {
  final PageController _paginaControlador = PageController();
  int _paginaInicial = 0;

  final List<Map<String, dynamic>> onboardingDatos = [
    {"title": "¡Bienvenido!", "description": "Nos emociona acompañarte en este nuevo comienzo.", "icon": Icons.light_mode},
    {"title": "Reflexiona sobre ti", "description": "¿Te atrapan los pensamientos negativos?\n¿Actúas impulsivamente y luego te arrepientes?\n¿Te exiges demasiado o dudas de ti mismo?", "icon": Icons.help_outline},
    {"title": "Si la respuesta es sí", "description": "Recuerda que no estás solo, siempre hay apoyo disponible para ti.", "icon": Icons.thumb_up},
    {"title": "Permite que Cogni te acompañe", "description": "Usamos módulos para ayudarte a pensar de forma más clara y equilibrada.", "icon": Icons.favorite},
  ];

  @override
  void initState() {
    super.initState();
    _guardIfAlreadyDone(); 
  }

  Future<void> _guardIfAlreadyDone() async {
    final uid = FirebaseAuth.instance.currentUser?.uid;
    if (uid == null) return;

    final ref = FirebaseFirestore.instance.collection('users').doc(uid);

    try {
      // 1) Primero servidor
      final snap = await ref.get(const GetOptions(source: Source.server));
      final d = snap.data() ?? {};
      final firstLogin = (d['firstLogin'] as bool?) ?? false;
      final onboardingDone = (d['onboardingDone'] as bool?) ?? !firstLogin; 
      final termsAccepted = d['termsAccepted'] == true;
      final role = (d['role'] as String?)?.trim().toLowerCase();
      final forcePasswordChange = (d['forcePasswordChange'] as bool?) ?? false;

      print('[ONB-GUARD][SERVER] fromCache=${snap.metadata.isFromCache} '
            'termsAccepted=$termsAccepted onboardingDone=$onboardingDone '
            'firstLogin=$firstLogin forcePasswordChange=$forcePasswordChange role=$role');

      if (termsAccepted && onboardingDone) {
        if (!mounted) return;
        // Delega la decisión final al Splash para mantener una sola lógica
        Navigator.pushNamedAndRemoveUntil(context, '/splash', (_) => false);
        return;
      }
    } catch (e) {
      // 2) Fallback a cache si no hay red
      try {
        final snap = await ref.get(const GetOptions(source: Source.cache));
        final d = snap.data() ?? {};
        final firstLogin = (d['firstLogin'] as bool?) ?? false;
        final onboardingDone = (d['onboardingDone'] as bool?) ?? !firstLogin;
        final termsAccepted = d['termsAccepted'] == true;

        print('[ONB-GUARD][CACHE] fromCache=${snap.metadata.isFromCache} '
              'termsAccepted=$termsAccepted onboardingDone=$onboardingDone firstLogin=$firstLogin');

        if (termsAccepted && onboardingDone) {
          if (!mounted) return;
          Navigator.pushNamedAndRemoveUntil(context, '/splash', (_) => false);
          return;
        }
      } catch (_) {}
    }
  }

  @override
  void dispose() {
    _paginaControlador.dispose();
    super.dispose();
  }

  Future<void> _completeOnboarding() async {
    final uid = FirebaseAuth.instance.currentUser?.uid;
    if (uid == null) {
      if (!mounted) return;
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('No hay usuario autenticado.')),
      );
      return;
    }

    // 1) ¿Cambiar contraseña ahora?
    final respuesta = await showDialog<String>(
      context: context,
      builder: (ctx) => AlertDialog(
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
        title: const Text('¿Cambiar contraseña ahora?'),
        content: const Text('Por seguridad te recomendamos cambiar tu contraseña. ¿Deseas hacerlo ahora mismo?'),
        actions: [
          TextButton(onPressed: () => Navigator.pop(ctx, 'later'), child: const Text('Ahora no')),
          FilledButton(onPressed: () => Navigator.pop(ctx, 'now'), child: const Text('Sí, cambiar ahora')),
        ],
      ),
    );

    if (!mounted) return;

    if (respuesta == 'now') {
      final result = await Navigator.pushNamed(context, '/change-password');
      final ok = (result is bool) ? result : false;
      if (ok) {
        if (!mounted) return;
        // Centraliza decisión en Splash
        Navigator.pushNamedAndRemoveUntil(context, '/splash', (_) => false);
      }
      return;
    }

    // 2) “Ahora no”: cerrar onboarding + forcePasswordChange=false
    try {
      await FirebaseFirestore.instance.collection('users').doc(uid).set(
        {
          'firstLogin': false,
          'onboardingDone': true,
          'forcePasswordChange': false,
        },
        SetOptions(merge: true),
      );

      // Lee de servidor para confirmar y dejar rastro en logs
      final fresh = await FirebaseFirestore.instance
          .collection('users').doc(uid)
          .get(const GetOptions(source: Source.server));
      print('[ONB] AFTER later tap -> ${fresh.data()}');

      if (!mounted) return;
      // Lleva todo al Splash
      Navigator.pushNamedAndRemoveUntil(context, '/splash', (_) => false);
    } on FirebaseException catch (e) {
      if (!mounted) return;
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text('Error guardando progreso: ${e.message ?? 'desconocido'}')),
      );
    } catch (_) {
      if (!mounted) return;
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('Ocurrió un error. Intenta de nuevo.')),
      );
    }
  }

  @override
  Widget build(BuildContext context) {
    final isLast = _paginaInicial == onboardingDatos.length - 1;

    return Scaffold(
      backgroundColor: Theme.of(context).scaffoldBackgroundColor,
      body: PageView.builder(
        controller: _paginaControlador,
        itemCount: onboardingDatos.length,
        onPageChanged: (index) => setState(() => _paginaInicial = index),
        itemBuilder: (context, index) => OnboardingContent(
          titulo: onboardingDatos[index]["title"] as String,
          descripcion: onboardingDatos[index]["description"] as String,
          icono: onboardingDatos[index]["icon"] as IconData,
        ),
      ),
      bottomSheet: SafeArea(
        top: false,
        child: Padding(
          padding: const EdgeInsets.symmetric(horizontal: 40, vertical: 20),
          child: isLast
              ? SizedBox(
                  width: double.infinity,
                  height: 60,
                  child: ElevatedButton(
                    onPressed: _completeOnboarding,
                    style: AppButtons.patient,
                    child: const Text("Comenzar", style: TextStyle(fontSize: 18)),
                  ),
                )
              : Column(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    Row(
                      mainAxisAlignment: MainAxisAlignment.center,
                      children: List.generate(
                        onboardingDatos.length,
                        (index) => Container(
                          margin: const EdgeInsets.symmetric(horizontal: 4),
                          width: _paginaInicial == index ? 12 : 8,
                          height: _paginaInicial == index ? 12 : 8,
                          decoration: BoxDecoration(
                            shape: BoxShape.circle,
                            color: _paginaInicial == index ? Styles.colorUno : Colors.grey,
                          ),
                        ),
                      ),
                    ),
                    const SizedBox(height: 10),
                    SizedBox(
                      width: double.infinity,
                      height: 60,
                      child: ElevatedButton(
                        onPressed: () {
                          if (!isLast) {
                            _paginaControlador.nextPage(
                              duration: const Duration(milliseconds: 300),
                              curve: Curves.easeInOut,
                            );
                          }
                        },
                        style: AppButtons.patient,
                        child: const Text("Siguiente", style: TextStyle(fontSize: 18)),
                      ),
                    ),
                  ],
                ),
        ),
      ),
    );
  }
}
