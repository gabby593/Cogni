

// lib/modules/module_configs.dart
import 'package:flutter/material.dart';
import 'package:login/utils/theme.dart';



/// Tipos de campo soportados por el formulario dinámico
enum FieldInputType {
  text,       // 1 línea
  longText,   // multi-líne+a
  number,     // numérico
  percent,    // slider 0..100
  dateTime,   // fecha+hora
  chipsSingle,// selección única
  chipsMulti, // selección múltiple
}

/// Especificación de un campo del módulo
class FieldSpec {
  final String key;
  final String label;
  final String? hint;
  final FieldInputType type;
  final bool required;
  final List<String>? options; // para chips
  final String? trailing;      // texto auxiliar (ej: "%", etc.)

  FieldSpec({
    required this.key,
    required this.label,
    this.hint,
    required this.type,
    this.required = true,
    this.options,
    this.trailing,
  });
}

/// Config de cada módulo
class ModuleConfig {
  final int id;
  final String title;
  final Color color;
  final String intro;    // psicoeducación
  final String example; // ejemplo Sofía
  final List<FieldSpec> fields;

  ModuleConfig({
    required this.id,
    required this.title,
    required this.color,
    required this.intro,
    required this.example,
    required this.fields,
  });
}

/// Texto de apoyo para cada módulo
const _intro1 =
    'A veces no sufrimos por lo que ocurre, sino por lo que pensamos acerca de lo que ocurre. '
    'Ese es el corazón del modelo cognitivo: \n\n Situación → Pensamiento → Emoción → Conducta. \n\n'
    'Cuando aprendes a ver esta cadena, puedes descubrir por qué te sientes y actúas de cierta manera.';

const _example1 =
    'Sofía: \n1. Envía un correo y no recibe respuesta de su jefa. \n2. Piensa: “Seguro no le gustó; está decepcionada de mi”. '
    '\n3. Se siente ansiosa y evita escribir.  \nNo es el silencio lo que le duele, sino su interpretación.';

const _intro2 =
    'Los pensamientos aparecen rápido, casi automáticos. Al escribirlos se vuelven más claros y manejables.';
const _example2 =
    'Sofía: \n1. Pensó “hice un mal trabajo”. \n2. Emoción: ansiedad (80%), tristeza (70%). \n3. Conducta: revisa correo compulsivamente.';

const _intro3 =
    'No todo lo que piensas es cierto. Reestructurar es cuestionar la validez y buscar interpretaciones más justas.';
const _example3 =
    'Sofía pasó de pensar “Está decepcionada” a pensar que tal vez “Puede estar ocupada”.\n\nComo resultado, su ansiedad bajó del 80 % al 45 %.';

const _intro4 =
    'Cambiar lo que piensas ayuda; cambiar lo que haces devuelve confianza. Un plan de acción es una decisión concreta.';
const _example4 =
    'Sofía: si mañana no recibe respuesta, enviará un mensaje breve para consultar por el correo.\nToma acción en lugar de quedarse paralizada.';

const _intro5 =
    'El cambio no siempre se nota día a día, pero se acumula. Mirar tu evolución refuerza tu motivación.';
const _example5 =
    'Sofía: registró 7 pensamientos, reestructuró 5 y completó 4 planes; su ansiedad bajó de 80% a 45%.';

const _intro6 =
    'Integra lo aprendido y prepara estrategias para momentos difíciles. Esto se convierte en tu “manual personal”.';
const _example6 =
    'Sofía: resume su camino y elige la frase “Un pensamiento no es un hecho”.';

