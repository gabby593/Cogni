import 'dart:math' as math;
import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:flutter/material.dart';
import 'package:font_awesome_flutter/font_awesome_flutter.dart';
import 'package:login/features/paciente/modules/module_formulario_page.dart';
import 'package:login/services/modulos_service.dart';
import 'package:login/utils/theme.dart';

// --- Constantes de layout ---
const double kModuleSize = 100;
const double kLabelWidth = 120;
const double kScreenPad = 12;

// Paleta de colores
class AppPalette {
  static const moduleColors = <Color>[
    Color(0xFF81D4FA),
    Color(0xFFA5D6A7),
    Color(0xFFFFAB91),
    Color(0xFFCE93D8),
    Color(0xFF90CAF9),
    Color(0xFFFFCC80),
  ];
}

// Nombres visibles
const List<String> _nombresModulos = [
  'Entiende tu mente',
  'Atrapa tus pensamientos',
  'Piensa diferente',
  'Da el siguiente paso',
  'Mira tu progreso',
  'Lleva tus herramientas',
];

String _tituloModulo(int id) {
  final i = id - 1;
  if (i >= 0 && i < _nombresModulos.length) return _nombresModulos[i];
  return 'Módulo $id';
}

// Modelo de nivel
class LevelData {
  final int id; // 1..5
  final double x; // 0..1
  final double y; // 0..1
  final String iconPath;

  const LevelData({
    required this.id,
    required this.x,
    required this.y,
    required this.iconPath,
  });

  Color get color => AppPalette.moduleColors[(id - 1).clamp(0, 5)];
}

class LevelMapPage extends StatelessWidget {
  LevelMapPage({super.key});

  final _svc = ModulesService();

  final List<LevelData> nivelesPortrait = const [
    LevelData(id: 1, x: .18, y: .08, iconPath: 'images/mo1.png'),
    LevelData(id: 2, x: .50, y: .21, iconPath: 'images/mo2.png'),
    LevelData(id: 3, x: .78, y: .34, iconPath: 'images/mo3.png'),
    LevelData(id: 4, x: .56, y: .47, iconPath: 'images/mo4.png'),
    LevelData(id: 5, x: .20, y: .60, iconPath: 'images/mo5.png'),
  ];

  final List<LevelData> nivelesLandscape = const [
    LevelData(id: 1, x: .10, y: .22, iconPath: 'images/mo1.png'),
    LevelData(id: 2, x: .25, y: .36, iconPath: 'images/mo2.png'),
    LevelData(id: 3, x: .42, y: .50, iconPath: 'images/mo3.png'),
    LevelData(id: 4, x: .59, y: .36, iconPath: 'images/mo4.png'),
    LevelData(id: 5, x: .74, y: .22, iconPath: 'images/mo5.png'),
  ];

  @override
  Widget build(BuildContext context) {
    final uid = FirebaseAuth.instance.currentUser?.uid;
    if (uid == null) {
      return const Scaffold(
        body: Center(child: Text('Inicia sesión para ver tus módulos')),
      );
    }

    return StreamBuilder<QuerySnapshot<Map<String, dynamic>>>(
      stream: _svc.modules$(uid),
      builder: (ctx, snap) {
        final enabledIds = <int>{};
        if (snap.hasData) {
          for (final d in snap.data!.docs) {
            final id = int.tryParse(d.id);
            if (id != null && (d.data()['enabled'] == true)) {
              enabledIds.add(id);
            }
          }
        }

        return Scaffold(
          appBar: AppBar(title: const Text('Mapa de módulos')),
          body: LayoutBuilder(
            builder: (context, constraints) {
              final screenW = constraints.maxWidth;
              final screenH = constraints.maxHeight;
              final isLandscape = screenW > screenH;
              final canvasW = isLandscape ? screenW * 2.2 : screenW;
              final canvasH = isLandscape ? screenH : screenH * 1.2;
              final niveles = isLandscape ? nivelesLandscape : nivelesPortrait;

              return SingleChildScrollView(
                scrollDirection: isLandscape ? Axis.horizontal : Axis.vertical,
                child: SizedBox(
                  width: canvasW,
                  height: canvasH,
                  child: _MapContent(
                    niveles: niveles,
                    enabledIds: enabledIds,
                    canvasW: canvasW,
                    canvasH: canvasH,
                    isLandscape: isLandscape,
                    onTapModule: (id, enabled) =>
                        _abrirModalNivel(context, id, enabled),
                  ),
                ),
              );
            },
          ),
        );
      },
    );
  }

