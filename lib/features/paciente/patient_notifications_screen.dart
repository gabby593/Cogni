import 'dart:convert';
import 'dart:math';
import 'package:flutter/material.dart';
import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:firebase_auth/firebase_auth.dart';

// Ajusta el package si tu app usa otro nombre
import 'package:login/notification/notification_service.dart';
import 'package:login/notification/patient_notification_prefs.dart';

// Título fijo de las notificaciones
const kNotifTitle = 'Cogni';

// Enums/IDs de franjas
enum Slot { main, morning, afternoon, evening, night }
const _ids = {
  Slot.main: 1001,
  Slot.morning: 1002,
  Slot.afternoon: 1003,
  Slot.evening: 1004,
  Slot.night: 1005,
};

// Pool de textos por franja (mejorado y más cercano al usuario)
final Map<Slot, List<String>> _bodies = {
  Slot.main: [
    'Tómate un minuto para escribir cómo te sientes.',
    'Chequeo rápido: ¿cómo está tu ánimo ahora?',
    'Respira hondo y registra tus pensamientos',
    'Un pequeño registro ahora hace la diferencia.',
    'Conecta contigo un momento y escribe lo que sientes.',
    '¿Qué emoción notas en este momento? Anótala.',
    'Pon en palabras un pensamiento que pasó por tu mente.',
    'Nombra tu emoción principal y su intensidad.',
    'Solo una línea: ¿cómo estás realmente?',
  ],
  Slot.morning: [
    'Buenos días ☀️. ¿Un chequeo rápido para arrancar el día?',
    'Comienza ligero: anota cómo te sientes.',
    'Antes de continuar, escribe una línea sobre tu estado.',
    'Un pensamiento de la mañana: anótalo.',
    '¿Qué podrías soltar hoy? Escríbelo.',
    'Agradece algo simple de esta mañana.',
    '¿Qué emoción trae este día? Nómbrala.',
    'Compromiso breve: “Hoy priorizo…”',
  ],
  Slot.afternoon: [
    'Pequeña pausa: escribe cómo va tu tarde.',
    'Registra un pensamiento que haya surgido hoy.',
    '¿Cómo va tu energía? Déjalo por escrito.',
    'Haz una pausa consciente y anótala.',
    '¿Qué te estresó hoy? Escribe una idea.',
    '¿Qué te ayudó hoy? Anótalo también.',
    'Reformula un pensamiento en algo más útil.',
    'Escribe un logro pequeño que hayas tenido hoy.',
  ],
  Slot.evening: [
    'Cierra el día con una breve reflexión.',
    '¿Qué funcionó hoy? Anótalo en un minuto.',
    'Registra algo que quieras soltar.',
    'Escribe un aprendizaje de hoy.',
    '¿Qué emoción dominó tu tarde? Nómbrala.',
    'Piensa en un gesto de autocuidado para esta noche.',
    'Anota un pensamiento útil que quieras repetir.',
    'Reconoce un avance, por pequeño que sea.',
    '¿Qué te dio paz hoy? Escríbelo.',
  ],
  Slot.night: [
    'Antes de dormir, deja una última nota para ti.',
    'Escribe cómo llegas a la noche.',
    'Agradece algo que sucedió hoy.',
    '¿Qué te gustaría soltar antes de dormir?',
    'Nombra tu emoción actual y su intensidad.',
    'Escribe una frase amable para cerrar el día.',
    '¿Qué te calmó esta noche? Anótalo.',
    'Imagina tu descanso: describe cómo se siente.',
  ],
};


final Map<Slot, List<String>> _pool = _bodies; // alias
// Añade junto a tus globals:
final _rng = Random();
final Map<Slot, List<int>> _bags = {
  for (final s in Slot.values) s: [],
};

String _randomBody(Slot slot) {
  final list = _pool[slot]!;
  // Si la bolsa está vacía, la rellenamos con 0..n-1 barajado
  if (_bags[slot]!.isEmpty) {
    _bags[slot] = List<int>.generate(list.length, (i) => i)..shuffle(_rng);
  }
  // Saca el siguiente índice de la bolsa
  final idx = _bags[slot]!.removeAt(0);
  return list[idx];
}


class PatientNotificationsScreen extends StatefulWidget {
  const PatientNotificationsScreen({super.key});
  @override
  State<PatientNotificationsScreen> createState() => _PatientNotificationsScreenState();
}

class _PatientNotificationsScreenState extends State<PatientNotificationsScreen> {
  final _db = FirebaseFirestore.instance;
  final _auth = FirebaseAuth.instance;

  PatientNotificationPrefs _prefs = PatientNotificationPrefs();
  bool _loading = true;

  @override
  void initState() {
    super.initState();
    NotificationService.I.init();
    _load();
  }

  Future<void> _load() async {
    final uid = _auth.currentUser?.uid;
    if (uid != null) {
      final snap = await _db.collection('users').doc(uid).get();
      final map = (snap.data()?['notificationPrefs'] as Map<String, dynamic>?);
      _prefs = PatientNotificationPrefs.fromMap(map);
    }
    setState(() => _loading = false);
    await _applyAll();
   // await NotificationService.I.cancelAll();
  }

  Future<void> _save() async {
    final uid = _auth.currentUser?.uid;
    if (uid == null) return;
    await _db.collection('users').doc(uid).set(
      {'notificationPrefs': _prefs.toMap()},
      SetOptions(merge: true),
    );
  }

