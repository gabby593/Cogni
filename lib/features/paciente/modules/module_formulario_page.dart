//-------------------------------------------------------------------------
// lib/modules/module_form_page.dart
import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:flutter/material.dart';
import 'package:login/features/paciente/modules/modules_configs.dart';

import '../../../services/runs_service.dart';
//import 'module_configs.dart';

class ModuleFormPage extends StatefulWidget {
  final int moduleId;
  const ModuleFormPage({super.key, required this.moduleId});

  @override
  State<ModuleFormPage> createState() => _ModuleFormPageState();
}

class _ModuleFormPageState extends State<ModuleFormPage> {
  final _formKey = GlobalKey<FormState>();
  final _svc = RunsService();

  late final ModuleConfig _cfg;
  late final Map<String, TextEditingController> _textCtrls;
  late final Map<String, int> _percentVals;
  late final Map<String, DateTime?> _dateVals;
  late final Map<String, String?> _singleChoice;
  late final Map<String, Set<String>> _multiChoice;

  bool _saving = false;

  @override
  void initState() {
    super.initState();
    _cfg = ModuleConfigs.of(widget.moduleId);
    _textCtrls = {};
    _percentVals = {};
    _dateVals = {};
    _singleChoice = {};
    _multiChoice = {};
    for (final f in _cfg.fields) {
      switch (f.type) {
        case FieldInputType.text:
        case FieldInputType.longText:
        case FieldInputType.number:
          _textCtrls[f.key] = TextEditingController();
          break;
        case FieldInputType.percent:
          _percentVals[f.key] = 0;
          break;
        case FieldInputType.dateTime:
          _dateVals[f.key] = null;
          break;
        case FieldInputType.chipsSingle:
          _singleChoice[f.key] = null;
          break;
        case FieldInputType.chipsMulti:
          _multiChoice[f.key] = <String>{};
          break;
      }
    }
  }

  @override
  void dispose() {
    for (final c in _textCtrls.values) {
      c.dispose();
    }
    super.dispose();
  }

  Future<void> _pickDateTime(String key) async {
    final now = DateTime.now();
    final d = await showDatePicker(
      context: context,
      firstDate: DateTime(now.year - 1),
      lastDate: DateTime(now.year + 2),
      initialDate: now,
    );
    if (d == null) return;
    final t = await showTimePicker(
      context: context,
      initialTime: TimeOfDay.fromDateTime(now),
    );
    if (t == null) return;
    final dt = DateTime(d.year, d.month, d.day, t.hour, t.minute);
    setState(() => _dateVals[key] = dt);
  }

  String _fmtDate(DateTime? dt) {
    if (dt == null) return 'Seleccionar…';
    final two = (int n) => n.toString().padLeft(2, '0');
    return '${dt.year}-${two(dt.month)}-${two(dt.day)} ${two(dt.hour)}:${two(dt.minute)}';
  }