  void _abrirModalNivel(BuildContext context, int id, bool enabled) {
    showDialog(
      context: context,
      builder: (context) => Dialog(
        insetPadding: const EdgeInsets.all(16),
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
        child: Padding(
          padding: const EdgeInsets.all(20),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(
                _tituloModulo(id),
                style: Theme.of(context).textTheme.titleLarge,
              ),
              const SizedBox(height: 10),
              Text('Lección $id de ${_nombresModulos.length}'),
              const SizedBox(height: 20),
              Center(
                child: SizedBox(
                  width: 260,
                  child: FilledButton(
                    style: FilledButton.styleFrom(
                      backgroundColor: Styles.colorUno,
                      padding: const EdgeInsets.symmetric(vertical: 14),
                      shape: RoundedRectangleBorder(
                        borderRadius: BorderRadius.circular(12),
                      ),
                    ),
                    onPressed: enabled
                        ? () {
                            Navigator.pop(context);
                            Navigator.push(
                              context,
                              MaterialPageRoute(
                                builder: (_) => ModuleFormPage(moduleId: id),
                              ),
                            );
                          }
                        : null,
                    child: const Text(
                      'Empezar mi lección',
                      style: TextStyle(
                        fontSize: 16,
                        fontWeight: FontWeight.bold,
                        color: Colors.white,
                      ),
                    ),
                  ),
                ),
              ),
              if (!enabled) ...[
                const SizedBox(height: 12),
                const Text(
                  'Tu psicólogo aún no habilita este módulo.',
                  style: TextStyle(fontSize: 12, color: Colors.redAccent),
                ),
              ],
            ],
          ),
        ),
      ),
    );
  }
}

class _MapContent extends StatelessWidget {
  final List<LevelData> niveles;
  final Set<int> enabledIds;
  final double canvasW;
  final double canvasH;
  final bool isLandscape;
  final Function(int, bool) onTapModule;

  const _MapContent({
    required this.niveles,
    required this.enabledIds,
    required this.canvasW,
    required this.canvasH,
    required this.isLandscape,
    required this.onTapModule,
  });

  @override
  Widget build(BuildContext context) {
    const double badgeSize = 110;

    double badgeX = isLandscape ? .88 : .50;
    double badgeY = isLandscape ? .50 : .73;

    double badgeLeft = (canvasW * badgeX) - (badgeSize / 2);
    double badgeTop = (canvasH * badgeY) - (badgeSize / 2);
    badgeLeft = badgeLeft.clamp(kScreenPad, canvasW - badgeSize - kScreenPad);
    badgeTop = badgeTop.clamp(kScreenPad, canvasH - badgeSize - kScreenPad);

    final pathPoints = <Offset>[
      for (final n in niveles) Offset(canvasW * n.x, canvasH * n.y),
      Offset(badgeLeft + badgeSize / 2, badgeTop + badgeSize / 2),
    ];

    final Color pawColor = Theme.of(context).colorScheme.primary;

    final children = <Widget>[
      // Huellitas
      CustomPaint(
        size: Size(canvasW, canvasH),
        painter: PawInlinePathPainter(
          points: pathPoints,
          color: pawColor,
          stepSpacing: 30,
          iconSize: 22,
        ),
      ),
    ];

    // Botones de módulos 1..5
    for (final nivel in niveles) {
      final colWidth = math.max(kModuleSize, kLabelWidth);
      double left = (canvasW * nivel.x) - colWidth / 2;
      left = left.clamp(kScreenPad, canvasW - colWidth - kScreenPad);
      double top = (canvasH * nivel.y) - kModuleSize / 2;
      top = top.clamp(kScreenPad, canvasH - kModuleSize - kScreenPad);

      final isEnabled = enabledIds.contains(nivel.id);

      children.add(
        Positioned(
          left: left,
          top: top,
          child: SizedBox(
            width: colWidth,
            child: _NivelButton(
              id: nivel.id,
              iconPath: nivel.iconPath,
              colorEnabled: nivel.color,
              enabled: isEnabled,
              onTap: () => onTapModule(nivel.id, isEnabled),
            ),
          ),
        ),
      );
    }

    // Cofre módulo 6
    final badgeEnabled = enabledIds.contains(6);
    final badgeBaseColor =
        badgeEnabled ? AppPalette.moduleColors[5] : Colors.grey;

    children.add(
      Positioned(
        left: badgeLeft,
        top: badgeTop,
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            GestureDetector(
              onTap: badgeEnabled ? () => onTapModule(6, true) : null,
              child: Opacity(
                opacity: badgeEnabled ? 1.0 : 0.35,
                child: CircularBadge(
                  color: badgeBaseColor,
                  size: badgeSize,
                  padding: 16,
                  child: Image.asset("images/mo6.png", fit: BoxFit.contain),
                ),
              ),
            ),
            const SizedBox(height: 8),
            SizedBox(
              width: kLabelWidth + 10,
              child: Text(
                _tituloModulo(6),
                textAlign: TextAlign.center,
                maxLines: 2,
                overflow: TextOverflow.ellipsis,
                style: TextStyle(
                  fontSize: 15,
                  fontWeight: FontWeight.w700,
                  color: badgeBaseColor,
                ),
              ),
            ),
          ],
        ),
      ),
    );

    return Stack(fit: StackFit.expand, children: children);
  }
}

class _NivelButton extends StatelessWidget {
  final int id;
  final String iconPath;
  final Color colorEnabled;
  final bool enabled;
  final VoidCallback onTap;

