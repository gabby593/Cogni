



// ignore_for_file: library_private_types_in_public_api
import 'dart:async';
import 'dart:math' as math;
import 'dart:math';

import 'package:audioplayers/audioplayers.dart';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_tts/flutter_tts.dart';
import 'package:login/utils/styles.dart';

/// Punto de entrada
Widget tecnicas() => CrisisKitScreen();

/// =======================
///  UTILES RESPONSIVE
/// =======================

/// Envuelve pantallas de técnica para evitar overflow en horizontal.
/// Centra el contenido si sobra alto; habilita scroll si falta.
class ResponsiveBody extends StatelessWidget {
  final EdgeInsets padding;
  final Widget child;
  const ResponsiveBody({
    super.key,
    this.padding = const EdgeInsets.all(16),
    required this.child,
  });

  @override
  Widget build(BuildContext context) {
    return LayoutBuilder(
      builder: (context, c) {
        return SingleChildScrollView(
          padding: padding,
          child: ConstrainedBox(
            constraints: BoxConstraints(minHeight: c.maxHeight),
            child: Center(child: child),
          ),
        );
      },
    );
  }
}

/// =======================
///  FACTORY METHOD (Core)
/// =======================

class TechniquePalette {
  final Color primary;
  final Color onPrimary;
  final Color container;
  final Color onContainer;
  final List<Color> bgGradient;

  const TechniquePalette({
    required this.primary,
    required this.onPrimary,
    required this.container,
    required this.onContainer,
    required this.bgGradient,
  });
}

abstract class Technique {
  String get title;
  String get subtitle;
  String get explanation;
  IconData get icon;
  TechniquePalette get palette;
  List<String> get images;
  Widget buildAnimation(BuildContext context);
}

abstract class TechniqueCreator {
  Technique create();
}

class SimpleTechnique implements Technique {
  final String _title;
  final String _subtitle;
  final String _explanation;
  final IconData _icon;
  final TechniquePalette _palette;
  final List<String> _images;
  final Widget Function(BuildContext) _animationBuilder;

  SimpleTechnique({
    required String title,
    required String subtitle,
    required String explanation,
    required IconData icon,
    required TechniquePalette palette,
    required List<String> images,
    required Widget Function(BuildContext) animationBuilder,
  })  : _title = title,
        _subtitle = subtitle,
        _explanation = explanation,
        _icon = icon,
        _palette = palette,
        _images = images,
        _animationBuilder = animationBuilder;

  @override
  String get title => _title;
  @override
  String get subtitle => _subtitle;
  @override
  String get explanation => _explanation;
  @override
  IconData get icon => _icon;
  @override
  TechniquePalette get palette => _palette;
  @override
  List<String> get images => _images;
  @override
  Widget buildAnimation(BuildContext context) => _animationBuilder(context);
}

const String kCommonSubtitle = 'Esta técnica consiste en:';

/// Paletas
const celesteSuave = TechniquePalette(
  primary: Color(0xFF5BC0F8),
  onPrimary: Colors.white,
  container: Color(0xFFE6F6FF),
  onContainer: Color(0xFF0E3A4A),
  bgGradient: [Color(0xFFF4FAFF), Color(0xFFEAF6FF)],
);

const verdeSuave = TechniquePalette(
  primary: Color(0xFF6ED6A0),
  onPrimary: Colors.white,
  container: Color(0xFFEAF9F1),
  onContainer: Color(0xFF0F3A29),
  bgGradient: [Color(0xFFF4FBF8), Color(0xFFE7F7F0)],
);

const coralSuave = TechniquePalette(
  primary: Color(0xFFFF8E72),
  onPrimary: Colors.white,
  container: Color(0xFFFFF1EC),
  onContainer: Color(0xFF5A2C23),
  bgGradient: [Color(0xFFFFF7F4), Color(0xFFFFEDE7)],
);

const turquesaSuave = TechniquePalette(
  primary: Color(0xFF53C1B5),
  onPrimary: Colors.white,
  container: Color(0xFFE7F7F6),
  onContainer: Color(0xFF103A37),
  bgGradient: [Color(0xFFF3FBFA), Color(0xFFE8F8F6)],
);

const moradoSuave = TechniquePalette(
  primary: Color(0xFFA58BD8),
  onPrimary: Colors.white,
  container: Color(0xFFF2ECFB),
  onContainer: Color(0xFF2E2147),
  bgGradient: [Color(0xFFF9F6FE), Color(0xFFEFE8FB)],
);

const amarilloSuave = TechniquePalette(
  primary: Color(0xFFF5D266),
  onPrimary: Color(0xFF3E2F00),
  container: Color(0xFFFFF8E5),
  onContainer: Color(0xFF4A3A00),
  bgGradient: [Color(0xFFFFFCF3), Color(0xFFFFF6DE)],
);

/// Creadores
class Box426Creator extends TechniqueCreator {
  @override
  Technique create() => SimpleTechnique(
        title: 'Respiración 4-2-6',
        subtitle: kCommonSubtitle,
        explanation: 'Inhala por la nariz 4 segundos.\n'
            'Sostén el aire por 2 segundos.\n'
            'Exhala lentamente por la boca 6 segundos.',
        icon: Icons.filter_4,
        palette: celesteSuave,
        images: ['images/m1.png', 'images/tecnica1.png'],
        animationBuilder: (ctx) => const Tecnica1(palette: celesteSuave),
      );
}

class Grounding54321Creator extends TechniqueCreator {
  @override
  Technique create() => SimpleTechnique(
        title: 'Técnica 5-4-3-2-1',
        subtitle: kCommonSubtitle,
        explanation: 'Nombra 5 cosas que ves.\n'
            'Identifica 4 que puedes tocar.\n'
            'Escucha 3 sonidos.\n'
            'Percibe 2 olores.\n'
            'Reconoce 1 sabor.',
        icon: Icons.center_focus_weak,
        palette: verdeSuave,
        images: ['images/m2.png', 'images/tecnica2.png'],
        animationBuilder: (ctx) => const Tecnica2(palette: verdeSuave),
      );
}

class JournalingReleaseCreator extends TechniqueCreator {
  @override
  Technique create() => SimpleTechnique(
        title: 'Escribir y soltar',
        subtitle: kCommonSubtitle,
        explanation:
            'Escribe por 3 minutos lo que piensas y sientes sin filtros.\n'
            'Léelo y pregúntate:\n'
            '“¿Esto me ayuda?\n Si no es así, déjalo ir.”',
        icon: Icons.edit_note,
        palette: coralSuave,
        images: ['images/m3.png', 'images/tecnica3.png'],
        animationBuilder: (ctx) => const Tecnica3(palette: coralSuave),
      );
}

class BriefMobilizationCreator extends TechniqueCreator {
  @override
  Technique create() => SimpleTechnique(
        title: 'Movilización breve',
        subtitle: kCommonSubtitle,
        explanation: 'Ponte de pie.\n'
            'Haz 30 segundos de marcha rápida o jumping jacks suaves.\n'
            'Detente y respira profundo.\n'
            'Estira los brazos hacia arriba y exhala lento.',
        icon: Icons.directions_run,
        palette: turquesaSuave,
        images: ['images/m4.png', 'images/tecnica4.png'],
        animationBuilder: (ctx) => const Tecnica4(palette: turquesaSuave),
      );
}

class CalmVisualizationCreator extends TechniqueCreator {
  @override
  Technique create() => SimpleTechnique(
        title: 'Visualización calmante',
        subtitle: kCommonSubtitle,
        explanation: 'Cerrar los ojos y respirar 3 veces.\n'
            'Imaginar un lugar seguro.\n'
            'Observa colores, sonidos.\n'
            'Mantener la imagen \n',
        icon: Icons.landscape_outlined,
        palette: moradoSuave,
        images: ['images/m5.png', 'images/tecnica5.png'],
        animationBuilder: (ctx) => const Tecnica5(palette: moradoSuave),
      );
}

class SelfCompassionTalkCreator extends TechniqueCreator {
  @override
  Technique create() => SimpleTechnique(
        title: 'Charla compasiva',
        subtitle: kCommonSubtitle,
        explanation: 'Pon tu mano en el pecho \n'
            'y date permiso de sentir \n'
            'Repite: \n'
            '“He superado momentos así antes.” \n'
            'Luego, respira profundo\n',
        icon: Icons.self_improvement,
        palette: amarilloSuave,
        images: ['images/m5.png', 'images/tecnica6.png'],
        animationBuilder: (ctx) => const Tecnica6(palette: amarilloSuave),
      );
}

/// =========================================
///  PANTALLA GENÉRICA DE INTRO (RESPONSIVE)
/// =========================================
class TechniqueIntroPage extends StatelessWidget {
  final Technique technique;
  const TechniqueIntroPage({super.key, required this.technique});

  @override
  Widget build(BuildContext context) {
    final pal = technique.palette;

    return Scaffold(
      appBar: AppBar(
        title: Text(technique.title),
        backgroundColor: pal.primary.withAlpha((0.10 * 255).round()),
        foregroundColor: pal.onContainer,
      ),
      body: LayoutBuilder(
        builder: (context, constraints) {
          // margen seguro para que no choque con bottom nav / gestos
          const outerPad = EdgeInsets.fromLTRB(16, 16, 16, 24);

          // Altura máxima disponible dentro del viewport menos padding.
          final availableH =
              constraints.maxHeight - outerPad.vertical;

          // El “card” intenta medir 550 como antes, pero si la pantalla es
          // más baja, se achica (y si aún así no alcanza, entra scroll).
          final targetH = 550.0;
          final cardH = availableH.clamp(360.0, targetH);

          return SingleChildScrollView(
            padding: outerPad,
            child: Center(
              child: ConstrainedBox(
                constraints: const BoxConstraints(maxWidth: 720),
                child: Container(
                  width: 320,
                  // ¡sin overflow! se adapta a la altura disponible
                  height: cardH,
                  padding: const EdgeInsets.fromLTRB(18, 18, 18, 22),
                  decoration: BoxDecoration(
                    gradient: LinearGradient(
                      colors: pal.bgGradient,
                      begin: Alignment.topCenter,
                      end: Alignment.bottomCenter,
                    ),
                    borderRadius: BorderRadius.circular(18),
                    boxShadow: const [
                      BoxShadow(
                        color: Color.fromARGB(255, 121, 193, 202),
                        blurRadius: 20,
                        offset: Offset(0, 10),
                      ),
                    ],
                  ),
                  child: Padding(
                    padding: const EdgeInsets.all(20),
                    child: Column(
                      mainAxisAlignment: MainAxisAlignment.center,
                      children: [
                        _CircularImageCarousel(
                          images: technique.images,
                          size: 72,
                          background: pal.container,
                          borderColor: pal.primary.withAlpha((0.15 * 255).round()),
                        ),
                        const SizedBox(height: 16),
                        Text(
                          technique.title,
                          textAlign: TextAlign.center,
                          style: Theme.of(context).textTheme.headlineSmall?.copyWith(
                                fontWeight: FontWeight.w700,
                                letterSpacing: 0.2,
                                color: pal.onContainer,
                              ),
                        ),
                        const SizedBox(height: 8),
                        Text(
                          technique.subtitle,
                          textAlign: TextAlign.center,
                          style: Theme.of(context).textTheme.titleMedium?.copyWith(
                                color: pal.onContainer.withAlpha((0.8 * 255).round()),
                                letterSpacing: 0.15,
                              ),
                        ),
                        const SizedBox(height: 20),
                        Expanded(
                          // si el texto es largo, este bloque toma scroll interno
                          child: SingleChildScrollView(
                            child: Text(
                              technique.explanation,
                              textAlign: TextAlign.center,
                              style: Theme.of(context).textTheme.bodyLarge?.copyWith(
                                    height: 1.4,
                                    letterSpacing: 0.1,
                                    color: pal.onContainer
                                        .withAlpha((0.95 * 255).round()),
                                  ),
                            ),
                          ),
                        ),
                        const SizedBox(height: 20),
                        SizedBox(
                          height: 56,
                          width: 120,
                          child: FilledButton(
                            onPressed: () {
                              Navigator.of(context).push(
                                MaterialPageRoute(
                                  builder: (_) => technique.buildAnimation(context),
                                ),
                              );
                            },
                            style: ButtonStyle(
                              backgroundColor: MaterialStatePropertyAll(pal.primary),
                              foregroundColor: MaterialStatePropertyAll(pal.onPrimary),
                              shape: MaterialStatePropertyAll(
                                RoundedRectangleBorder(
                                  borderRadius: BorderRadius.circular(10),
                                ),
                              ),
                            ),
                            child: const Text('Iniciar', style: TextStyles.tituloBotonUno),
                          ),
                        ),
                      ],
                    ),
                  ),
                ),
              ),
            ),
          );
        },
      ),
    );
  }
}


