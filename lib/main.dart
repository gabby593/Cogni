// lib/main.dart
import 'dart:convert';

import 'package:flutter/material.dart';
import 'package:firebase_core/firebase_core.dart';
import 'package:firebase_messaging/firebase_messaging.dart';
import 'package:flutter_localizations/flutter_localizations.dart';
import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:login/configuracion/configuracion.dart';
import 'package:login/features/auth/home_paciente.dart';
import 'package:login/features/auth/login_psicologo.dart';
import 'package:login/features/auth/registro_psicologo.dart';
import 'package:login/features/paciente/patient_notifications_screen.dart';
import 'package:login/features/psicologo/crear_paciente.dart';
import 'package:login/features/psicologo/deshabilitar_paciente.dart';
import 'package:login/features/psicologo/estadisticas.dart';
import 'package:login/features/psicologo/home_psicologo.dart';
import 'package:login/features/psicologo/lista_pacientes.dart';
import 'package:login/features/psicologo/modulos_paciente.dart';
import 'package:login/features/psicologo/reportes2.dart';
import 'package:login/features/paciente/modules/module_formulario_page.dart';
import 'package:login/viewModel/auth_view_model.dart';
import 'firebase_options.dart';

// Tema
import 'utils/theme.dart';

// Páginas
import 'features/splash/splash.dart';
import 'features/auth/login_patient.dart';
import 'features/auth/terminos_page.dart';
import 'features/paciente/onboarding/onboarding_carousel.dart';
import 'features/psicologo/change_password.dart';

// Notificaciones locales y FCM helpers
import 'notification/notification_service.dart';
import 'notification/firebase_messaging_background.dart' as bg;

Future<void> handlePushNavigation(RemoteMessage? msg, {Map<String, dynamic>? local}) async {
  final isLoggedIn = FirebaseAuth.instance.currentUser != null;

  // Data del push (FCM) o payload de la notificación local
  Map<String, dynamic> data = {};
  if (msg != null) {
    data = msg.data;
  } else if (local != null) {
    data = local;
  }

  final route = (data['route'] as String?)?.trim();

  final String finalRoute = isLoggedIn
      ? (route ?? '/home-patient')
      : '/login-patient';

  navigatorKey.currentState?.pushNamedAndRemoveUntil(
    finalRoute,
    (r) => false,
    arguments: data.isEmpty ? null : data,
  );
}


final GlobalKey<NavigatorState> navigatorKey = GlobalKey<NavigatorState>();

Future<void> main() async {
  WidgetsFlutterBinding.ensureInitialized();
  await Firebase.initializeApp(options: DefaultFirebaseOptions.currentPlatform);

  // Handler para mensajes en segundo plano (push FCM)
  FirebaseMessaging.onBackgroundMessage(bg.firebaseMessagingBackgroundHandler);

  // Inicializa notificaciones locales
  await NotificationService.I.init();

  // Pide permisos (iOS y Android 13+)
  await FirebaseMessaging.instance.requestPermission(
    alert: true,
    badge: true,
    sound: true,
  );
    // A) App cerrada y se abre tocando la notificación FCM
  final initialMsg = await FirebaseMessaging.instance.getInitialMessage();
  if (initialMsg != null) {
    await handlePushNavigation(initialMsg);
  }

  // (Opcional) imprime token
  final token = await FirebaseMessaging.instance.getToken();
  // ignore: avoid_print
  print('FCM token: $token');

  runApp(const MyApp());
}

class MyApp extends StatelessWidget {
  const MyApp({super.key});

  @override
  Widget build(BuildContext context) {
    final authVM = AuthViewModel();

   // Cuando llega un push estando en foreground: muestra local + guarda data en payload
FirebaseMessaging.onMessage.listen((RemoteMessage message) async {
  final title = message.notification?.title ?? message.data['title'] ?? 'Cogni';
  final body  = message.notification?.body  ?? message.data['body']  ?? '';

  // 👉 el payload va en JSON con la data (incluye 'route' si la envías desde FCM)
  await NotificationService.I.showNow(
    title: title,
    body: body,
    payload: jsonEncode(message.data),
  );
});

// Cuando el usuario toca la notificación FCM con la app en background
FirebaseMessaging.onMessageOpenedApp.listen((RemoteMessage message) {
  handlePushNavigation(message);
});

    // Navegación al tocar la notificación
    FirebaseMessaging.onMessageOpenedApp.listen((RemoteMessage message) {
      final route = message.data['route'] ?? '/home-patient';
      navigatorKey.currentState?.pushNamed(route);
    });

    return MaterialApp(
      navigatorKey: navigatorKey,
      debugShowCheckedModeBanner: false,
      title: 'Cogni',
      theme: lightTheme,
      darkTheme: darkTheme,
      themeMode: ThemeMode.system,
      localizationsDelegates: const [
        GlobalMaterialLocalizations.delegate,
        GlobalWidgetsLocalizations.delegate,
        GlobalCupertinoLocalizations.delegate,
      ],
      supportedLocales: const [
        Locale('es', 'EC'),
        Locale('es'),
        Locale('en'),
      ],

      // Importante: usamos AuthGate como punto de entrada
      home: const AuthGate(),

      routes: {
        // Paciente
        '/splash': (_) => const SplashPage(),
        '/login-patient': (_) => const LoginPatientPage(),
        '/terms': (_) => const TermsPage(),
        '/onboarding': (_) => const OnboardingCarouselPage(),
        '/change-password': (_) => ChangePasswordPage(auth: authVM),
        '/home-patient': (_) => const HomePacientePage(),

        // Psicólogo
        '/login-psych': (_) => const LoginPsicologoPage(),
        '/register-psych': (_) => const RegistroPsicologoPage(),
        '/home-psych': (_) => const HomePsicologoPage(),
        '/psych-create-patient': (_) => const CrearPacientePage(),
        '/psych-patients': (_) => const ListaPacientePage(),
        '/psych/patient-modules': (context) {
          final args = (ModalRoute.of(context)!.settings.arguments
                  as Map<String, dynamic>?) ??
              {};
          final uid = args['uid'] as String? ?? '';
          final name = args['name'] as String? ?? '';
          return PsychPatientModulesPage(patientUid: uid, patientName: name);
        },
        '/psych-deactivate': (_) => const PsychDeactivatePage(),
        '/psych-reports-dashboard': (_) => const PsychReportsDashboardPage(),
        '/psych-reports-export': (_) => const PsychReportsExportPage(),
        '/psych-settings': (_) => const ConfiguracionPage(),

        '/module': (ctx) {
          final args = ModalRoute.of(ctx)!.settings.arguments as int; // 1..6
          return ModuleFormPage(moduleId: args);
        },
        '/patient-notifications': (_) => const PatientNotificationsScreen(),
      },
      onUnknownRoute: (_) => MaterialPageRoute(
        builder: (_) => const Scaffold(
          body: Center(child: Text('Ruta no encontrada')),
        ),
      ),
    );
  }
}

