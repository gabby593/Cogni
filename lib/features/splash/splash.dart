// lib/features/splash/splash.dart
/*import 'package:flutter/material.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:cloud_firestore/cloud_firestore.dart';

class SplashPage extends StatefulWidget {
  const SplashPage({super.key});

  @override
  State<SplashPage> createState() => _SplashPageState();
}

class _SplashPageState extends State<SplashPage> {
  bool _navigated = false;

  @override
  void initState() {
    super.initState();
    _boot();
  }

  Future<void> _boot() async {
    await Future.delayed(const Duration(milliseconds: 500));

    final user = FirebaseAuth.instance.currentUser;
    if (!mounted) return;

    if (user == null) {
      _go('/login-patient');
      return;
    }

    try {
      final ref = FirebaseFirestore.instance.collection('users').doc(user.uid);

      // 1) Intenta SIEMPRE servidor
      DocumentSnapshot<Map<String, dynamic>> snap;
      try {
        snap = await ref.get(const GetOptions(source: Source.server));
      } catch (_) {
        // si no hay red, cae a caché
        snap = await ref.get(const GetOptions(source: Source.cache));
      }

      Map<String, dynamic> d = snap.data() ?? {};
      String? role = (d['role'] as String?)?.trim().toLowerCase();
      bool termsAccepted = d['termsAccepted'] == true;
      bool firstLogin = (d['firstLogin'] as bool?) ?? false;
      bool onboardingDone = (d['onboardingDone'] as bool?) ?? !firstLogin;

      print('[SPLASH] (fromCache=${snap.metadata.isFromCache}) '
          'termsAccepted=$termsAccepted, firstLogin=$firstLogin, onboardingDone=$onboardingDone, role=$role');

      // 2) Si vino de caché y parece "no aceptado", reintenta 1 vez contra servidor
      if (!termsAccepted && snap.metadata.isFromCache) {
        try {
          final fresh = await ref.get(const GetOptions(source: Source.server));
          d = fresh.data() ?? {};
          role = (d['role'] as String?)?.trim().toLowerCase();
          termsAccepted = d['termsAccepted'] == true;
          firstLogin = (d['firstLogin'] as bool?) ?? false;
          onboardingDone = (d['onboardingDone'] as bool?) ?? !firstLogin;
          print('[SPLASH][REFRESH] (fromCache=${fresh.metadata.isFromCache}) '
              'termsAccepted=$termsAccepted, firstLogin=$firstLogin, onboardingDone=$onboardingDone');
        } catch (_) {}
      }

      // 3) Flujo
      if (!termsAccepted) {
        print('[SPLASH] -> /terms');
        _go('/terms');
        return;
      }

      if (!onboardingDone) {
        print('[SPLASH] -> /onboarding');
        _go('/onboarding');
        return;
      }

      print('[SPLASH] -> home ($role)');
      if (role == 'psych' || role == 'psychologist') {
        _go('/home-psych');
      } else {
        _go('/home-patient');
      }
    } catch (e, st) {
      print('[SPLASH][ERR] $e\n$st');
      _go('/login-patient');
    }
  }

  void _go(String route) {
    if (_navigated || !mounted) return;
    _navigated = true;
    Navigator.pushReplacementNamed(context, route);
  }

  @override
  Widget build(BuildContext context) {
    return const Scaffold(
      body: Center(child: FlutterLogo(size: 120)),
    );
  }
}*/
import 'package:flutter/material.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:cloud_firestore/cloud_firestore.dart';

class SplashPage extends StatefulWidget {
  const SplashPage({super.key});

  @override
  State<SplashPage> createState() => _SplashPageState();
}

class _SplashPageState extends State<SplashPage> {
  bool _navigated = false;

  @override
  void initState() {
    super.initState();
    _boot();
  }

  Future<void> _boot() async {
    await Future.delayed(const Duration(milliseconds: 500));

    final user = FirebaseAuth.instance.currentUser;
    if (!mounted) return;

    if (user == null) {
      _go('/login-patient');
      return;
    }

    final ref = FirebaseFirestore.instance.collection('users').doc(user.uid);

    DocumentSnapshot<Map<String, dynamic>> snap;
    try {
      snap = await ref.get(const GetOptions(source: Source.server));
    } catch (_) {
      try {
        snap = await ref.get(const GetOptions(source: Source.cache));
      } catch (_) {
        _go('/login-patient');
        return;
      }
    }

    final d = snap.data() ?? {};
    final role = (d['role'] as String?)?.trim().toLowerCase();
    final termsAccepted = d['termsAccepted'] == true;
    final firstLogin = (d['firstLogin'] as bool?) ?? false;
    final onboardingDone = (d['onboardingDone'] as bool?) ?? !firstLogin; // 👈 clave
    final forcePasswordChange = (d['forcePasswordChange'] as bool?) ?? false;

    print('[SPLASH] fromCache=${snap.metadata.isFromCache} '
          'termsAccepted=$termsAccepted onboardingDone=$onboardingDone '
          'firstLogin=$firstLogin forcePasswordChange=$forcePasswordChange role=$role');

    if (snap.metadata.isFromCache && (!termsAccepted || !onboardingDone)) {
      try {
        final fresh = await ref.get(const GetOptions(source: Source.server));
        final fd = fresh.data() ?? {};
        final fFirstLogin = (fd['firstLogin'] as bool?) ?? false;
        final fOnboardingDone = (fd['onboardingDone'] as bool?) ?? !fFirstLogin; // 👈 igual aquí
        final fTerms = fd['termsAccepted'] == true;
        final fRole = (fd['role'] as String?)?.trim().toLowerCase();

        print('[SPLASH][REFRESH] fromCache=${fresh.metadata.isFromCache} '
              'termsAccepted=$fTerms onboardingDone=$fOnboardingDone');

        _decideAndGo(
          termsAccepted: fTerms,
          onboardingDone: fOnboardingDone,
          role: fRole,
        );
        return; // 👈 no “return _decideAndGo(...)”
      } catch (_) {
        // seguimos con lo que ya tenemos
      }
    }

    _decideAndGo(
      termsAccepted: termsAccepted,
      onboardingDone: onboardingDone,
      role: role,
    );
  }

  void _decideAndGo({
    required bool termsAccepted,
    required bool onboardingDone,
    required String? role,
  }) {
    if (!termsAccepted) {
      _go('/terms');
      return;
    }
    if (!onboardingDone) {
      _go('/onboarding');
      return;
    }
    if (role == 'psych' || role == 'psychologist') {
      _go('/home-psych');
    } else {
      _go('/home-patient');
    }
  }

  void _go(String route) {
    if (_navigated || !mounted) return;
    _navigated = true;
    Navigator.pushReplacementNamed(context, route);
  }

 @override
Widget build(BuildContext context) {
  return Scaffold(
    backgroundColor: const Color(0xFF6DD9E8), // o Colors.white si ya quitaste el azul
    body: Center(
      child: Image.asset(
        'assets/splash/cogni_splash.png',          // o la mono si prefieres
        width: 140,
        fit: BoxFit.contain,
      ),
    ),
  );
}

}