/// =======================================
///  HOME: 6 tarjetas, scroll, 2 por fila
/// =======================================
class CrisisKitScreen extends StatelessWidget {
  CrisisKitScreen({super.key});

  final List<TechniqueCreator> _creators = [
    Box426Creator(),
    Grounding54321Creator(),
    JournalingReleaseCreator(),
    BriefMobilizationCreator(),
    CalmVisualizationCreator(),
    SelfCompassionTalkCreator(),
  ];

  final List<String> _images = [
    'images/tecnica1.png',
    'images/tecnica2.png',
    'images/tecnica3.png',
    'images/tecnica4.png',
    'images/tecnica5.png',
    'images/tecnica6.png',
  ];

  @override
  Widget build(BuildContext context) {
    assert(_creators.length == _images.length,
        'Creators e imágenes deben tener el mismo tamaño');

    return Scaffold(
      appBar: AppBar(title: const Text('Tu Kit de Crisis Emocionales')),
      body: OrientationBuilder(
        builder: (context, orientation) {
          final isPortrait = orientation == Orientation.portrait;
          final crossAxisCount = 2; // siempre 2 por fila
          final childAspectRatio = isPortrait ? (3 / 4) : (4 / 3);

          return Padding(
            padding: const EdgeInsets.all(12.0),
            child: GridView.builder(
              itemCount: _creators.length,
              gridDelegate: SliverGridDelegateWithFixedCrossAxisCount(
                crossAxisCount: crossAxisCount,
                crossAxisSpacing: 12,
                mainAxisSpacing: 12,
                childAspectRatio: childAspectRatio,
              ),
              itemBuilder: (context, index) {
                final technique = _creators[index].create();
                final imagePath = _images[index];
                final pal = technique.palette;

                return GestureDetector(
                  onTap: () {
                    Navigator.push(
                      context,
                      MaterialPageRoute(
                        builder: (_) => TechniqueIntroPage(technique: technique),
                      ),
                    );
                  },
                  child: Card(
                    elevation: 3,
                    shape: RoundedRectangleBorder(
                      borderRadius: BorderRadius.circular(12),
                      side: BorderSide(
                        color: pal.primary.withAlpha((0.35 * 255).round()),
                        width: 1,
                      ),
                    ),
                    child: Container(
                      decoration: BoxDecoration(
                        borderRadius: BorderRadius.circular(12),
                        gradient: LinearGradient(
                          begin: Alignment.topCenter,
                          end: Alignment.bottomCenter,
                          colors: [
                            pal.container,
                            pal.container.withAlpha((0.75 * 255).round())
                          ],
                        ),
                      ),
                      padding: const EdgeInsets.all(16.0),
                      child: Column(
                        children: [
                          Row(
                            children: [
                              CircleAvatar(
                                radius: 16,
                                backgroundColor:
                                    pal.primary.withAlpha((0.15 * 255).round()),
                                child: Icon(technique.icon,
                                    size: 18, color: pal.primary),
                              ),
                              const SizedBox(width: 8),
                              Expanded(
                                child: Text(
                                  technique.title,
                                  maxLines: 2,
                                  overflow: TextOverflow.ellipsis,
                                  textAlign: TextAlign.left,
                                  style:
                                      Theme.of(context).textTheme.titleSmall?.copyWith(
                                            fontWeight: FontWeight.w700,
                                            letterSpacing: 0.1,
                                            color: pal.onContainer,
                                          ),
                                ),
                              ),
                            ],
                          ),
                          const SizedBox(height: 4),
                          Expanded(
                            child: ClipRRect(
                              borderRadius: BorderRadius.circular(10),
                              child: Image.asset(imagePath, fit: BoxFit.contain),
                            ),
                          ),
                          const SizedBox(height: 10),
                          Align(
                            alignment: Alignment.centerRight,
                            child: FilledButton(
                              onPressed: () {
                                Navigator.push(
                                  context,
                                  MaterialPageRoute(
                                    builder: (_) =>
                                        TechniqueIntroPage(technique: technique),
                                  ),
                                );
                              },
                              style: ButtonStyle(
                                backgroundColor:
                                    MaterialStatePropertyAll(pal.primary),
                                foregroundColor:
                                    MaterialStatePropertyAll(pal.onPrimary),
                                minimumSize:
                                    const MaterialStatePropertyAll(Size(24, 24)),
                                padding: const MaterialStatePropertyAll(
                                  EdgeInsets.symmetric(horizontal: 14, vertical: 8),
                                ),
                                shape: MaterialStatePropertyAll(
                                  RoundedRectangleBorder(
                                    borderRadius: BorderRadius.circular(8),
                                  ),
                                ),
                              ),
                              child: const Text('Iniciar',
                                  style: TextStyle(fontWeight: FontWeight.bold)),
                            ),
                          ),
                        ],
                      ),
                    ),
                  ),
                );
              },
            ),
          );
        },
      ),
    );
  }
}

/// ==================================
///  TÉCNICA 1 — Respiración 4-2-6
/// ==================================
class Tecnica1 extends StatefulWidget {
  const Tecnica1({super.key, this.palette = celesteSuave});
  final TechniquePalette palette;

  @override
  State<Tecnica1> createState() => _Tecnica1State();
}