  Future<void> _save() async {
    final uid = FirebaseAuth.instance.currentUser?.uid;
    if (uid == null) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('Debes iniciar sesión.')),
      );
      return;
    }
    if (!_formKey.currentState!.validate()) return;

    // Construimos el payload unificado
    final Map<String, dynamic> answers = {};
    for (final f in _cfg.fields) {
      switch (f.type) {
        case FieldInputType.text:
        case FieldInputType.longText:
        case FieldInputType.number:
          answers[f.key] = _textCtrls[f.key]!.text.trim();
          break;
        case FieldInputType.percent:
          answers[f.key] = _percentVals[f.key];
          break;
        case FieldInputType.dateTime:
          final dt = _dateVals[f.key];
          answers[f.key] = dt != null ? Timestamp.fromDate(dt) : null;
          break;
        case FieldInputType.chipsSingle:
          answers[f.key] = _singleChoice[f.key];
          break;
        case FieldInputType.chipsMulti:
          answers[f.key] = _multiChoice[f.key]!.toList();
          break;
      }
    }

    setState(() => _saving = true);
    try {
      await _svc.createRun(
        uid: uid,
        moduleId: _cfg.id,
        answers: answers,
      );
      if (!mounted) return;
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('¡Guardado!')),
      );
      Navigator.of(context).maybePop();
    } catch (e) {
      if (!mounted) return;
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text('No se pudo guardar: $e')),
      );
    } finally {
      if (mounted) setState(() => _saving = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    final topColor = _cfg.color;
    final onTop = ThemeData.estimateBrightnessForColor(topColor) == Brightness.dark
        ? Colors.white
        : Colors.black87;
    
    final isDark = Theme.of(context).brightness == Brightness.dark;
    final theme = Theme.of(context);

    return Scaffold(
      appBar: AppBar(
        backgroundColor: topColor,
        foregroundColor: onTop,
        title: Text(_cfg.title),
      ),
      body: SafeArea(
        child: Center(
          child: ConstrainedBox(
            constraints: const BoxConstraints(maxWidth: 720),
            child: Form(
              key: _formKey,
              child: ListView(
                padding: const EdgeInsets.fromLTRB(16, 16, 16, 24),
                children: [
                  _CardIntro(
                    color: topColor,
                    title: _cfg.title,
                    intro: _cfg.intro,
                    example: _cfg.example,
                    
                  ),
                  const SizedBox(height: 24),

                  // 🔹 Indicación mejorada
                  Container(
                    padding: const EdgeInsets.all(16),
                    decoration: BoxDecoration(
                      color: isDark 
                          ? Colors.blue.shade900.withOpacity(0.2)
                          : Colors.blue.shade50,
                      borderRadius: const BorderRadius.all(Radius.circular(12)),
                      border: Border.all(
                        color: isDark 
                            ? Colors.blue.shade700.withOpacity(0.4)
                            : Colors.blue.shade200,
                        width: 1.5,
                      ),
                    ),
                    child: Row(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Icon(
                          Icons.edit_note_rounded,
                          color: isDark ? Colors.blue.shade300 : Colors.blue.shade700,
                          size: 26,
                        ),
                        const SizedBox(width: 12),
                        Expanded(
                          child: Text(
                            'Describe con tus palabras una situación similar. '
                            'Completa los campos para compartir tu experiencia.',
                            style: theme.textTheme.bodyMedium!.copyWith(
                              height: 1.5,
                              color: isDark 
                                  ? theme.colorScheme.onSurface.withOpacity(0.9)
                                  : theme.colorScheme.onSurface.withOpacity(0.8),
                            ),
                          ),
                        ),
                      ],
                    ),
                  ),

                  const SizedBox(height: 20),

                  // Campos dinámicos
                  ..._cfg.fields.map(_buildField).toList(),
                  const SizedBox(height: 20),
                  SizedBox(
                    height: 52,
                    child: FilledButton(
                      onPressed: _saving ? null : _save,
                      style: FilledButton.styleFrom(
                        backgroundColor: topColor,
                        foregroundColor: onTop,
                        textStyle: const TextStyle(
                          fontWeight: FontWeight.w700,
                          letterSpacing: .2,
                        ),
                        shape: const RoundedRectangleBorder(
                          borderRadius: BorderRadius.all(Radius.circular(12)),
                        ),
                      ),
                      child: _saving
                          ? SizedBox(
                              width: 22, height: 22,
                              child: CircularProgressIndicator(
                                strokeWidth: 2, 
                                color: onTop,
                              ))
                          : const Text('Guardar'),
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

  // ---------- Campos dinámicos ----------
  Widget _buildField(FieldSpec f) {
    final isDark = Theme.of(context).brightness == Brightness.dark;
    final theme = Theme.of(context);
    
    final label = Text(
      f.label, 
      style: theme.textTheme.bodyMedium!.copyWith(
        fontWeight: FontWeight.w700,
        color: theme.colorScheme.onSurface,
      ),
    );
    final hint = f.hint;

    switch (f.type) {
      case FieldInputType.text:
        return _FieldCard(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              label,
              const SizedBox(height: 10),
              TextFormField(
                controller: _textCtrls[f.key],
                style: theme.textTheme.bodyMedium,
                decoration: InputDecoration(
                  hintText: hint ?? 'Escribe aquí...',
                  hintStyle: TextStyle(
                    color: theme.colorScheme.onSurface.withOpacity(0.4),
                  ),
                  filled: true,
                  fillColor: isDark 
                      ? Colors.white.withOpacity(0.05)
                      : Colors.grey.shade50,
                  contentPadding: const EdgeInsets.symmetric(
                    horizontal: 16, 
                    vertical: 14,
                  ),
                  border: OutlineInputBorder(
                    borderRadius: const BorderRadius.all(Radius.circular(10)),
                    borderSide: BorderSide(
                      color: isDark 
                          ? Colors.grey.shade700
                          : Colors.grey.shade300,
                    ),
                  ),
                  enabledBorder: OutlineInputBorder(
                    borderRadius: const BorderRadius.all(Radius.circular(10)),
                    borderSide: BorderSide(
                      color: isDark 
                          ? Colors.grey.shade700
                          : Colors.grey.shade300,
                    ),
                  ),
                  focusedBorder: OutlineInputBorder(
                    borderRadius: const BorderRadius.all(Radius.circular(10)),
                    borderSide: BorderSide(
                      color: _cfg.color,
                      width: 2,
                    ),
                  ),
                  errorBorder: OutlineInputBorder(
                    borderRadius: const BorderRadius.all(Radius.circular(10)),
                    borderSide: const BorderSide(color: Colors.red),
                  ),
                  focusedErrorBorder: OutlineInputBorder(
                    borderRadius: const BorderRadius.all(Radius.circular(10)),
                    borderSide: const BorderSide(color: Colors.red, width: 2),
                  ),
                ),
                validator: (v) => (f.required && (v == null || v.trim().isEmpty))
                    ? 'Completa este campo'
                    : null,
              ),
            ],
          ),
        );

      case FieldInputType.longText:
        return _FieldCard(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              label,
              const SizedBox(height: 10),
              TextFormField(
                controller: _textCtrls[f.key],
                maxLines: null,
                minLines: 4,
                style: theme.textTheme.bodyMedium,
                decoration: InputDecoration(
                  hintText: hint ?? 'Describe tu experiencia con detalle...',
                  hintStyle: TextStyle(
                    color: theme.colorScheme.onSurface.withOpacity(0.4),
                  ),
                  filled: true,
                  fillColor: isDark 
                      ? Colors.white.withOpacity(0.05)
                      : Colors.grey.shade50,
                  contentPadding: const EdgeInsets.all(16),
                  border: OutlineInputBorder(
                    borderRadius: const BorderRadius.all(Radius.circular(10)),
                    borderSide: BorderSide(
                      color: isDark 
                          ? Colors.grey.shade700
                          : Colors.grey.shade300,
                    ),
                  ),
                  enabledBorder: OutlineInputBorder(
                    borderRadius: const BorderRadius.all(Radius.circular(10)),
                    borderSide: BorderSide(
                      color: isDark 
                          ? Colors.grey.shade700
                          : Colors.grey.shade300,
                    ),
                  ),
                  focusedBorder: OutlineInputBorder(
                    borderRadius: const BorderRadius.all(Radius.circular(10)),
                    borderSide: BorderSide(
                      color: _cfg.color,
                      width: 2,
                    ),
                  ),
                  errorBorder: OutlineInputBorder(
                    borderRadius: const BorderRadius.all(Radius.circular(10)),
                    borderSide: const BorderSide(color: Colors.red),
                  ),
                  focusedErrorBorder: OutlineInputBorder(
                    borderRadius: const BorderRadius.all(Radius.circular(10)),
                    borderSide: const BorderSide(color: Colors.red, width: 2),
                  ),
                ),
                validator: (v) => (f.required && (v == null || v.trim().isEmpty))
                    ? 'Completa este campo'
                    : null,
              ),
            ],
          ),
        );

      case FieldInputType.number:
        return _FieldCard(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              label,
              const SizedBox(height: 10),
              TextFormField(
                controller: _textCtrls[f.key],
                keyboardType: TextInputType.number,
                style: theme.textTheme.bodyMedium,
                decoration: InputDecoration(
                  hintText: hint ?? '0',
                  hintStyle: TextStyle(
                    color: theme.colorScheme.onSurface.withOpacity(0.4),
                  ),
                  filled: true,
                  fillColor: isDark 
                      ? Colors.white.withOpacity(0.05)
                      : Colors.grey.shade50,
                  contentPadding: const EdgeInsets.symmetric(
                    horizontal: 16, 
                    vertical: 14,
                  ),
                  prefixIcon: Icon(
                    Icons.numbers,
                    color: theme.colorScheme.onSurface.withOpacity(0.5),
                  ),
                  border: OutlineInputBorder(
                    borderRadius: const BorderRadius.all(Radius.circular(10)),
                    borderSide: BorderSide(
                      color: isDark 
                          ? Colors.grey.shade700
                          : Colors.grey.shade300,
                    ),
                  ),
                  enabledBorder: OutlineInputBorder(
                    borderRadius: const BorderRadius.all(Radius.circular(10)),
                    borderSide: BorderSide(
                      color: isDark 
                          ? Colors.grey.shade700
                          : Colors.grey.shade300,
                    ),
                  ),
                  focusedBorder: OutlineInputBorder(
                    borderRadius: const BorderRadius.all(Radius.circular(10)),
                    borderSide: BorderSide(
                      color: _cfg.color,
                      width: 2,
                    ),
                  ),
                  errorBorder: OutlineInputBorder(
                    borderRadius: const BorderRadius.all(Radius.circular(10)),
                    borderSide: const BorderSide(color: Colors.red),
                  ),
                  focusedErrorBorder: OutlineInputBorder(
                    borderRadius: const BorderRadius.all(Radius.circular(10)),
                    borderSide: const BorderSide(color: Colors.red, width: 2),
                  ),
                ),
                validator: (v) {
                  if (!f.required && (v == null || v.isEmpty)) return null;
                  final n = int.tryParse(v ?? '');
                  return (n == null) ? 'Ingresa un número válido' : null;
                },
              ),
            ],
          ),
        );

      case FieldInputType.percent:
        final v = _percentVals[f.key] ?? 0;
        return _FieldCard(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              label,
              const SizedBox(height: 8),
              Row(
                children: [
                  Expanded(
                    child: Slider(
                      value: (v).toDouble(),
                      min: 0,
                      max: 100,
                      divisions: 100,
                      label: '$v${f.trailing ?? ''}',
                      onChanged: (val) => setState(() {
                        _percentVals[f.key] = val.round();
                      }),
                    ),
                  ),
                  const SizedBox(width: 8),
                  SizedBox(
                    width: 56,
                    child: Text(
                      '$v${f.trailing ?? ''}',
                      textAlign: TextAlign.right,
                      style: theme.textTheme.bodyMedium!.copyWith(
                        fontWeight: FontWeight.w700,
                        color: theme.colorScheme.onSurface,
                      ),
                    ),
                  )
                ],
              ),
            ],
          ),
        );

      case FieldInputType.dateTime:
        final dt = _dateVals[f.key];
        return _FieldCard(
          child: InkWell(
            borderRadius: const BorderRadius.all(Radius.circular(12)),
            onTap: () => _pickDateTime(f.key),
            child: Padding(
              padding: const EdgeInsets.fromLTRB(12, 10, 12, 10),
              child: Row(
                children: [
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        label,
                        const SizedBox(height: 6),
                        Text(
                          _fmtDate(dt),
                          style: theme.textTheme.bodyMedium!.copyWith(
                            color: dt == null 
                                ? theme.colorScheme.onSurface.withOpacity(0.5)
                                : theme.colorScheme.onSurface,
                          ),
                        ),
                      ],
                    ),
                  ),
                  Icon(
                    Icons.event,
                    color: theme.colorScheme.onSurface.withOpacity(0.7),
                  )
                ],
              ),
            ),
          ),
        );

      case FieldInputType.chipsSingle:
        final selected = _singleChoice[f.key];
        final options = f.options ?? const <String>[];
        return _FieldCard(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              label,
              const SizedBox(height: 10),
              Wrap(
                spacing: 8,
                runSpacing: -6,
                children: options.map((opt) {
                  final sel = opt == selected;
                  return ChoiceChip(
                    label: Text(opt),
                    selected: sel,
                    onSelected: (_) => setState(() => _singleChoice[f.key] = opt),
                  );
                }).toList(),
              ),
              if (f.required && (selected == null))
                const Padding(
                  padding: EdgeInsets.only(top: 6),
                  child: Text('Selecciona una opción',
                      style: TextStyle(color: Colors.red, fontSize: 12)),
                ),
            ],
          ),
        );

      case FieldInputType.chipsMulti:
        final set = _multiChoice[f.key] ?? <String>{};
        final options = f.options ?? const <String>[];
        return _FieldCard(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              label,
              const SizedBox(height: 10),
              Wrap(
                spacing: 8,
                runSpacing: -6,
                children: options.map((opt) {
                  final sel = set.contains(opt);
                  return FilterChip(
                    label: Text(opt),
                    selected: sel,
                    onSelected: (on) {
                      setState(() {
                        if (on) {
                          set.add(opt);
                        } else {
                          set.remove(opt);
                        }
                        _multiChoice[f.key] = set;
                      });
                    },
                  );
                }).toList(),
              ),
              if (f.required && set.isEmpty)
                const Padding(
                  padding: EdgeInsets.only(top: 6),
                  child: Text('Selecciona al menos una opción',
                      style: TextStyle(color: Colors.red, fontSize: 12)),
                ),
            ],
          ),
        );
    }
  }
}