/// ============== AUTH GATE ==============
/// Decide a dónde ir según sesión + rol + estado del paciente.
class AuthGate extends StatelessWidget {
  const AuthGate({super.key});

  @override
  Widget build(BuildContext context) {
    return StreamBuilder<User?>(
      stream: FirebaseAuth.instance.authStateChanges(),
      builder: (context, authSnap) {
        // 1) Sin sesión → ir a login de paciente
        if (!authSnap.hasData) return const LoginPatientPage();

        // 2) Con sesión → leer /users/{uid} para ver rol/estado
        final uid = authSnap.data!.uid;
        return FutureBuilder<DocumentSnapshot<Map<String, dynamic>>>(
          future: FirebaseFirestore.instance.collection('users').doc(uid).get(),
          builder: (context, userSnap) {
            // Loading
            if (!userSnap.hasData) {
              return const Scaffold(
                body: Center(child: CircularProgressIndicator()),
              );
            }

            final data = userSnap.data!.data() ?? {};
            final role = (data['role'] as String?)?.trim().toLowerCase();
            final isActive = data['isActive'] != false; // default true

            // Si es psicólogo → Home psicólogo
            if (role == 'psych' || role == 'psychologist') {
              return const HomePsicologoPage();
            }

            // Si es paciente y está inactivo → Pantalla de inhabilitado
            if (!isActive) {
              // Hacer logout de forma asíncrona
              WidgetsBinding.instance.addPostFrameCallback((_) {
                FirebaseAuth.instance.signOut();
              });
              return const DisabledInfoScreen();
            }

            // Paciente activo → Home paciente
            return const HomePacientePage();
          },
        );
      },
    );
  }
}

/// ============== PANTALLA DE INHABILITADO (RESPONSIVE) ==============
/// Mensaje cuando un paciente está inhabilitado
class DisabledInfoScreen extends StatelessWidget {
  const DisabledInfoScreen({super.key});

  @override
  Widget build(BuildContext context) {
    // Obtener dimensiones de pantalla
    final size = MediaQuery.of(context).size;
    final isSmallScreen = size.width < 360;
    final isMediumScreen = size.width >= 360 && size.width < 600;

    // Tamaños responsivos
    final iconSize = isSmallScreen ? 48.0 : (isMediumScreen ? 56.0 : 72.0);
    final titleSize = isSmallScreen ? 16.0 : (isMediumScreen ? 18.0 : 22.0);
    final bodySize = isSmallScreen ? 14.0 : 16.0;
    final horizontalPadding = size.width * 0.08; // 8% del ancho
    final verticalSpacing = isSmallScreen ? 8.0 : 12.0;

    return Scaffold(
      body: SafeArea(
        child: Center(
          child: SingleChildScrollView(
            padding: EdgeInsets.symmetric(
              horizontal: horizontalPadding.clamp(16.0, 48.0),
              vertical: 24,
            ),
            child: ConstrainedBox(
              // Máximo ancho para pantallas grandes (tablets)
              constraints: const BoxConstraints(maxWidth: 500),
              child: Column(
                mainAxisSize: MainAxisSize.min,
                children: [
                  Icon(
                    Icons.block,
                    size: iconSize,
                    color: Theme.of(context).colorScheme.error,
                  ),
                  SizedBox(height: verticalSpacing),
                  Text(
                    'Tu cuenta está inhabilitada.',
                    style: TextStyle(
                      fontSize: titleSize,
                      fontWeight: FontWeight.w700,
                    ),
                    textAlign: TextAlign.center,
                  ),
                  SizedBox(height: verticalSpacing),
                  Text(
                    'Contacta con tu psicólogo para reactivarla.',
                    style: TextStyle(fontSize: bodySize),
                    textAlign: TextAlign.center,
                  ),
                  SizedBox(height: verticalSpacing * 2),
                  SizedBox(
                    width: double.infinity,
                    child: FilledButton(
                      onPressed: () => Navigator.pushReplacementNamed(
                        context,
                        '/login-patient',
                      ),
                      child: Padding(
                        padding: EdgeInsets.symmetric(
                          vertical: isSmallScreen ? 12.0 : 16.0,
                        ),
                        child: Text(
                          'Volver a iniciar sesión',
                          style: TextStyle(fontSize: bodySize),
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