class _Tecnica1State extends State<Tecnica1>
    with SingleTickerProviderStateMixin {
  late AnimationController _controller;
  late Animation<double> _sizeAnimation;
  late Animation<double> _progressAnimation;

  bool _isPaused = false;
  bool _isTapped = false;

  static const int _inhale = 4;
  static const int _hold = 2;
  static const int _exhale = 6;
  static const int _total = _inhale + _hold + _exhale;

  int _completedCycles = 0;
  static const int _targetCycles = 6;

  TechniquePalette get pal => widget.palette;

  @override
  void initState() {
    super.initState();
    _controller = AnimationController(
      duration: const Duration(seconds: 7),
      vsync: this,
    );

    _sizeAnimation = TweenSequence<double>([
      TweenSequenceItem(tween: Tween<double>(begin: 60, end: 160), weight: _inhale.toDouble()),
      TweenSequenceItem(tween: ConstantTween<double>(160), weight: _hold.toDouble()),
      TweenSequenceItem(tween: Tween<double>(begin: 160, end: 60), weight: _exhale.toDouble()),
    ]).animate(_controller);

    _progressAnimation = Tween<double>(begin: 0, end: 1).animate(_controller);

    _controller.addStatusListener((status) {
      if (status == AnimationStatus.completed) {
        _completedCycles += 1;
        if (_completedCycles >= _targetCycles) {
          _controller.stop();
          _showCompletionSnack();
        } else {
          _controller.forward(from: 0);
        }
      }
    });

    _controller.forward(from: 0);
  }

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  void _togglePause() {
    setState(() {
      _isPaused = !_isPaused;
      if (_isPaused) {
        _controller.stop();
      } else {
        if (_completedCycles >= _targetCycles) return;
        _controller.forward();
      }
    });
  }

  void _showCompletionSnack() {
    final cs = _colorSchemeFromPalette(pal);
    final messenger = ScaffoldMessenger.of(context);
    messenger
      ..clearSnackBars()
      ..showSnackBar(
        SnackBar(
          duration: const Duration(seconds: 8),
          behavior: SnackBarBehavior.floating,
          backgroundColor: cs.surfaceContainerHighest.withAlpha((0.98 * 255).round()),
          margin: const EdgeInsets.symmetric(horizontal: 16, vertical: 12),
          shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(14)),
          content: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              Text(
                '¿Te sientes mejor?\n¿Qué te gustaría hacer?',
                textAlign: TextAlign.center,
                style: TextStyle(
                  color: cs.onSurface,
                  fontSize: 16,
                  fontWeight: FontWeight.w700,
                  letterSpacing: 0.2,
                ),
              ),
              const SizedBox(height: 12),
              Row(
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  TextButton(
                    style: TextButton.styleFrom(
                      foregroundColor: cs.primary,
                      padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 10),
                    ),
                    onPressed: () {
                      messenger.hideCurrentSnackBar();
                      Navigator.of(context).popUntil((r) => r.isFirst);
                    },
                    child: const Text('Usar otra técnica'),
                  ),
                  const SizedBox(width: 12),
                  FilledButton.tonal(
                    style: FilledButton.styleFrom(
                      backgroundColor: cs.primaryContainer,
                      foregroundColor: cs.onPrimaryContainer,
                      padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 10),
                      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(10)),
                    ),
                    onPressed: () {
                      messenger.hideCurrentSnackBar();
                      setState(() => _completedCycles = 0);
                      _controller.forward(from: 0);
                    },
                    child: const Text('Seguir respirando'),
                  ),
                ],
              ),
            ],
          ),
        ),
      );
  }

  String _faseTexto() {
    final s = _controller.value * _total;
    if (s < _inhale) return 'Inhala por la nariz';
    if (s < _inhale + _hold) return 'Mantén el aire';
    return 'Exhala lentamente por la boca';
  }

  int? _conteoVisible() {
    final s = _controller.value * _total;
    if (s < _inhale) return (s.floor() + 1).clamp(1, _inhale);
    if (s < _inhale + _hold) {
      final t = s - _inhale;
      return (t.floor() + 1).clamp(1, _hold);
    }
    final t = s - _inhale - _hold;
    return (t.floor() + 1).clamp(1, _exhale);
  }

  @override
  Widget build(BuildContext context) {
    final cs = _colorSchemeFromPalette(pal);

    return PopScope(
      canPop: true,
      onPopInvoked: (didPop) {
        ScaffoldMessenger.of(context).clearSnackBars();
      },
      child: Theme(
        data: ThemeData(colorScheme: cs, useMaterial3: true),
        child: Scaffold(
          body: Container(
            decoration: BoxDecoration(
              gradient: LinearGradient(
                colors: pal.bgGradient,
                begin: Alignment.topCenter,
                end: Alignment.bottomCenter,
              ),
            ),
            child: SafeArea(
              child: Column(
                children: [
                  AppBar(
                    title: const Text('Técnica 1: Respiración 4-2-6'),
                    backgroundColor: pal.primary.withAlpha((0.10 * 255).round()),
                    foregroundColor: pal.onContainer,
                    elevation: 0,
                    leading: const BackButton(),
                  ),
                  Expanded(
                    child: ResponsiveBody(
                      padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 20),
                      child: Column(
                        mainAxisAlignment: MainAxisAlignment.center,
                        children: [
                          AnimatedBuilder(
                            animation: _controller,
                            builder: (context, child) {
                              final count = _conteoVisible();
                              final fillColor =
                                  _isTapped ? Color.lerp(pal.primary, Colors.black, 0.15)! : pal.primary;

                              // Limita el tamaño del círculo según el lado corto
                              final shortest = MediaQuery.of(context).size.shortestSide;
                              final maxCircle = shortest * 0.45;
                              final circleSize =
                                  _sizeAnimation.value.clamp(60.0, maxCircle);

                              return GestureDetector(
                                onTapDown: (_) => setState(() => _isTapped = true),
                                onTapUp: (_) => setState(() => _isTapped = false),
                                child: Stack(
                                  alignment: Alignment.center,
                                  children: [
                                    CustomPaint(
                                      size: Size(circleSize + 20, circleSize + 20),
                                      painter: ProgressPainter(
                                        progress: _progressAnimation.value,
                                        trackColor: pal.container,
                                        progressColor:
                                            pal.onContainer.withAlpha((0.25 * 255).round()),
                                        headColor: pal.primary,
                                      ),
                                    ),
                                    Container(
                                      width: circleSize,
                                      height: circleSize,
                                      decoration: BoxDecoration(
                                        shape: BoxShape.circle,
                                        color: fillColor,
                                        boxShadow: [
                                          BoxShadow(
                                            color: pal.primary.withAlpha((0.35 * 255).round()),
                                            blurRadius: 20,
                                            offset: const Offset(0, 8),
                                          ),
                                        ],
                                      ),
                                      child: Center(
                                        child: count == null
                                            ? const SizedBox.shrink()
                                            : Text(
                                                '$count',
                                                style: TextStyle(
                                                  fontSize: 30,
                                                  color: pal.onPrimary,
                                                  fontWeight: FontWeight.w700,
                                                ),
                                              ),
                                      ),
                                    ),
                                  ],
                                ),
                              );
                            },
                          ),
                          const SizedBox(height: 20),
                          AnimatedBuilder(
                            animation: _controller,
                            builder: (context, _) {
                              return Text(
                                _faseTexto(),
                                textAlign: TextAlign.center,
                                style: TextStyle(
                                  fontSize: 24,
                                  fontWeight: FontWeight.bold,
                                  color: pal.onContainer,
                                ),
                              );
                            },
                          ),
                          const SizedBox(height: 40),
                          Text(
                            'Siente cómo tu cuerpo se relaja',
                            style: TextStyle(
                              fontSize: 18,
                              color: pal.onContainer.withAlpha((0.9 * 255).round()),
                            ),
                          ),
                          const SizedBox(height: 40),
                          SizedBox(
                            width: 200,
                            height: 48,
                            child: ElevatedButton(
                              style: ElevatedButton.styleFrom(
                                backgroundColor: pal.primary,
                                foregroundColor: pal.onPrimary,
                                shape: RoundedRectangleBorder(
                                  borderRadius: BorderRadius.circular(8),
                                ),
                              ),
                              onPressed: _togglePause,
                              child: Text(
                                _isPaused ? 'Reanudar' : 'Pausar',
                                style: TextStyles.tituloBotonUno,
                              ),
                            ),
                          ),
                          const SizedBox(height: 24),
                        ],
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

class ProgressPainter extends CustomPainter {
  final double progress;
  final Color trackColor;
  final Color progressColor;
  final Color headColor;

  const ProgressPainter({
    required this.progress,
    required this.trackColor,
    required this.progressColor,
    required this.headColor,
  });

  @override
  void paint(Canvas canvas, Size size) {
    const strokeWidth = 8.0;

    final basePaint = Paint()
      ..color = trackColor
      ..style = PaintingStyle.stroke
      ..strokeWidth = strokeWidth;

    final progressPaint = Paint()
      ..color = progressColor
      ..style = PaintingStyle.stroke
      ..strokeCap = StrokeCap.round
      ..strokeWidth = strokeWidth;

    final headPaint = Paint()..color = headColor;

    final center = Offset(size.width / 2, size.height / 2);
    final radius = size.width / 2;

    canvas.drawCircle(center, radius, basePaint);
    const startAngle = -math.pi / 2;
    final sweepAngle = 2 * math.pi * progress;
    final rect = Rect.fromCircle(center: center, radius: radius);
    canvas.drawArc(rect, startAngle, sweepAngle, false, progressPaint);

    if (progress > 0) {
      final endAngle = startAngle + sweepAngle;
      final headX = center.dx + radius * math.cos(endAngle);
      final headY = center.dy + radius * math.sin(endAngle);
      canvas.drawCircle(Offset(headX, headY), strokeWidth * 0.6, headPaint);
    }
  }

  @override
  bool shouldRepaint(covariant ProgressPainter old) =>
      progress != old.progress ||
      trackColor != old.trackColor ||
      progressColor != old.progressColor ||
      headColor != old.headColor;
}

/// ==================================
///  TÉCNICA 2 — Grounding 5-4-3-2-1
/// ==================================
class Tecnica2 extends StatefulWidget {
  const Tecnica2({super.key, required this.palette});
  final TechniquePalette palette;

  @override
  State<Tecnica2> createState() => _Tecnica2State();
}

class _Tecnica2State extends State<Tecnica2>
    with SingleTickerProviderStateMixin {
  final List<Map<String, dynamic>> _steps = const [
    {'title': '5 cosas que ves',        'hint': 'Escribe 5 cosas que ves a tu alrededor', 'target': 5},
    {'title': '4 cosas que puedes tocar','hint': 'Menciona 4 cosas que puedes tocar',       'target': 4},
    {'title': '3 sonidos que escuchas',  'hint': 'Anota 3 sonidos que ahora escuchas',      'target': 3},
    {'title': '2 olores que percibes',   'hint': 'Escribe 2 olores que percibes',           'target': 2},
    {'title': '1 sabor en tu boca',      'hint': 'Indica 1 sabor que sientes',              'target': 1},
  ];

  int _currentStep = 0;
  late List<List<String>> _entries = List.generate(5, (_) => []);
  late final AnimationController _pulseController = AnimationController(
    vsync: this,
    duration: const Duration(milliseconds: 400),
  );
  late final Animation<double> _pulseAnimation = CurvedAnimation(
    parent: _pulseController,
    curve: Curves.easeInOut,
  );

  final List<TextEditingController> _controllers = [];

  // TTS
  final FlutterTts _tts = FlutterTts();
  bool _isSpeaking = false;

  @override
  void initState() {
    super.initState();
    _initTTS();
    _regenControllers();
    _pulseController.value = 1.0;
  }

  Future<void> _initTTS() async {
    try {
      // algunos dispositivos no tienen 'es-EC'; caemos a 'es-ES'
      final ok = await _tts.setLanguage('es-EC');
      if (ok != 1) {
        await _tts.setLanguage('es-ES');
      }
      await _tts.setSpeechRate(0.45);
      await _tts.setPitch(1.0);
    } catch (_) {
      // ignoramos errores de inicialización para no romper la UI
    }
    _tts.setCompletionHandler(() {
      if (mounted) setState(() => _isSpeaking = false);
    });
    _tts.setCancelHandler(() {
      if (mounted) setState(() => _isSpeaking = false);
    });
  }

  @override
  void dispose() {
    _pulseController.dispose();
    for (final c in _controllers) {
      c.dispose();
    }
    _tts.stop();
    super.dispose();
  }

  ColorScheme _colorSchemeFromPalette(TechniquePalette p) {
    return ColorScheme.fromSeed(
      seedColor: p.primary,
      brightness: Brightness.light,
      primary: p.primary,
      onPrimary: p.onPrimary,
      primaryContainer: p.container,
      onPrimaryContainer: p.onContainer,
      onSurface: p.onContainer,
    );
  }

  void _regenControllers() {
    for (final c in _controllers) c.dispose();
    _controllers.clear();

    final target = _steps[_currentStep]['target'] as int;
    for (int i = 0; i < target; i++) {
      _controllers.add(TextEditingController());
    }
    setState(() {});
  }

  bool get _allRequiredFilled {
    for (final c in _controllers) {
      if (c.text.trim().isEmpty) return false;
    }
    return true;
  }

  Future<void> _speakInstruction() async {
    final step = _steps[_currentStep];
    final text = '${step['title']}. ${step['hint']}';
    if (_isSpeaking) {
      await _tts.stop();
      setState(() => _isSpeaking = false);
      return;
    }
    setState(() => _isSpeaking = true);
    try {
      await _tts.speak(text);
    } catch (_) {
      if (mounted) setState(() => _isSpeaking = false);
    }
  }

  Future<void> _onStepComplete() async {
    final list = _entries[_currentStep];
    list
      ..clear()
      ..addAll(_controllers.map((c) => c.text.trim()).where((t) => t.isNotEmpty));

    HapticFeedback.heavyImpact();
    await _pulseController.forward(from: 0);
    await Future.delayed(const Duration(milliseconds: 250));

    if (_currentStep < _steps.length - 1) {
      setState(() => _currentStep++);
      _tts.stop();
      _isSpeaking = false;
      _regenControllers();
      return;
    }
    _showFinalSnack();
  }

  void _showFinalSnack() {
    final cs = _colorSchemeFromPalette(widget.palette);
    final messenger = ScaffoldMessenger.of(context);
    messenger
      ..clearSnackBars()
      ..showSnackBar(
        SnackBar(
          duration: const Duration(seconds: 10),
          behavior: SnackBarBehavior.floating,
          backgroundColor: cs.surfaceContainerHighest.withAlpha((0.98 * 255).round()),
          margin: const EdgeInsets.symmetric(horizontal: 16, vertical: 12),
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(16),
          ),
          content: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              Text(
                '¿Te sientes mejor?\n¿Qué te gustaría hacer ahora?',
                textAlign: TextAlign.center,
                style: TextStyle(
                  color: cs.onSurface,
                  fontSize: 18,
                  fontWeight: FontWeight.w800,
                  letterSpacing: .3,
                  height: 1.25,
                ),
              ),
              const SizedBox(height: 16),
              Wrap(
                alignment: WrapAlignment.center,
                spacing: 12,
                runSpacing: 8,
                children: [
                  FilledButton.tonal(
                    style: FilledButton.styleFrom(
                      backgroundColor: cs.primaryContainer,
                      foregroundColor: cs.onPrimaryContainer,
                      padding: const EdgeInsets.symmetric(horizontal: 18, vertical: 12),
                      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
                    ),
                    onPressed: () {
                      messenger.hideCurrentSnackBar();
                      setState(() {
                        _entries = List.generate(_steps.length, (_) => []);
                        _currentStep = 0;
                        _regenControllers();
                      });
                    },
                    child: const Text('Repetir técnica'),
                  ),
                  TextButton(
                    style: TextButton.styleFrom(
                      foregroundColor: cs.primary,
                      padding: const EdgeInsets.symmetric(horizontal: 18, vertical: 12),
                    ),
                    onPressed: () {
                      messenger.hideCurrentSnackBar();
                      Navigator.of(context).popUntil((r) => r.isFirst);
                    },
                    child: const Text('Usar otra técnica', style: TextStyles.tituloBotonUno),
                  ),
                ],
              ),
            ],
          ),
        ),
      );
  }

  @override
  Widget build(BuildContext context) {
    final pal = widget.palette;
    final cs = _colorSchemeFromPalette(pal);

    final step = _steps[_currentStep];
    final target = step['target'] as int;

    return PopScope(
  canPop: true, // ← bool, no callback
  onPopInvoked: (didPop) {
    // Se llama cuando el back se intenta/ocurre
    ScaffoldMessenger.of(context).clearSnackBars();
    // si ya hizo pop (didPop == true) no hay que hacer nada más
      },
      child: Theme(
        data: ThemeData(colorScheme: cs, useMaterial3: true),
        child: Scaffold(
          appBar: AppBar(
            title: const Text('Técnica 5-4-3-2-1', style: TextStyle(letterSpacing: .2)),
            backgroundColor: pal.primary.withAlpha((0.12 * 255).round()),
            foregroundColor: pal.onContainer,
            leading: BackButton(
              onPressed: () {
                ScaffoldMessenger.of(context).clearSnackBars();
                Navigator.of(context).maybePop();
              },
            ),
            actions: [
              IconButton.filledTonal(
                tooltip: _isSpeaking ? 'Detener audio' : 'Reproducir audio',
                onPressed: _speakInstruction,
                icon: Icon(_isSpeaking ? Icons.stop : Icons.volume_up),
                style: ButtonStyle(
                  backgroundColor: MaterialStatePropertyAll(pal.container),
                  foregroundColor: MaterialStatePropertyAll(pal.onContainer),
                ),
              ),
            ],
          ),
          body: SafeArea(
            child: LayoutBuilder(
              builder: (context, constraints) {
                final maxW = constraints.maxWidth.clamp(320, 720).toDouble();
                return Center(
                  child: ConstrainedBox(
                    constraints: BoxConstraints(maxWidth: maxW),
                    child: Padding(
                      padding: const EdgeInsets.all(16),
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.stretch,
                        children: [
                          // Título del paso
                          ScaleTransition(
                            scale: _pulseAnimation,
                            child: Text(
                              step['title'] as String,
                              textAlign: TextAlign.center,
                              style: TextStyle(
                                fontSize: 28,
                                fontWeight: FontWeight.w900,
                                color: pal.onContainer,
                                letterSpacing: .4,
                                height: 1.15,
                              ),
                            ),
                          ),
                          const SizedBox(height: 10),

                          // Instrucción + botón audio
                          Row(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              Expanded(
                                child: Text(
                                  step['hint'] as String,
                                  textAlign: TextAlign.left,
                                  style: TextStyle(
                                    color: pal.onContainer.withAlpha((0.95 * 255).round()),
                                    fontSize: 18,
                                    height: 1.4,
                                    letterSpacing: .2,
                                    fontWeight: FontWeight.w700,
                                  ),
                                ),
                              ),
                              const SizedBox(width: 8),
                              IconButton.filledTonal(
                                tooltip: _isSpeaking ? 'Detener audio' : 'Reproducir audio',
                                onPressed: _speakInstruction,
                                icon: Icon(_isSpeaking ? Icons.stop : Icons.volume_up),
                                style: ButtonStyle(
                                  backgroundColor: const MaterialStatePropertyAll(Colors.transparent),
                                  foregroundColor: MaterialStatePropertyAll(pal.onContainer),
                                ),
                              ),
                            ],
                          ),
                          const SizedBox(height: 16),

                          // Lista de campos (scroll si hace falta)
                          Expanded(
                            child: SingleChildScrollView(
                              child: Column(
                                children: List.generate(target, (i) {
                                  return _numberedField(
                                    index: i,
                                    controller: _controllers[i],
                                    pal: pal,
                                    onChanged: (_) => setState(() {}),
                                  );
                                }),
                              ),
                            ),
                          ),

                          const SizedBox(height: 8),

                          // Botón siguiente/finalizar
                          Align(
                            alignment: Alignment.center,
                            child: ConstrainedBox(
                              constraints: const BoxConstraints(maxWidth: 420),
                              child: SizedBox(
                                width: double.infinity,
                                height: 60,
                                child: FilledButton.icon(
                                  style: FilledButton.styleFrom(
                                    backgroundColor: pal.primary,
                                    foregroundColor: pal.onPrimary,
                                    textStyle: const TextStyle(
                                      fontSize: 18,
                                      fontWeight: FontWeight.w800,
                                      letterSpacing: .3,
                                    ),
                                    shape: RoundedRectangleBorder(
                                      borderRadius: BorderRadius.circular(14),
                                    ),
                                  ),
                                  icon: const Icon(Icons.check_rounded, size: 24),
                                  label: Text(
                                    _currentStep < _steps.length - 1
                                        ? 'Siguiente paso'
                                        : 'Finalizar técnica',
                                  ),
                                  onPressed: _allRequiredFilled ? _onStepComplete : null,
                                ),
                              ),
                            ),
                          ),
                        ],
                      ),
                    ),
                  ),
                );
              },
            ),
          ),
        ),
      ),
    );
  }

  // Campo numerado
  Widget _numberedField({
    required int index,
    required TextEditingController controller,
    required TechniquePalette pal,
    required ValueChanged<String> onChanged,
  }) {
    final number = index + 1;
    return Padding(
      padding: const EdgeInsets.only(bottom: 12),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Container(
            width: 36,
            height: 36,
            alignment: Alignment.center,
            decoration: BoxDecoration(
              color: pal.primary.withAlpha((0.12 * 255).round()),
              borderRadius: BorderRadius.circular(10),
              border: Border.all(color: pal.primary.withAlpha((0.25 * 255).round())),
            ),
            child: Text(
              '$number',
              style: TextStyle(
                color: pal.primary,
                fontWeight: FontWeight.w900,
                fontSize: 18,
              ),
            ),
          ),
          const SizedBox(width: 12),
          Expanded(
            child: TextField(
              controller: controller,
              minLines: 1,
              maxLines: 5,
              style: TextStyle(
                color: pal.onContainer,
                fontSize: 16.5,
                letterSpacing: .2,
                height: 1.35,
              ),
              decoration: InputDecoration(
                filled: true,
                fillColor: pal.container,
                hintText: 'Escribe aquí…',
                hintStyle: TextStyle(color: pal.onContainer.withAlpha((0.6 * 255).round())),
                contentPadding: const EdgeInsets.symmetric(horizontal: 14, vertical: 16),
                border: OutlineInputBorder(borderRadius: BorderRadius.circular(12)),
                enabledBorder: OutlineInputBorder(
                  borderRadius: BorderRadius.circular(12),
                  borderSide: BorderSide(color: pal.onContainer.withAlpha((0.12 * 255).round())),
                ),
                focusedBorder: OutlineInputBorder(
                  borderRadius: BorderRadius.circular(12),
                  borderSide: BorderSide(color: pal.primary, width: 1.4),
                ),
              ),
              onChanged: onChanged,
            ),
          ),
        ],
      ),
    );
  }
}


/// ==================================
///  TÉCNICA 3 — Escribir y soltar
/// ==================================
class Tecnica3 extends StatefulWidget {
  const Tecnica3({super.key, required this.palette});
  final TechniquePalette palette;

  @override
  State<Tecnica3> createState() => _Tecnica3State();
}

class Balloon {
  Offset start;
  double size;
  Balloon({required this.start, required this.size});
}

class _Tecnica3State extends State<Tecnica3> with SingleTickerProviderStateMixin {
  static const int _targetCycles = 2;

  final TextEditingController _controllerText = TextEditingController();

  late final AnimationController _balloonController;
  late final Animation<double> _balloonAnim;

  List<Balloon> _balloons = [];
  int _completedCycles = 0;
  Timer? _timer;

  @override
  void initState() {
    super.initState();

    _balloonController =
        AnimationController(vsync: this, duration: const Duration(seconds: 3))
          ..addStatusListener((status) {
            if (status == AnimationStatus.completed) {
              setState(() => _balloons.clear());
            }
          });

    _balloonAnim = CurvedAnimation(
      parent: _balloonController,
      curve: Curves.easeOutCubic,
    );

    _arrancarTanda();
  }

  ColorScheme _colorSchemeFromPalette(TechniquePalette p) {
    return ColorScheme.fromSeed(
      seedColor: p.primary,
      brightness: Brightness.light,
      primary: p.primary,
      onPrimary: p.onPrimary,
      primaryContainer: p.container,
      onPrimaryContainer: p.onContainer,
      onSurface: p.onContainer,
    );
  }

  void _arrancarTanda() {
    _timer?.cancel();
    _timer = Timer(const Duration(minutes: 3), _finTanda);
  }

  void _finTanda() {
    _completedCycles += 1;
    if (!mounted) return;

    final cs = _colorSchemeFromPalette(widget.palette);
    if (_completedCycles < _targetCycles) {
      ScaffoldMessenger.of(context)
        ..clearSnackBars()
        ..showSnackBar(
          SnackBar(
            duration: const Duration(seconds: 3),
            behavior: SnackBarBehavior.floating,
            backgroundColor: cs.surfaceContainerHighest.withAlpha((0.98 * 255).round()),
            shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
            content: Text('Bien, 1/2 completada. Continúa un poco más…',
                style: TextStyle(color: cs.onSurface)),
          ),
        );
      _arrancarTanda();
    } else {
      _mostrarSnackFinal();
    }
  }

  void _mostrarSnackFinal() {
    final cs = _colorSchemeFromPalette(widget.palette);
    final messenger = ScaffoldMessenger.of(context);
    messenger
      ..clearSnackBars()
      ..showSnackBar(
        SnackBar(
          duration: const Duration(seconds: 8),
          behavior: SnackBarBehavior.floating,
          backgroundColor: cs.surfaceContainerHighest.withAlpha((0.98 * 255).round()),
          margin: const EdgeInsets.fromLTRB(12, 0, 12, 12),
          shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(14)),
          content: Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              Row(
                children: [
                  const Icon(Icons.edit_note),
                  const SizedBox(width: 8),
                  Expanded(
                    child: Text(
                      '¿Te sientes mejor?\n¿Qué te gustaría hacer?',
                      style: TextStyle(
                        color: cs.onSurface,
                        fontSize: 16,
                        fontWeight: FontWeight.w800,
                        letterSpacing: .2,
                      ),
                    ),
                  ),
                  IconButton(
                    tooltip: 'Cerrar',
                    splashRadius: 18,
                    icon: const Icon(Icons.close_rounded),
                    color: cs.onSurface,
                    onPressed: () => messenger.hideCurrentSnackBar(),
                  ),
                ],
              ),
              const SizedBox(height: 10),
              Center(
                child: Wrap(
                  alignment: WrapAlignment.center,
                  spacing: 12,
                  runSpacing: 8,
                  children: [
                    TextButton.icon(
                      style: TextButton.styleFrom(foregroundColor: cs.primary),
                      onPressed: () {
                        messenger.clearSnackBars();
                        Navigator.of(context).popUntil((route) => route.isFirst);
                      },
                      icon: const Icon(Icons.change_circle_outlined),
                      label: const Text('Usar otra técnica'),
                    ),
                    FilledButton.tonalIcon(
                      style: FilledButton.styleFrom(
                        foregroundColor: cs.onPrimaryContainer,
                        backgroundColor: cs.primaryContainer,
                        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(10)),
                        padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 10),
                      ),
                      onPressed: () {
                        messenger.clearSnackBars();
                        setState(() {
                          _completedCycles = 0;
                          _controllerText.clear();
                        });
                        _arrancarTanda();
                      },
                      icon: const Icon(Icons.refresh_rounded),
                      label: const Text('Seguir escribiendo'),
                    ),
                  ],
                ),
              ),
            ],
          ),
        ),
      );
  }

