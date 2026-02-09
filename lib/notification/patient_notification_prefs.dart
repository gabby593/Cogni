import 'package:flutter/material.dart';

class PatientNotificationPrefs {
  bool dailyEnabled;
  TimeOfDay dailyTime;

  bool morningEnabled;
  TimeOfDay morningTime;

  bool afternoonEnabled;
  TimeOfDay afternoonTime;

  bool eveningEnabled;
  TimeOfDay eveningTime;

  bool nightEnabled;
  TimeOfDay nightTime;

  PatientNotificationPrefs({
    this.dailyEnabled = true,
    this.dailyTime = const TimeOfDay(hour: 9, minute: 0),
    this.morningEnabled = false,
    this.morningTime = const TimeOfDay(hour: 9, minute: 0),
    this.afternoonEnabled = false,
    this.afternoonTime = const TimeOfDay(hour: 14, minute: 0),
    this.eveningEnabled = false,
    this.eveningTime = const TimeOfDay(hour: 19, minute: 0),
    this.nightEnabled = false,
    this.nightTime = const TimeOfDay(hour: 22, minute: 0),
  });

  Map<String, dynamic> toMap() => {
        'dailyEnabled': dailyEnabled,
        'dailyTime': _toMinutes(dailyTime),
        'morningEnabled': morningEnabled,
        'morningTime': _toMinutes(morningTime),
        'afternoonEnabled': afternoonEnabled,
        'afternoonTime': _toMinutes(afternoonTime),
        'eveningEnabled': eveningEnabled,
        'eveningTime': _toMinutes(eveningTime),
        'nightEnabled': nightEnabled,
        'nightTime': _toMinutes(nightTime),
      };

  factory PatientNotificationPrefs.fromMap(Map<String, dynamic>? m) {
    if (m == null) return PatientNotificationPrefs();
    return PatientNotificationPrefs(
      dailyEnabled: m['dailyEnabled'] ?? true,
      dailyTime: _fromMinutes(m['dailyTime'], const TimeOfDay(hour: 9, minute: 0)),
      morningEnabled: m['morningEnabled'] ?? false,
      morningTime: _fromMinutes(m['morningTime'], const TimeOfDay(hour: 9, minute: 0)),
      afternoonEnabled: m['afternoonEnabled'] ?? false,
      afternoonTime: _fromMinutes(m['afternoonTime'], const TimeOfDay(hour: 14, minute: 0)),
      eveningEnabled: m['eveningEnabled'] ?? false,
      eveningTime: _fromMinutes(m['eveningTime'], const TimeOfDay(hour: 19, minute: 0)),
      nightEnabled: m['nightEnabled'] ?? false,
      nightTime: _fromMinutes(m['nightTime'], const TimeOfDay(hour: 22, minute: 0)),
    );
  }

  static int _toMinutes(TimeOfDay t) => t.hour * 60 + t.minute;
  static TimeOfDay _fromMinutes(dynamic v, TimeOfDay fallback) {
    if (v is! int) return fallback;
    final h = (v ~/ 60) % 24, m = v % 60;
    return TimeOfDay(hour: h, minute: m);
  }
}