  const _NivelButton({
    required this.id,
    required this.iconPath,
    required this.colorEnabled,
    required this.enabled,
    required this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    final base = enabled ? colorEnabled : Colors.grey;
    final light = _tint(base, .18);
    final dark = _shade(base, .16);

    final circle = GestureDetector(
      onTap: enabled ? onTap : null,
      child: Opacity(
        opacity: enabled ? 1.0 : 0.35,
        child: Container(
          width: kModuleSize,
          height: kModuleSize,
          decoration: BoxDecoration(
            shape: BoxShape.circle,
            gradient: LinearGradient(
              begin: Alignment.topLeft,
              end: Alignment.bottomRight,
              colors: [light, dark],
            ),
            boxShadow: [
              BoxShadow(
                color: base.withOpacity(0.35),
                blurRadius: 10,
                offset: const Offset(0, 6),
              ),
            ],
          ),
          child: Padding(
            padding: const EdgeInsets.all(18),
            child: Image.asset(iconPath, fit: BoxFit.contain),
          ),
        ),
      ),
    );

    final label = SizedBox(
      width: kLabelWidth,
      child: Text(
        _tituloModulo(id),
        textAlign: TextAlign.center,
        maxLines: 2,
        overflow: TextOverflow.ellipsis,
        style: TextStyle(
          fontSize: 15,
          fontWeight: FontWeight.w700,
          color: base,
        ),
      ),
    );

    return Column(
      mainAxisSize: MainAxisSize.min,
      children: [circle, const SizedBox(height: 13), label],
    );
  }
}

class CircularBadge extends StatelessWidget {
  final Color color;
  final double size;
  final double padding;
  final Widget child;

  const CircularBadge({
    super.key,
    required this.color,
    required this.size,
    required this.child,
    this.padding = 18,
  });

  @override
  Widget build(BuildContext context) {
    final light = _tint(color, .18);
    final dark = _shade(color, .12);

    return Container(
      width: size,
      height: size,
      decoration: BoxDecoration(
        shape: BoxShape.circle,
        gradient: LinearGradient(
          begin: Alignment.topLeft,
          end: Alignment.bottomRight,
          colors: [light, dark],
        ),
        boxShadow: [
          BoxShadow(
            color: color.withOpacity(0.35),
            blurRadius: 10,
            offset: const Offset(0, 6),
          ),
        ],
      ),
      child: Padding(
        padding: EdgeInsets.all(padding),
        child: Center(child: child),
      ),
    );
  }
}

// ======= Painter de huellitas que sigue módulo a módulo =======
class PawInlinePathPainter extends CustomPainter {
  final List<Offset> points;
  final Color color;
  final double stepSpacing;
  final double iconSize;
  final double lateralShift; // desplazamiento lateral de huellitas

  PawInlinePathPainter({
    required this.points,
    this.color = const Color(0xFF424242),
    this.stepSpacing = 24,
    this.iconSize = 18,
    this.lateralShift = 8,
  });

  @override
  void paint(Canvas canvas, Size size) {
    if (points.length < 2) return;

    final icon = FontAwesomeIcons.shoePrints;
    final char = String.fromCharCode(icon.codePoint);
    final textStyle = TextStyle(
      fontFamily: icon.fontFamily,
      package: icon.fontPackage,
      fontSize: iconSize,
      color: color,
    );

    bool sideLeft = true; // alternar lado de huella

    for (int i = 0; i < points.length - 1; i++) {
      final start = points[i];
      final end = points[i + 1];
      final dir = end - start;
      final len = dir.distance;
      final stepCount = (len / stepSpacing).floor();

      for (int s = 0; s <= stepCount; s++) {
        final t = s / stepCount;
        final pos = Offset(
          start.dx + dir.dx * t,
          start.dy + dir.dy * t,
        );

        // Calcular perpendicular
        final angle = math.atan2(dir.dy, dir.dx);
        final offsetX = lateralShift * math.cos(angle + (sideLeft ? math.pi/2 : -math.pi/2));
        final offsetY = lateralShift * math.sin(angle + (sideLeft ? math.pi/2 : -math.pi/2));

        final tp = TextPainter(
          text: TextSpan(text: char, style: textStyle),
          textDirection: TextDirection.ltr,
        )..layout();

        canvas.save();
        canvas.translate(pos.dx + offsetX - tp.width / 2, pos.dy + offsetY - tp.height / 2);
        canvas.rotate(angle); // rotar en la dirección del camino
        tp.paint(canvas, Offset.zero);
        canvas.restore();

        sideLeft = !sideLeft; // alternar lado
      }
    }
  }

  @override
  bool shouldRepaint(covariant PawInlinePathPainter old) =>
      old.points != points || old.color != color;
}



// ---- Helpers de color ----
Color _tint(Color c, double amount) {
  final r = c.red + ((255 - c.red) * amount).round();
  final g = c.green + ((255 - c.green) * amount).round();
  final b = c.blue + ((255 - c.blue) * amount).round();
  return Color.fromARGB(c.alpha, r, g, b);
}

Color _shade(Color c, double amount) {
  final r = (c.red * (1 - amount)).round();
  final g = (c.green * (1 - amount)).round();
  final b = (c.blue * (1 - amount)).round();
  return Color.fromARGB(c.alpha, r, g, b);
}