void _soltarTexto() {
  final size = MediaQuery.of(context).size;
  setState(() {
    _balloons = List.generate(18, (_) {
      final x = size.width * Random().nextDouble();
      // Empieza fuera de pantalla (abajo)
      final y = size.height + 80 + 80 * Random().nextDouble();
      final s = 56 + 44 * Random().nextDouble();
      return Balloon(start: Offset(x, y), size: s);
    });
  });
  _balloonController.forward(from: 0);
}



  @override
  void dispose() {
    _timer?.cancel();
    _balloonController.dispose();
    _controllerText.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final pal = widget.palette;
    final cs = _colorSchemeFromPalette(pal);

    return PopScope(
      canPop: true,
      onPopInvoked: (didPop) {
        ScaffoldMessenger.of(context).clearSnackBars();
      },
      child: Theme(
        data: ThemeData(colorScheme: cs, useMaterial3: true),
        child: Scaffold(
          backgroundColor: pal.container,
          appBar: AppBar(
            backgroundColor: pal.primary.withAlpha((0.15 * 255).round()),
            foregroundColor: pal.onContainer,
            title: const Text('Técnica 3 — Escribir y soltar'),
            leading: const BackButton(),
          ),
          // ...
body: Stack(
  children: [
    // ⬇️ Reemplaza ResponsiveBody por este bloque
    SingleChildScrollView(
      padding: const EdgeInsets.all(16),
      child: Align(
        alignment: Alignment.topCenter, // << pegado arriba
        child: ConstrainedBox(
          constraints: const BoxConstraints(maxWidth: 720),
          child: Column(
            mainAxisSize: MainAxisSize.min, // no ocupar alto completo
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              const Text(
                'Escribe, sin filtro, todo lo que estás pensando y sintiendo por 3 minutos.',
                style: TextStyle(fontSize: 16),
              ),
              const SizedBox(height: 16),
              ConstrainedBox(
                constraints: const BoxConstraints(minHeight: 160, maxHeight: 240),
                child: Container(
                  padding: const EdgeInsets.all(12),
                  decoration: BoxDecoration(
                    color: Colors.white,
                    borderRadius: BorderRadius.circular(12),
                    border: Border.all(color: cs.outlineVariant.withAlpha((0.5 * 255).round())),
                    boxShadow: const [
                      BoxShadow(
                        blurRadius: 8,
                        offset: Offset(0, 2),
                        color: Color(0x17000000),
                      ),
                    ],
                  ),
                  child: TextField(
                    controller: _controllerText,
                    maxLines: null,
                    expands: true,
                    decoration: const InputDecoration(
                      hintText: 'Empieza a escribir aquí...',
                      border: InputBorder.none,
                    ),
                    style: const TextStyle(fontSize: 16, height: 1.35),
                  ),
                ),
              ),
              const SizedBox(height: 14),
              Align(
                alignment: Alignment.center,
                child: ConstrainedBox(
                  constraints: const BoxConstraints(maxWidth: 480),
                  child: Row(
                    children: [
                      Expanded(
                        child: FilledButton.tonalIcon(
                          onPressed: _soltarTexto,
                          icon: const Icon(Icons.air_rounded),
                          label: const Text('Soltar'),
                          style: FilledButton.styleFrom(
                            padding: const EdgeInsets.symmetric(vertical: 16),
                            textStyle: const TextStyle(
                              fontSize: 16,
                              fontWeight: FontWeight.w800,
                              letterSpacing: .2,
                            ),
                            backgroundColor: pal.primary,
                            foregroundColor: pal.onPrimary,
                            shape: RoundedRectangleBorder(
                              borderRadius: BorderRadius.circular(12),
                            ),
                          ),
                        ),
                      ),
                    ],
                  ),
                ),
              ),
            ],
          ),
        ),
      ),
    ),

    // 🎈 Capa de globos igual que la tuya
    if (_balloons.isNotEmpty)
  Positioned.fill(
    child: IgnorePointer(
      ignoring: true,
      child: AnimatedBuilder(
        animation: _balloonAnim,
        builder: (context, child) {
          final size = MediaQuery.of(context).size; // ✅ corregido
          final t = Curves.easeOut.transform(_balloonAnim.value);

          return Stack(
            clipBehavior: Clip.none, // permite dibujar fuera del Stack
            children: _balloons.map((b) {
              final travel = size.height + 220; // suben suficiente para salir
              final top = b.start.dy - travel * t; // movimiento hacia arriba
              final drift = 16 * math.sin((t * 2 * math.pi) + b.start.dx); // deriva opcional
              final left = (b.start.dx + drift).clamp(0.0, size.width - b.size);

              final opacity = (1.0 - t).clamp(0.0, 1.0); // fade out
              final scale = 1.0 - 0.2 * t;                // encoge un poco al subir

              return Positioned(
                top: top,
                left: left,
                child: Opacity(
                  opacity: opacity,
                  child: Transform.scale(
                    scale: scale,
                    child: Image.asset(
                      'images/globo.png',
                      width: b.size,
                      fit: BoxFit.contain,
                    ),
                  ),
                ),
              );
            }).toList(),
          );
        },
      ),
    ),
  ),

  
  ],
),
// ...

        ),
      ),
    );
  }
}