/// Tarjeta de introducción + ejemplo con color del módulo
class _CardIntro extends StatelessWidget {
  final Color color;
  final String title;
  final String intro;
  final String example;

  const _CardIntro({
    required this.color,
    required this.title,
    required this.intro,
    required this.example,
  });

  @override
  Widget build(BuildContext context) {
    ThemeData.estimateBrightnessForColor(color) == Brightness.dark
        ? Colors.white
        : Colors.black87;
    final isDark = Theme.of(context).brightness == Brightness.dark;
    final theme = Theme.of(context);

    return Container(
      decoration: BoxDecoration(
        color: isDark 
            ? color.withOpacity(.15)
            : color.withOpacity(.10),
        borderRadius: const BorderRadius.all(Radius.circular(14)),
        border: Border.all(
          color: isDark 
              ? color.withOpacity(.35)
              : color.withOpacity(.25),
          width: 1.5,
        ),
      ),
      padding: const EdgeInsets.all(16),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          // Título sin bordes (sin Chip)
          Row(
            children: [
              Container(
                width: 4,
                height: 24,
                decoration: BoxDecoration(
                  color: color,
                  borderRadius: const BorderRadius.all(Radius.circular(2)),
                ),
              ),
              const SizedBox(width: 10),
              Expanded(
                child: Text(
                  title,
                  style: theme.textTheme.titleMedium!.copyWith(
                    color: isDark ? color.withOpacity(0.95) : color,
                    fontWeight: FontWeight.w800,
                    fontSize: 20,
                    letterSpacing: 0.3,
                  ),
                ),
              ),
            ],
          ),
          const SizedBox(height: 14),
          Text(
            intro,
            style: theme.textTheme.bodyMedium!.copyWith(
              color: theme.colorScheme.onSurface.withOpacity(0.85),
              height: 1.45,
            ),
          ),
          const SizedBox(height: 16),
          Container(
            decoration: BoxDecoration(
              color: isDark 
                  ? theme.colorScheme.surface.withOpacity(0.5)
                  : Colors.white.withOpacity(0.9),
              borderRadius: const BorderRadius.all(Radius.circular(12)),
              border: Border.all(
                color: isDark 
                    ? color.withOpacity(.30)
                    : color.withOpacity(.20),
                width: 1.5,
              ),
            ),
            padding: const EdgeInsets.all(14),
            child: Row(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Icon(
                  Icons.lightbulb_outline,
                  color: isDark ? color.withOpacity(0.85) : color,
                  size: 24,
                ),
                const SizedBox(width: 12),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        'El ejemplo en Sofia:',
                        style: theme.textTheme.bodyMedium!.copyWith(
                          fontWeight: FontWeight.w700,
                          color: theme.colorScheme.onSurface.withOpacity(0.7),
                        ),
                      ),
                      const SizedBox(height: 4),
                      Text(
                        example,
                        style: theme.textTheme.bodyMedium!.copyWith(
                          height: 1.45,
                          color: theme.colorScheme.onSurface.withOpacity(0.9),
                        ),
                      ),
                    ],
                  ),
                ),
              ],
            ),
          )
        ],
      ),
    );
  }
}

/// Tarjeta para cada campo, con look consistente
class _FieldCard extends StatelessWidget {
  final Widget child;
  
  const _FieldCard({required this.child});

  @override
  Widget build(BuildContext context) {
    final isDark = Theme.of(context).brightness == Brightness.dark;
    final theme = Theme.of(context);
    
    return Card(
      elevation: 0,
      margin: const EdgeInsets.only(bottom: 12),
      color: theme.colorScheme.surface,
      shape: RoundedRectangleBorder(
        borderRadius: const BorderRadius.all(Radius.circular(12)),
        side: BorderSide(
          color: isDark 
              ? Colors.grey.shade700.withOpacity(0.5)
              : Colors.grey.shade300,
          width: 1,
        ),
      ),
      child: Padding(
        padding: const EdgeInsets.fromLTRB(12, 10, 12, 12),
        child: child,
      ),
    );
  }
}