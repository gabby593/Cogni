import 'package:firebase_core/firebase_core.dart';
import 'package:firebase_messaging/firebase_messaging.dart';
import 'package:login/firebase_options.dart';

@pragma('vm:entry-point')
Future<void> firebaseMessagingBackgroundHandler(RemoteMessage message) async {
  // Es seguro inicializar en background:
  await Firebase.initializeApp(options: DefaultFirebaseOptions.currentPlatform);
  // Aquí no necesitas mostrar nada: Android/iOS lo mostrarán
  // si el payload incluye notification.title/body.
}