  Future<void> _applyAll() async {
    // Principal
    if (_prefs.dailyEnabled) {
      await _schedule(Slot.main, _prefs.dailyTime);
    } else {
      await NotificationService.I.cancel(_ids[Slot.main]!);
    }
    // Extras
    await _applyExtra(Slot.morning, _prefs.morningEnabled, _prefs.morningTime);
    await _applyExtra(Slot.afternoon, _prefs.afternoonEnabled, _prefs.afternoonTime);
    await _applyExtra(Slot.evening, _prefs.eveningEnabled, _prefs.eveningTime);
    await _applyExtra(Slot.night, _prefs.nightEnabled, _prefs.nightTime);
  }

  Future<void> _applyExtra(Slot slot, bool enabled, TimeOfDay t) async {
    if (enabled) {
      await _schedule(slot, t);
    } else {
      await NotificationService.I.cancel(_ids[slot]!);
    }
  }
Future<void> _schedule(Slot slot, TimeOfDay t) async {
  await NotificationService.I.scheduleDaily(
    id: _ids[slot]!,
    hour: t.hour,
    minute: t.minute,
    title: kNotifTitle,
    body: _randomBody(slot),
    // 👉 payload JSON; puedes cambiar route por otra pantalla si quieres
    payload: jsonEncode({
      'route': '/home-patient',
      'slot': slot.name,
      'source': 'local'
    }),
  );
}

  Future<TimeOfDay?> _pick(TimeOfDay initial) =>
      showTimePicker(context: context, initialTime: initial, helpText: 'Elige la hora');

  Widget _timeRow(String label, TimeOfDay time, VoidCallback onTap) => ListTile(
        title: Text(label),
        trailing: Text(time.format(context)),
        onTap: onTap,
      );

  @override
  Widget build(BuildContext context) {
    if (_loading) {
      return const Scaffold(body: Center(child: CircularProgressIndicator()));
    }
    return Scaffold(
      appBar: AppBar(title: const Text('Notificaciones')),
      body: ListView(
        padding: const EdgeInsets.all(16),
        children: [
          const SizedBox(height: 8),
          Text('Notificación diaria', style: Theme.of(context).textTheme.titleMedium),
          SwitchListTile(
            title: const Text('Notificación'),
            value: _prefs.dailyEnabled,
            onChanged: (v) async {
              setState(() => _prefs.dailyEnabled = v);
              await _save();
              await _applyAll(); // reprograma con nuevo texto aleatorio
            },
          ),
          _timeRow('Hora', _prefs.dailyTime, () async {
            final t = await _pick(_prefs.dailyTime);
            if (t == null) return;
            setState(() => _prefs.dailyTime = t);
            await _save();
            await _applyAll(); // reprograma con nuevo texto aleatorio
          }),
          const Divider(height: 32),
          Text('Notificaciones extra', style: Theme.of(context).textTheme.titleMedium),

          // Mañana
          SwitchListTile(
            title: const Text('Mañana'),
            value: _prefs.morningEnabled,
            onChanged: (v) async {
              setState(() => _prefs.morningEnabled = v);
              await _save();
              await _applyAll();
            },
          ),
          _timeRow('Hora', _prefs.morningTime, () async {
            final t = await _pick(_prefs.morningTime);
            if (t == null) return;
            setState(() => _prefs.morningTime = t);
            await _save();
            await _applyAll();
          }),

          // Tarde
          SwitchListTile(
            title: const Text('Tarde'),
            value: _prefs.afternoonEnabled,
            onChanged: (v) async {
              setState(() => _prefs.afternoonEnabled = v);
              await _save();
              await _applyAll();
            },
          ),
          _timeRow('Hora', _prefs.afternoonTime, () async {
            final t = await _pick(_prefs.afternoonTime);
            if (t == null) return;
            setState(() => _prefs.afternoonTime = t);
            await _save();
            await _applyAll();
          }),

          // Atardecer
          SwitchListTile(
            title: const Text('Atardecer'),
            value: _prefs.eveningEnabled,
            onChanged: (v) async {
              setState(() => _prefs.eveningEnabled = v);
              await _save();
              await _applyAll();
            },
          ),
          _timeRow('Hora', _prefs.eveningTime, () async {
            final t = await _pick(_prefs.eveningTime);
            if (t == null) return;
            setState(() => _prefs.eveningTime = t);
            await _save();
            await _applyAll();
          }),

          // Noche
          SwitchListTile(
            title: const Text('Noche'),
            value: _prefs.nightEnabled,
            onChanged: (v) async {
              setState(() => _prefs.nightEnabled = v);
              await _save();
              await _applyAll();
            },
          ),
          _timeRow('Hora', _prefs.nightTime, () async {
            final t = await _pick(_prefs.nightTime);
            if (t == null) return;
            setState(() => _prefs.nightTime = t);
            await _save();
            await _applyAll();
          }),

          const SizedBox(height: 12),
          // Botón de prueba con cuerpo aleatorio de la franja principal
          ElevatedButton.icon(
  onPressed: () => NotificationService.I.showNow(
    title: kNotifTitle,
    body: _randomBody(Slot.main),
    payload: jsonEncode({'route': '/home-patient', 'source': 'local-test'}),
  ),
  icon: const Icon(Icons.notification_add_outlined),
  label: const Text('Probar ahora'), // 👈 ESTE FALTABA
)
        ],
      ),
    );
  }
}