/// Configs de los 6 módulos
class ModuleConfigs {
  static final Map<int, ModuleConfig> all = {
    1: ModuleConfig(
      id: 1,
      title: 'Entiende tu mente',
      color: AppPalette.moduleColors[0],
      intro: _intro1,
      example: _example1,
      fields: [
        FieldSpec(
          key: 'situacion',
          label: 'Situación',
          hint: '¿Qué pasó exactamente?',
          type: FieldInputType.longText,
        ),
        FieldSpec(
          key: 'pensamiento',
          label: 'Pensamiento',
          hint: '¿Qué te dijiste?',
          type: FieldInputType.longText,
        ),
        FieldSpec(
          key: 'emocion',
          label: 'Emoción',
          hint: '¿Qué emoción apareció?',
          type: FieldInputType.text,
        ),
        FieldSpec(
          key: 'conducta',
          label: 'Conducta',
          hint: '¿Qué hiciste o evitaste?',
          type: FieldInputType.longText,
        ),
      ],
    ),
    2: ModuleConfig(
      id: 2,
      title: 'Atrapa tus pensamientos',
      color: AppPalette.moduleColors[1],
      intro: _intro2,
      example: _example2,
      fields: [
        FieldSpec(
          key: 'situacion',
          label: 'Situación que activó el malestar',
          type: FieldInputType.longText,
        ),
        FieldSpec(
          key: 'pensamiento',
          label: 'Pensamiento automático',
          type: FieldInputType.longText,
        ),
        FieldSpec(
          key: 'emocion',
          label: 'Emoción',
          type: FieldInputType.chipsSingle,
          options: ['Ansiedad', 'Tristeza', 'Ira', 'Culpa', 'Miedo', 'Otra'],
        ),
        FieldSpec(
          key: 'intensidad',
          label: 'Intensidad',
          type: FieldInputType.percent,
          trailing: '%',
        ),
        FieldSpec(
          key: 'conducta',
          label: 'Conducta realizada',
          type: FieldInputType.longText,
        ),
      ],
    ),
    3: ModuleConfig(
      id: 3,
      title: 'Cambia la forma de pensar',
      color: AppPalette.moduleColors[2],
      intro: _intro3,
      example: _example3,
      fields: [
        FieldSpec(
          key: 'pensamiento_objetivo',
          label: 'Pensamiento a trabajar',
          type: FieldInputType.longText,
        ),
        FieldSpec(
          key: 'pruebas_a_favor',
          label: '¿Qué pruebas tienes a favor?',
          type: FieldInputType.longText,
        ),
        FieldSpec(
          key: 'pruebas_en_contra',
          label: '¿Qué pruebas tienes en contra?',
          type: FieldInputType.longText,
        ),
        FieldSpec(
          key: 'otra_explicacion',
          label: '¿Existe otra explicación posible?',
          type: FieldInputType.longText,
        ),
        FieldSpec(
          key: 'que_dirias_a_un_amigo',
          label: '¿Qué le dirías a un/a amigo/a en tu lugar?',
          type: FieldInputType.longText,
        ),
        FieldSpec(
          key: 'pensamiento_alternativo',
          label: 'Pensamiento alternativo equilibrado',
          type: FieldInputType.longText,
        ),
        FieldSpec(
          key: 'intensidad_posterior',
          label: 'Intensidad emocional (después)',
          type: FieldInputType.percent,
          trailing: '%',
        ),
      ],
    ),
    4: ModuleConfig(
      id: 4,
      title: 'Da el siguiente paso',
      color: AppPalette.moduleColors[3],
      intro: _intro4,
      example: _example4,
      fields: [
        FieldSpec(
          key: 'accion',
          label: 'Acción pequeña y clara',
          type: FieldInputType.longText,
        ),
        FieldSpec(
          key: 'obstaculo',
          label: 'Posible obstáculo',
          type: FieldInputType.longText,
        ),
        FieldSpec(
          key: 'como_superarlo',
          label: '¿Cómo lo superarás?',
          type: FieldInputType.longText,
        ),
        FieldSpec(
          key: 'fecha_hora',
          label: 'Fecha y hora',
          hint: 'Selecciona fecha y hora',
          type: FieldInputType.dateTime,
          required: true,
        ),
      ],
    ),
    5: ModuleConfig(
      id: 5,
      title: 'Mira tu progreso',
      color: AppPalette.moduleColors[4],
      intro: _intro5,
      example: _example5,
      fields: [
        FieldSpec(
          key: 'reflexion',
          label: 'Reflexión',
          hint: '¿Qué ha cambiado en ti desde que comenzaste?',
          type: FieldInputType.longText,
        ),
      ],
    ),
    6: ModuleConfig(
      id: 6,
      title: 'Lleva tus herramientas contigo',
      color: AppPalette.moduleColors[5],
      intro: _intro6,
      example: _example6,
      fields: [
        FieldSpec(
          key: 'pensamiento_util',
          label: 'Mi pensamiento alternativo más útil fue…',
          type: FieldInputType.longText,
        ),
        FieldSpec(
          key: 'accion_ayudo',
          label: 'La acción que más me ayudó fue…',
          type: FieldInputType.longText,
        ),
        FieldSpec(
          key: 'frase_motivadora',
          label: 'Mi frase motivadora favorita es…',
          type: FieldInputType.text,
        ),
        FieldSpec(
          key: 'estrategias',
          label: 'En un momento difícil puedo…',
          type: FieldInputType.chipsMulti,
          options: [
            'Respirar profundo',
            'Revisar mis registros',
            'Hablar con alguien de confianza',
            'Dar un paseo',
            'Usar una técnica de la app',
            'Otra'
          ],
        ),
      ],
    ),
  };

  static ModuleConfig of(int moduleId) =>
      all[moduleId] ?? all.values.first;
}