/// ==================================
///  TÉCNICA 4 — Movilización breve
/// ==================================
class Tecnica4 extends StatefulWidget {
  const Tecnica4({Key? key, required this.palette}) : super(key: key);
  final TechniquePalette palette;

  @override
  State<Tecnica4> createState() => _Tecnica4State();
}

class _Tecnica4State extends State<Tecnica4> {
  int _currentStep = 0;
  int _runs = 0;
  static const int _targetRuns = 2;

  final FlutterTts _tts = FlutterTts();
  bool _isSpeaking = false;

  final List<Map<String, dynamic>> _steps = const [
    {'icon': Icons.accessibility_new, 'title': 'Ponte de pie', 'subtitle': 'Prepárate para moverte'},
    {'icon': Icons.directions_run, 'title': 'Marcha rápida', 'subtitle': '30 segundos o jumping jacks suaves'},
    {'icon': Icons.self_improvement, 'title': 'Respira profundo', 'subtitle': 'Detente y respira profundo'},
    {'icon': Icons.accessibility, 'title': 'Estiramiento', 'subtitle': 'Brazos arriba y exhala lento'},
    {'icon': Icons.repeat, 'title': 'Repite', 'subtitle': 'La secuencia 2 veces'},
  ];

  @override
  void initState() {
    super.initState();
    _initTTS();
    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (mounted) _speakCurrent();
    });
  }

  ColorScheme _colorSchemeFromPalette(TechniquePalette p) {
    return ColorScheme.fromSeed(
      seedColor: p.primary,
      brightness: Brightness.light,
      primary: p.primary,
      onPrimary: p.onPrimary,
      primaryContainer: p.container,
      onPrimaryContainer: p.onContainer,
      onSurface: p.onContainer,
    );
  }

  Future<void> _initTTS() async {
    await _tts.setLanguage('es-EC');
    await _tts.setSpeechRate(0.45);
    await _tts.setPitch(1.0);
    _tts.setCompletionHandler(() {
      if (mounted) setState(() => _isSpeaking = false);
    });
    _tts.setCancelHandler(() {
      if (mounted) setState(() => _isSpeaking = false);
    });
  }

  Future<void> _speakCurrent() async {
    final step = _steps[_currentStep];
    final text = '${step['title']}. ${step['subtitle']}';
    setState(() => _isSpeaking = true);
    await _tts.stop();
    await _tts.speak(text);
  }

  Future<void> _toggleSpeak() async {
    if (_isSpeaking) {
      await _tts.stop();
      if (mounted) setState(() => _isSpeaking = false);
    } else {
      await _speakCurrent();
    }
  }

  Future<void> _nextStep() async {
  if (_currentStep < _steps.length - 1) {
    setState(() => _currentStep++);
    // Lee el nuevo paso después del rebuild
    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (mounted) _speakCurrent();
    });
    return;
  }

  // Terminaste una vuelta
  setState(() => _runs += 1);

  final cs = _colorSchemeFromPalette(widget.palette);

  if (_runs < _targetRuns) {
    // Reinicia para la 2da vuelta
    setState(() => _currentStep = 0);

    // 👇 Diálogo en lugar de SnackBar
    if (!mounted) return;
    await showDialog<void>(
      context: context,
      barrierDismissible: true,
      builder: (ctx) => AlertDialog(
        backgroundColor: cs.surface,
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
        title: Text('¡Vamos 1/2! 🎯', style: TextStyle(color: cs.onSurface)),
        content: Text(
          '¡Muy bien! Falta una vuelta más, cuando estés listo pulsa Continuar.',
          style: TextStyle(color: cs.onSurfaceVariant, height: 1.3),
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.of(ctx).pop(),
            child: Text('Continuar', style: TextStyle(color: cs.primary)),
          ),
        ],
      ),
    );

    // Reproduce la indicación del nuevo paso tras cerrar el diálogo
    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (mounted) _speakCurrent();
    });
  } else {
    _mostrarSnackFinal(); // si quieres también lo paso a diálogo, dime y te lo dejo listo
  }
}


  void _mostrarSnackFinal() {
    final cs = _colorSchemeFromPalette(widget.palette);
    final messenger = ScaffoldMessenger.of(context);
    messenger
      ..clearSnackBars()
      ..showSnackBar(
        SnackBar(
          duration: const Duration(seconds: 6),
          behavior: SnackBarBehavior.floating,
          backgroundColor: cs.surfaceContainerHighest.withOpacity(0.98),
          shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(14)),
          margin: const EdgeInsets.symmetric(horizontal: 16, vertical: 12),
          content: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              Text('¡Listo! ¿Qué te gustaría hacer?', textAlign: TextAlign.center,
                  style: TextStyle(color: cs.onSurface, fontWeight: FontWeight.w700)),
              const SizedBox(height: 10),
              Row(
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  TextButton(
                    style: TextButton.styleFrom(foregroundColor: cs.primary),
                    onPressed: () {
                      messenger.hideCurrentSnackBar();
                      Navigator.of(context).popUntil((r) => r.isFirst);
                    },
                    child: const Text('Usar otra técnica'),
                  ),
                  const SizedBox(width: 12),
                  FilledButton.tonal(
                    style: FilledButton.styleFrom(
                      backgroundColor: cs.primaryContainer,
                      foregroundColor: cs.onPrimaryContainer,
                    ),
                    onPressed: () {
                      messenger.hideCurrentSnackBar();
                      setState(() {
                        _runs = 0;
                        _currentStep = 0;
                      });
                      WidgetsBinding.instance.addPostFrameCallback((_) {
                        if (mounted) _speakCurrent();
                      });
                    },
                    child: const Text('Repetir'),
                  ),
                ],
              ),
            ],
          ),
        ),
      );
  }

  @override
  void dispose() {
    _tts.stop();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final pal = widget.palette;
    final cs = _colorSchemeFromPalette(pal);
    final step = _steps[_currentStep];

    return PopScope(
      canPop: true,
      onPopInvoked: (didPop) => ScaffoldMessenger.of(context).clearSnackBars(),
      child: Theme(
        data: ThemeData(colorScheme: cs, useMaterial3: true),
        child: Scaffold(
          backgroundColor: pal.container,
          appBar: AppBar(
            title: const Text('Técnica 4 — Movilización'),
            backgroundColor: pal.primary.withOpacity(.12),
            foregroundColor: pal.onContainer,
            elevation: 0,
            leading: const BackButton(),
            actions: [
              IconButton.filledTonal(
                tooltip: _isSpeaking ? 'Detener audio' : 'Reproducir audio',
                onPressed: _toggleSpeak,
                icon: Icon(_isSpeaking ? Icons.stop : Icons.volume_up),
                style: ButtonStyle(
                  backgroundColor: WidgetStatePropertyAll(pal.container),
                  foregroundColor: WidgetStatePropertyAll(pal.onContainer),
                ),
              ),
            ],
          ),
          body: ResponsiveBody(
            padding: const EdgeInsets.all(16),
            child: Column(
              mainAxisAlignment: MainAxisAlignment.center,
              children: [
                AnimatedSwitcher(
                  duration: const Duration(milliseconds: 500),
                  transitionBuilder: (child, animation) =>
                      ScaleTransition(scale: animation, child: child),
                  child: Card(
                    key: ValueKey<int>(_currentStep),
                    shape: RoundedRectangleBorder(
                      borderRadius: BorderRadius.circular(16),
                      side: BorderSide(color: pal.primary.withOpacity(.25)),
                    ),
                    elevation: 6,
                    color: Colors.white,
                    child: Padding(
                      padding: const EdgeInsets.symmetric(vertical: 40, horizontal: 24),
                      child: Column(
                        mainAxisSize: MainAxisSize.min,
                        children: [
                          Icon(step['icon'] as IconData, size: 60, color: pal.onContainer),
                          const SizedBox(height: 20),
                          Text(step['title'] as String,
                              style: TextStyle(
                                fontSize: 24,
                                fontWeight: FontWeight.w800,
                                color: pal.onContainer,
                                letterSpacing: .2,
                              ),
                              textAlign: TextAlign.center),
                          const SizedBox(height: 12),
                          Row(
                            mainAxisSize: MainAxisSize.min,
                            crossAxisAlignment: CrossAxisAlignment.center,
                            children: [
                              Flexible(
                                child: Text(step['subtitle'] as String,
                                    style: TextStyle(
                                      fontSize: 16,
                                      color: pal.onContainer.withOpacity(.85),
                                    ),
                                    textAlign: TextAlign.center),
                              ),
                              const SizedBox(width: 8),
                              IconButton.filledTonal(
                                tooltip: _isSpeaking ? 'Detener audio' : 'Reproducir audio',
                                onPressed: _toggleSpeak,
                                icon: Icon(_isSpeaking ? Icons.stop : Icons.volume_up),
                                style: ButtonStyle(
                                  backgroundColor: WidgetStatePropertyAll(pal.container),
                                  foregroundColor: WidgetStatePropertyAll(pal.onContainer),
                                ),
                              ),
                            ],
                          ),
                        ],
                      ),
                    ),
                  ),
                ),
                const SizedBox(height: 40),
                FilledButton.icon(
                  onPressed: _nextStep,
                  icon: const Icon(Icons.chevron_right_rounded),
                  label: const Text('Siguiente',
                      style: TextStyle(fontSize: 18, fontWeight: FontWeight.w700)),
                  style: FilledButton.styleFrom(
                    backgroundColor: pal.primary,
                    foregroundColor: pal.onPrimary,
                    padding: const EdgeInsets.symmetric(horizontal: 40, vertical: 14),
                    shape: RoundedRectangleBorder(
                      borderRadius: BorderRadius.circular(12),
                    ),
                  ),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}

// ==================================
//  TÉCNICA 5 — Visualización calmante
// ==================================
class Tecnica5 extends StatefulWidget {
  const Tecnica5({super.key, required this.palette});
  final TechniquePalette palette; // asumo que ya existe en tu proyecto

  @override
  State<Tecnica5> createState() => _Tecnica5State();
}

class _Tecnica5State extends State<Tecnica5> with SingleTickerProviderStateMixin {
  final List<Map<String, String>> _steps = const [
    {'title': 'Respira profundo', 'desc': 'Cierra los ojos y respira 3 veces lentamente.', 'icon': '🫁'},
    {'title': 'Imagina tu lugar seguro', 'desc': 'Piensa en un lugar tranquilo: playa, bosque o habitación favorita.', 'icon': '🌴'},
    {'title': 'Usa tus sentidos', 'desc': 'Observa colores, sonidos, texturas y olores de tu lugar seguro.', 'icon': '👀👂👃✋'},
    {'title': 'Mantén la imagen', 'desc': 'Permanece en ese lugar mental 1–2 minutos.', 'icon': '🧘'},
    {'title': 'Frase de calma', 'desc': 'Repite:\n“En este momento estoy a salvo. Todo está bien.”', 'icon': '💬'},
    {'title': 'Regresa al presente', 'desc': 'Abre los ojos lentamente y vuelve aquí y ahora.', 'icon': '👁️'},
  ];

  int _currentStep = 0;

  late final AnimationController _animController = AnimationController(
    vsync: this,
    duration: const Duration(milliseconds: 320),
  );
  late final Animation<double> _scaleIn = CurvedAnimation(
    parent: _animController,
    curve: Curves.easeOutBack,
  );

  // ColorScheme local (derivado de la paleta)
  late final ColorScheme _cs = ColorScheme.fromSeed(
    seedColor: widget.palette.primary,
    brightness: Brightness.light,
    primary: widget.palette.primary,
    onPrimary: widget.palette.onPrimary,
    surface: widget.palette.container,
    onSurface: widget.palette.onContainer,
  );

  @override
  void initState() {
    super.initState();
    _animController.forward();
  }

  @override
  void dispose() {
    _animController.dispose();
    super.dispose();
  }

  void _nextStep() {
    HapticFeedback.lightImpact();
    if (_currentStep < _steps.length - 1) {
      setState(() => _currentStep++);
      _animController..stop()..forward(from: 0);
    } else {
      _showEndDialog();
    }
  }

  Future<void> _showEndDialog() async {
    if (!mounted) return;
    await showDialog<void>(
      context: context,
      barrierDismissible: true,
      builder: (ctx) => AlertDialog(
        backgroundColor: _cs.surface,
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(14)),
        title: Text('¿Te sientes más calmado?', style: TextStyle(color: _cs.onSurface)),
        content: Text('¿Qué te gustaría hacer?', style: TextStyle(color: _cs.onSurfaceVariant)),
        actions: [
          TextButton(
            onPressed: () {
              Navigator.of(ctx).pop();
              Navigator.of(context).popUntil((r) => r.isFirst);
            },
            child: Text('Usar otra técnica', style: TextStyle(color: _cs.primary)),
          ),
          FilledButton.tonal(
            style: FilledButton.styleFrom(
              backgroundColor: _cs.primaryContainer,
              foregroundColor: _cs.onPrimaryContainer,
              shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(10)),
            ),
            onPressed: () {
              Navigator.of(ctx).pop();
              setState(() => _currentStep = 0);
              _animController..stop()..forward(from: 0);
            },
            child: const Text('Repetir'),
          ),
        ],
      ),
    );
  }

  Widget _buildDots() {
    return Row(
      mainAxisAlignment: MainAxisAlignment.center,
      children: List.generate(_steps.length, (i) {
        final active = i == _currentStep;
        return AnimatedContainer(
          duration: const Duration(milliseconds: 220),
          curve: Curves.easeOut,
          margin: const EdgeInsets.symmetric(horizontal: 4),
          height: 8,
          width: active ? 20 : 8,
          decoration: BoxDecoration(
            color: active ? _cs.primary : _cs.outlineVariant,
            borderRadius: BorderRadius.circular(10),
          ),
        );
      }),
    );
  }

  Widget _stepContent(Map<String, String> step) {
    final body = Column(
      key: ValueKey(step['title']),
      mainAxisAlignment: MainAxisAlignment.center,
      children: [
        Text(step['icon'] ?? '', style: const TextStyle(fontSize: 56)),
        const SizedBox(height: 20),
        Text(
          step['title'] ?? '',
          textAlign: TextAlign.center,
          style: TextStyle(
            fontSize: 24,
            fontWeight: FontWeight.w800,
            color: _cs.primary,
            letterSpacing: 0.2,
          ),
        ),
        const SizedBox(height: 12),
        Text(
          step['desc'] ?? '',
          textAlign: TextAlign.center,
          style: TextStyle(fontSize: 16, color: _cs.onSurfaceVariant, height: 1.35),
        ),
      ],
    );

    // Si la altura útil es pequeña, permite scroll del contenido del paso
    return LayoutBuilder(
      builder: (context, c) {
        final isShort = c.maxHeight < 360;
        final wrapped = ScaleTransition(scale: _scaleIn, child: body);
        if (isShort) {
          return SingleChildScrollView(
            child: Padding(padding: const EdgeInsets.symmetric(vertical: 8), child: wrapped),
          );
        }
        return wrapped;
      },
    );
  }

  // Construye la columna principal. Con `withExpanded = true` el contenido crece y centra.
  Widget _mainColumn({required bool withExpanded}) {
    final step = _steps[_currentStep];

    final content = AnimatedSwitcher(
      duration: const Duration(milliseconds: 280),
      switchInCurve: Curves.easeOut,
      switchOutCurve: Curves.easeIn,
      transitionBuilder: (child, anim) => ScaleTransition(
        scale: Tween<double>(begin: 0.95, end: 1).animate(anim),
        child: FadeTransition(opacity: anim, child: child),
      ),
      child: Semantics(
        key: ValueKey(_currentStep),
        label: '${step['title']}: ${step['desc']}. Paso ${_currentStep + 1} de ${_steps.length}',
        child: _stepContent(step),
      ),
    );

    return Column(
      children: [
        _buildDots(),
        const SizedBox(height: 12),
        ClipRRect(
          borderRadius: BorderRadius.circular(8),
          child: LinearProgressIndicator(
            value: (_currentStep + 1) / _steps.length,
            backgroundColor: _cs.surfaceContainerHighest,
            color: _cs.primary,
            minHeight: 6,
          ),
        ),
        SizedBox(height: withExpanded ? 32 : 20),
        if (withExpanded) Expanded(child: content) else content,
        const SizedBox(height: 16),
        SizedBox(
          width: double.infinity,
          height: 60,
          child: ElevatedButton.icon(
            icon: Icon(_currentStep < _steps.length - 1 ? Icons.arrow_forward_rounded : Icons.check_rounded),
            label: Text(_currentStep < _steps.length - 1 ? 'Siguiente' : 'Finalizar'),
            style: ElevatedButton.styleFrom(
              padding: const EdgeInsets.symmetric(horizontal: 18, vertical: 14),
              backgroundColor: _cs.primary,
              foregroundColor: _cs.onPrimary,
              shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
              textStyle: const TextStyle(fontWeight: FontWeight.w700, letterSpacing: 0.2),
            ),
            onPressed: _nextStep,
          ),
        ),
      ],
    );
  }

  @override
  Widget build(BuildContext context) {
    final pal = widget.palette;

    return Theme(
      data: ThemeData(colorScheme: _cs, useMaterial3: true),
      child: Scaffold(
        appBar: AppBar(
          title: const Text('Técnica de visualización'),
          backgroundColor: pal.primary,
          foregroundColor: pal.onPrimary,
          elevation: 0,
          leading: const BackButton(),
        ),
        body: SafeArea(
          child: PopScope(
            canPop: true,
            onPopInvoked: (didPop) {
              ScaffoldMessenger.of(context).clearSnackBars();
            },
            child: LayoutBuilder(
              builder: (context, constraints) {
                // “Pantalla corta” si está en landscape o la altura útil es pequeña
                final isShort = MediaQuery.of(context).orientation == Orientation.landscape
                    || constraints.maxHeight < 620;

                final inner = Center(
                  child: ConstrainedBox(
                    constraints: const BoxConstraints(maxWidth: 720),
                    child: Padding(
                      padding: const EdgeInsets.fromLTRB(20, 24, 20, 20),
                      child: _mainColumn(withExpanded: !isShort),
                    ),
                  ),
                );

                // En pantallas cortas usamos scroll para evitar overflow
                if (isShort) {
                  return SingleChildScrollView(
                    padding: EdgeInsets.only(
                      bottom: MediaQuery.of(context).viewPadding.bottom + 12,
                    ),
                    child: inner,
                  );
                }
                return inner;
              },
            ),
          ),
        ),
      ),
    );
  }
}




// ==================================
//  TÉCNICA 6 — Autoinstrucción compasiva
//  Versión autocontenida + segura
// ==================================

class Tecnica6 extends StatefulWidget {
  const Tecnica6({super.key, required this.palette});
  final TechniquePalette palette;

  @override
  State<Tecnica6> createState() => _Tecnica6State();
}

class _Tecnica6State extends State<Tecnica6> with SingleTickerProviderStateMixin {
  final List<String> _emociones = const ['Ansioso', 'Triste', 'Abrumado', 'Otra'];
  String? _emocionSel;
  final TextEditingController _emocionCtrl = TextEditingController();

  final List<String> _mensajes = const [
    'Está bien sentir esto. Forma parte del proceso',
    'No tengo que resolver todo ahora mismo.',
    'Ya he superado momentos difíciles antes.',
  ];

  int _currentStep = 0;   // 0..6
  int _mantraCount = 0;   // repeticiones del mantra
  int _sessionCount = 0;  // sesiones completadas
  static const int _targetSessions = 3;

  late final AnimationController _animCtrl = AnimationController(
    vsync: this,
    duration: const Duration(milliseconds: 320),
  );
  late final Animation<double> _scaleIn = CurvedAnimation(
    parent: _animCtrl,
    curve: Curves.easeOutBack,
  );

  // ===== AUDIO =====
  final AudioPlayer _player = AudioPlayer();
  bool _isPlaying = false;

  // Paleta -> ColorScheme local
  late final ColorScheme _cs = ColorScheme.fromSeed(
    seedColor: widget.palette.primary,
    brightness: Brightness.light,
    primary: widget.palette.primary,
    onPrimary: widget.palette.onPrimary,
    surface: widget.palette.container,
    onSurface: widget.palette.onContainer,
  );

  String _assetForStep(int step) {
    final n = (step + 1).clamp(1, 7);
    return 'audio/Audio${n}tecnica6.mp3';
  }

  Future<void> _playForCurrentStep() async {
    final path = _assetForStep(_currentStep);
    try {
      await _player.stop();
      await _player.play(AssetSource(path));
      await _player.setReleaseMode(ReleaseMode.stop);
    } catch (_) {
      if (!mounted) return;
      showDialog<void>(
        context: context,
        builder: (ctx) => AlertDialog(
          backgroundColor: _cs.surface,
          shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(14)),
          title: Text('Audio no disponible', style: TextStyle(color: _cs.onSurface)),
          content: Text('No se pudo reproducir el audio ($path).\nRevisa pubspec.yaml o la ruta.',
              style: TextStyle(color: _cs.onSurfaceVariant)),
          actions: [
            TextButton(
              onPressed: () => Navigator.of(ctx).pop(),
              child: Text('Entendido', style: TextStyle(color: _cs.primary)),
            ),
          ],
        ),
      );
    }
  }

  Future<void> _toggleAudio() async {
    if (_isPlaying) {
      await _player.stop();
      if (mounted) setState(() => _isPlaying = false);
    } else {
      await _playForCurrentStep();
      if (mounted) setState(() => _isPlaying = true);
    }
  }

  Future<void> _stopAudio() async {
    try {
      await _player.stop();
    } finally {
      if (mounted) setState(() => _isPlaying = false);
    }
  }

  @override
  void initState() {
    super.initState();
    _animCtrl.forward();
    _player.onPlayerComplete.listen((_) { if (mounted) setState(() => _isPlaying = false); });
    _player.onPlayerStateChanged.listen((s) { if (mounted) setState(() => _isPlaying = (s == PlayerState.playing)); });
  }

  @override
  void dispose() {
    _emocionCtrl.dispose();
    _animCtrl.dispose();
    _player.stop();
    _player.dispose();
    super.dispose();
  }

  void _nextStep() async {
    HapticFeedback.lightImpact();

    if (_currentStep == 1) {
      final elegido = _emocionSel == 'Otra' ? _emocionCtrl.text.trim() : _emocionSel;
      if (elegido == null || elegido.isEmpty) {
        _showSelectEmotionDialog();
        return;
      }
    }

    await _stopAudio();

    const total = 7; // 0..6
    if (_currentStep < total - 1) {
      setState(() => _currentStep++);
      _animCtrl..stop()..forward(from: 0);
    } else {
      _sessionCount += 1;
      if (_sessionCount < _targetSessions) {
        _resetSessionDialog();
      } else {
        _showEndDialog();
      }
    }
  }

  void _showSelectEmotionDialog() {
    showDialog<void>(
      context: context,
      builder: (ctx) => AlertDialog(
        backgroundColor: _cs.surface,
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
        title: Text('Selecciona una emoción', style: TextStyle(color: _cs.onSurface)),
        content: Text(
          'Para continuar, por favor selecciona o escribe la emoción que estás sintiendo.',
          style: TextStyle(color: _cs.onSurfaceVariant),
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.of(ctx).pop(),
            child: Text('Entendido', style: TextStyle(color: _cs.primary)),
          ),
        ],
      ),
    );
  }

  Future<void> _resetSessionDialog() async {
    await showDialog<void>(
      context: context,
      barrierDismissible: true,
      builder: (ctx) => AlertDialog(
        backgroundColor: _cs.surface,
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
        title: Text('¡Bien hecho! 🎉', style: TextStyle(color: _cs.onSurface)),
        content: Text(
          'Has completado $_sessionCount/$_targetSessions sesiones.\n'
          'Vamos otra vez: cuando estés listo pulsa Continuar.',
          style: TextStyle(color: _cs.onSurfaceVariant, height: 1.3),
          textAlign: TextAlign.center,
        ),
        actions: [
          TextButton(
            onPressed: () {
              Navigator.of(ctx).pop();
              setState(() {
                _currentStep = 0;
                _mantraCount = 0;
                _emocionSel = null;
                _emocionCtrl.clear();
              });
              _animCtrl..stop()..forward(from: 0);
            },
            child: Text('Continuar', style: TextStyle(color: _cs.primary)),
          ),
        ],
      ),
    );
  }

  void _showEndDialog() {
    showDialog<void>(
      context: context,
      builder: (ctx) => AlertDialog(
        backgroundColor: _cs.surface,
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
        title: Text('¡Bien! 🌸', style: TextStyle(color: _cs.onSurface)),
        content: Text('¿Deseas hacer algo más?', style: TextStyle(color: _cs.onSurfaceVariant)),
        actions: [
          TextButton(
            onPressed: () {
              Navigator.of(ctx).pop();
              Navigator.of(context).popUntil((r) => r.isFirst);
            },
            child: Text('Usar otra técnica', style: TextStyle(color: _cs.primary)),
          ),
          FilledButton.tonal(
            style: FilledButton.styleFrom(
              backgroundColor: _cs.primaryContainer,
              foregroundColor: _cs.onPrimaryContainer,
            ),
            onPressed: () {
              Navigator.of(ctx).pop();
              setState(() {
                _currentStep = 0;
                _mantraCount = 0;
                _emocionSel = null;
                _emocionCtrl.clear();
                _sessionCount = 0;
              });
              _animCtrl..stop()..forward(from: 0);
            },
            child: const Text('Repetir'),
          ),
        ],
      ),
    );
  }

  Widget _buildDots() {
    const total = 7;
    return Row(
      mainAxisAlignment: MainAxisAlignment.center,
      children: List.generate(total, (i) {
        final active = i == _currentStep;
        return AnimatedContainer(
          duration: const Duration(milliseconds: 200),
          margin: const EdgeInsets.symmetric(horizontal: 4),
          height: 8,
          width: active ? 20 : 8,
          decoration: BoxDecoration(
            color: active ? _cs.primary : _cs.outlineVariant,
            borderRadius: BorderRadius.circular(10),
          ),
        );
      }),
    );
  }

  // ---- contenido por paso ----
  Widget _contenidoPaso() {
    switch (_currentStep) {
      case 0:
        return _PasoBase(
          icon: '🤲',
          title: 'Pon tu mano en el pecho',
          desc: 'Siente el contacto y el ritmo de tu respiración. Date permiso para pausar.',
          pal: _cs,
          scaleIn: _scaleIn,
          isPlaying: _isPlaying,
          onToggleAudio: _toggleAudio,
        );
      case 1:
        return _PasoEmocion(
          pal: _cs,
          emociones: _emociones,
          emocionSel: _emocionSel,
          onChange: (v) => setState(() => _emocionSel = v),
          showOtra: _emocionSel == 'Otra',
          ctrl: _emocionCtrl,
          scaleIn: _scaleIn,
          isPlaying: _isPlaying,
          onToggleAudio: _toggleAudio,
        );
      case 2:
        return _PasoBase(
          icon: '💭',
          title: 'Dilo en voz alta',
          desc: _mensajes[0],
          pal: _cs,
          scaleIn: _scaleIn,
          isPlaying: _isPlaying,
          onToggleAudio: _toggleAudio,
        );
      case 3:
        return _PasoBase(
          icon: '🔊',
          title: 'Dilo en voz alta',
          desc: _mensajes[1],
          pal: _cs,
          scaleIn: _scaleIn,
          isPlaying: _isPlaying,
          onToggleAudio: _toggleAudio,
        );
      case 4:
        return _PasoBase(
          icon: '📢',
          title: 'Dilo en voz alta',
          desc: _mensajes[2],
          pal: _cs,
          scaleIn: _scaleIn,
          isPlaying: _isPlaying,
          onToggleAudio: _toggleAudio,
        );
      case 5:
        return _PasoBase(
          icon: '😌',
          title: 'Respira profundo',
          desc: 'Inhala por la nariz y exhala por la boca,\n de forma lenta y suave.',
          pal: _cs,
          scaleIn: _scaleIn,
          isPlaying: _isPlaying,
          onToggleAudio: _toggleAudio,
        );
      case 6:
        return _PasoMantra(
          pal: _cs,
          count: _mantraCount,
          onRepeat: () {
            HapticFeedback.selectionClick();
            setState(() => _mantraCount = (_mantraCount + 1).clamp(0, 3));
            if (_mantraCount >= 3) _showEndDialog();
          },
          scaleIn: _scaleIn,
          isPlaying: _isPlaying,
          onToggleAudio: _toggleAudio,
        );
      default:
        return const SizedBox.shrink();
    }
  }

  // ---- Layout responsivo sin overflows ----
  Widget _mainColumn({required bool withExpanded}) {
    final content = AnimatedSwitcher(
      duration: const Duration(milliseconds: 260),
      switchInCurve: Curves.easeOut,
      switchOutCurve: Curves.easeIn,
      transitionBuilder: (child, anim) => ScaleTransition(
        scale: Tween<double>(begin: 0.97, end: 1).animate(anim),
        child: FadeTransition(opacity: anim, child: child),
      ),
      child: _contenidoPaso(),
    );

    return Column(
      children: [
        _buildDots(),
        const SizedBox(height: 12),
        ClipRRect(
          borderRadius: BorderRadius.circular(8),
          child: LinearProgressIndicator(
            value: (_currentStep + 1) / 7,
            backgroundColor: _cs.surfaceContainerHighest,
            color: _cs.primary,
            minHeight: 6,
          ),
        ),
        SizedBox(height: withExpanded ? 28 : 16),
        if (withExpanded) Expanded(child: content) else content,
        const SizedBox(height: 12),
        SizedBox(
          width: double.infinity,
          height: 56,
          child: FilledButton.icon(
            icon: Icon(_currentStep < 6 ? Icons.arrow_forward_rounded : Icons.check_rounded),
            label: Text(_currentStep < 6 ? 'Siguiente' : 'Finalizar'),
            style: FilledButton.styleFrom(
              backgroundColor: _cs.primary,
              foregroundColor: _cs.onPrimary,
              textStyle: const TextStyle(fontWeight: FontWeight.w700, letterSpacing: 0.2, fontSize: 16),
              shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
            ),
            onPressed: _nextStep,
          ),
        ),
      ],
    );
  }

  @override
  Widget build(BuildContext context) {
    final pal = widget.palette;

    return Theme(
      data: ThemeData(colorScheme: _cs, useMaterial3: true),
      child: Scaffold(
        appBar: AppBar(
          title: const Text('Técnica 6: Autocompasión'),
          backgroundColor: pal.primary,
          foregroundColor: pal.onPrimary,
          elevation: 0,
          leading: const BackButton(),
        ),
        body: SafeArea(
          child: PopScope(
            canPop: true,
            onPopInvoked: (didPop) => ScaffoldMessenger.of(context).clearSnackBars(),
            child: LayoutBuilder(
              builder: (context, constraints) {
                final isShort = MediaQuery.of(context).orientation == Orientation.landscape
                    || constraints.maxHeight < 620;

                final inner = Center(
                  child: ConstrainedBox(
                    constraints: const BoxConstraints(maxWidth: 720),
                    child: Padding(
                      padding: const EdgeInsets.fromLTRB(20, 24, 20, 20),
                      child: _mainColumn(withExpanded: !isShort),
                    ),
                  ),
                );

                if (isShort) {
                  return SingleChildScrollView(
                    padding: EdgeInsets.only(
                      bottom: MediaQuery.of(context).viewPadding.bottom + 12,
                    ),
                    child: inner,
                  );
                }
                return inner;
              },
            ),
          ),
        ),
      ),
    );
  }
}

// =================== WIDGETS AUXILIARES ===================

class _PasoBase extends StatelessWidget {
  final String icon;
  final String title;
  final String desc;
  final ColorScheme pal;
  final Animation<double> scaleIn;
  final bool isPlaying;
  final VoidCallback onToggleAudio;

  const _PasoBase({
    required this.icon,
    required this.title,
    required this.desc,
    required this.pal,
    required this.scaleIn,
    required this.isPlaying,
    required this.onToggleAudio,
  });

  @override
  Widget build(BuildContext context) {
    final body = Column(
      key: ValueKey(title + desc),
      mainAxisAlignment: MainAxisAlignment.center,
      children: [
        Align(
          alignment: Alignment.center,
          child: IconButton.filledTonal(
            tooltip: isPlaying ? 'Detener audio' : 'Reproducir audio',
            onPressed: onToggleAudio,
            icon: Icon(isPlaying ? Icons.stop_rounded : Icons.volume_up_rounded),
          ),
        ),
        const SizedBox(height: 6),
        Text(icon, style: const TextStyle(fontSize: 56)),
        const SizedBox(height: 20),
        Text(
          title,
          textAlign: TextAlign.center,
          style: TextStyle(
            fontSize: 24,
            fontWeight: FontWeight.w800,
            color: pal.primary,
            letterSpacing: 0.2,
          ),
        ),
        const SizedBox(height: 12),
        Text(
          desc,
          textAlign: TextAlign.center,
          style: TextStyle(fontSize: 16, color: pal.onSurfaceVariant, height: 1.35),
        ),
      ],
    );

    // para pantallas muy cortas, permitir scroll del contenido del paso
    return ScaleTransition(
      scale: scaleIn,
      child: LayoutBuilder(
        builder: (context, c) {
          final isShort = c.maxHeight < 360;
          if (isShort) {
            return SingleChildScrollView(
              child: Padding(padding: const EdgeInsets.symmetric(vertical: 8), child: body),
            );
          }
          return body;
        },
      ),
    );
  }
}

class _PasoEmocion extends StatelessWidget {
  final ColorScheme pal;
  final List<String> emociones;
  final String? emocionSel;
  final void Function(String?) onChange;
  final bool showOtra;
  final TextEditingController ctrl;
  final Animation<double> scaleIn;
  final bool isPlaying;
  final VoidCallback onToggleAudio;

  const _PasoEmocion({
    required this.pal,
    required this.emociones,
    required this.emocionSel,
    required this.onChange,
    required this.showOtra,
    required this.ctrl,
    required this.scaleIn,
    required this.isPlaying,
    required this.onToggleAudio,
  });

  @override
  Widget build(BuildContext context) {
    final body = Column(
      key: const ValueKey('emocion'),
      mainAxisAlignment: MainAxisAlignment.center,
      children: [
        Align(
          alignment: Alignment.center,
          child: IconButton.filledTonal(
            tooltip: isPlaying ? 'Detener audio' : 'Reproducir audio',
            onPressed: onToggleAudio,
            icon: Icon(isPlaying ? Icons.stop_rounded : Icons.volume_up_rounded),
          ),
        ),
        const SizedBox(height: 6),
        const Text('😊😢😠🤯', style: TextStyle(fontSize: 45)),
        const SizedBox(height: 20),
        Text(
          'Identifica la emoción que estás sintiendo',
          textAlign: TextAlign.center,
          style: TextStyle(fontSize: 24, fontWeight: FontWeight.w800, color: pal.primary, letterSpacing: 0.2),
        ),
        const SizedBox(height: 12),
        Text(
          'Reconoce: Estoy… (ansioso / triste / abrumado).\n\nElige la que más se acerque.',
          textAlign: TextAlign.center,
          style: TextStyle(fontSize: 16, color: pal.onSurfaceVariant),
        ),
        const SizedBox(height: 20),
        Wrap(
          alignment: WrapAlignment.center,
          spacing: 8,
          runSpacing: 8,
          children: emociones.map((e) {
            final selected = e == emocionSel;
            return ChoiceChip(
              label: Text(e),
              selected: selected,
              onSelected: (_) => onChange(e),
            );
          }).toList(),
        ),
        if (showOtra) ...[
          const SizedBox(height: 16),
          ConstrainedBox(
            constraints: const BoxConstraints(maxWidth: 460),
            child: TextField(
              controller: ctrl,
              textInputAction: TextInputAction.done,
              decoration: InputDecoration(
                hintText: 'Escribe la emoción…',
                filled: true,
                fillColor: pal.surfaceContainerHighest,
                border: OutlineInputBorder(borderRadius: BorderRadius.circular(12)),
              ),
            ),
          ),
        ],
      ],
    );

    return ScaleTransition(
      scale: scaleIn,
      child: LayoutBuilder(
        builder: (context, c) {
          final isShort = c.maxHeight < 420;
          if (isShort) {
            return SingleChildScrollView(
              child: Padding(padding: const EdgeInsets.symmetric(vertical: 8), child: body),
            );
          }
          return body;
        },
      ),
    );
  }
}

class _PasoMantra extends StatelessWidget {
  final ColorScheme pal;
  final int count;
  final VoidCallback onRepeat;
  final Animation<double> scaleIn;
  final bool isPlaying;
  final VoidCallback onToggleAudio;

  const _PasoMantra({
    required this.pal,
    required this.count,
    required this.onRepeat,
    required this.scaleIn,
    required this.isPlaying,
    required this.onToggleAudio,
  });

  @override
  Widget build(BuildContext context) {
    final body = Column(
      key: ValueKey('mantra_$count'),
      mainAxisAlignment: MainAxisAlignment.center,
      children: [
        Align(
          alignment: Alignment.center,
          child: IconButton.filledTonal(
            tooltip: isPlaying ? 'Detener audio' : 'Reproducir audio',
            onPressed: onToggleAudio,
            icon: Icon(isPlaying ? Icons.stop_rounded : Icons.volume_up_rounded),
          ),
        ),
        const SizedBox(height: 6),
        const Text('🌻', style: TextStyle(fontSize: 56)),
        const SizedBox(height: 20),
        Text(
          'Tómate un segundo y di:',
          textAlign: TextAlign.center,
          style: TextStyle(fontSize: 24, fontWeight: FontWeight.w800, color: pal.primary, letterSpacing: 0.2),
        ),
        const SizedBox(height: 12),
        const Text(
          '“Estoy aprendiendo a cuidarme, aquí y ahora.”',
          textAlign: TextAlign.center,
          style: TextStyle(fontSize: 16, height: 1.35),
        ),
        const SizedBox(height: 16),
        FilledButton.icon(onPressed: onRepeat, icon: const Icon(Icons.sync), label: const Text('Repetir la frase')),
        const SizedBox(height: 16),
        Text('Repeticiones: $count / 3',
            style: TextStyle(color: pal.onSurface, fontWeight: FontWeight.w700, letterSpacing: 0.2)),
      ],
    );

    return ScaleTransition(
      scale: scaleIn,
      child: LayoutBuilder(
        builder: (context, c) {
          final isShort = c.maxHeight < 360;
          if (isShort) {
            return SingleChildScrollView(
              child: Padding(padding: const EdgeInsets.symmetric(vertical: 8), child: body),
            );
          }
          return body;
        },
      ),
    );
  }
}


/// ===============================
///  Carrusel circular intro
/// ===============================
class _CircularImageCarousel extends StatefulWidget {
  final List<String> images;
  final double size;
  final Color background;
  final Color? borderColor;
  final Duration interval;

  const _CircularImageCarousel({
    required this.images,
    required this.size,
    required this.background,
    this.borderColor,
    // ignore: unused_element_parameter
    this.interval = const Duration(seconds: 2),
  });

  @override
  State<_CircularImageCarousel> createState() => _CircularImageCarouselState();
}

class _CircularImageCarouselState extends State<_CircularImageCarousel> {
  late final PageController _controller;
  Timer? _timer;
  int _index = 0;

  @override
  void initState() {
    super.initState();
    _controller = PageController();
    if (widget.images.length > 1) {
      _timer = Timer.periodic(widget.interval, (_) {
        _index = (_index + 1) % widget.images.length;
        if (mounted) {
          _controller.animateToPage(
            _index,
            duration: const Duration(milliseconds: 350),
            curve: Curves.easeInOut,
          );
        }
      });
    }
  }

  @override
  void dispose() {
    _timer?.cancel();
    _controller.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final diameter = widget.size;
    return Container(
      width: diameter,
      height: diameter,
      decoration: BoxDecoration(
        color: widget.background,
        shape: BoxShape.circle,
        border: widget.borderColor != null
            ? Border.all(color: widget.borderColor!, width: 1)
            : null,
      ),
      child: ClipOval(
        child: PageView.builder(
          controller: _controller,
          physics: const NeverScrollableScrollPhysics(),
          itemCount: widget.images.isNotEmpty ? widget.images.length : 1,
          itemBuilder: (_, i) {
            final path = widget.images.isNotEmpty ? widget.images[i] : 'images/m2.png';
            return Image.asset(path, fit: BoxFit.cover);
          },
        ),
      ),
    );
  }
}

/// ===============================
///  Helpers
/// ===============================
ColorScheme _colorSchemeFromPalette(TechniquePalette pal) {
  return ColorScheme.fromSeed(
    seedColor: pal.primary,
    brightness: Brightness.light,
    primary: pal.primary,
    onPrimary: pal.onPrimary,
    surface: pal.container,
    onSurface: pal.onContainer,
  );
}
