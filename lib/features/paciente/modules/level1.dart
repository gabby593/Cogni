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

// Paleta (colores reales cuando estén habilitados)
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

/// Modelo (1..5 en el camino; el 6 es el cofre)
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

  // 🔹 POSICIONES PARA PORTRAIT (vertical) - espaciado uniforme
  final List<LevelData> nivelesPortrait = const [
    LevelData(id: 1, x: .18, y: .08, iconPath: 'images/mo1.png'),
    LevelData(id: 2, x: .50, y: .21, iconPath: 'images/mo2.png'),
    LevelData(id: 3, x: .78, y: .34, iconPath: 'images/mo3.png'),
    LevelData(id: 4, x: .56, y: .47, iconPath: 'images/mo4.png'),
    LevelData(id: 5, x: .20, y: .60, iconPath: 'images/mo5.png'),
  ];

  // 🔹 POSICIONES PARA LANDSCAPE (más horizontal) - espaciado uniforme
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
        // set de módulos habilitados (si no hay, queda vacío → todo gris)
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

              // 🔹 Detectar orientación
              final isLandscape = screenW > screenH;

              // 🔹 Dimensiones del canvas con scroll
              final canvasW = isLandscape ? screenW * 2.2 : screenW;
              final canvasH = isLandscape ? screenH : screenH * 1.2;

              // 🔹 Seleccionar posiciones según orientación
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
              const SizedBox(height: 8),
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
                                builder: (_) => ModuleFormPage(
                                  moduleId: id,
                                ),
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

// 🔹 Contenido del mapa separado para mejor organización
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

    // 🔹 Posición del cofre (módulo 6)
    double badgeX = isLandscape ? .88 : .50;
    double badgeY = isLandscape ? .50 : .73;

    double badgeLeft = (canvasW * badgeX) - (badgeSize / 2);
    double badgeTop = (canvasH * badgeY) - (badgeSize / 2);

    badgeLeft = badgeLeft.clamp(kScreenPad, canvasW - badgeSize - kScreenPad);
    badgeTop = badgeTop.clamp(kScreenPad, canvasH - badgeSize - kScreenPad);

    // Camino de huellitas: 1..5 + centro del cofre (6)
    final pathPoints = <Offset>[
      for (final n in niveles) Offset(canvasW * n.x, canvasH * n.y),
      Offset(badgeLeft + badgeSize / 2, badgeTop + badgeSize / 2),
    ];

    final Color pawColor = Theme.of(context).colorScheme.primary;

    final children = <Widget>[
      // Fondo del camino (más claro)
      CustomPaint(
        size: Size(canvasW, canvasH),
        painter: PathRoadPainter(
          points: pathPoints,
          color: pawColor.withOpacity(0.2),
          strokeWidth: 20,
        ),
      ),
      // Línea central del camino (punteada)
      CustomPaint(
        size: Size(canvasW, canvasH),
        painter: DashedPathPainter(
          points: pathPoints,
          color: pawColor,
          strokeWidth: 3,
          dashWidth: 15,
          dashSpace: 10,
        ),
      ),
      // Puntitos decorativos en los bordes
      CustomPaint(
        size: Size(canvasW, canvasH),
        painter: PathDotsPainter(
          points: pathPoints,
          color: pawColor.withOpacity(0.4),
          dotRadius: 2,
          spacing: 25,
          lateralOffset: 8,
        ),
      ),
    ];

    // Botones 1..5 (gris si !enabled)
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

    // ---- Cofre = MÓDULO 6 (gris si está deshabilitado) ----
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
                  child: Image.asset(
                    "images/mo6.png",
                    fit: BoxFit.contain,
                  ),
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

/// Botón circular + etiqueta (gris si está deshabilitado)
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
      children: [circle, const SizedBox(height: 8), label],
    );
  }
}

// ======= Badge circular =======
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

// ======= Painter de camino base (ancho y suave) =======
class PathRoadPainter extends CustomPainter {
  final List<Offset> points;
  final Color color;
  final double strokeWidth;

  PathRoadPainter({
    required this.points,
    required this.color,
    this.strokeWidth = 20,
  });

  @override
  void paint(Canvas canvas, Size size) {
    if (points.length < 2) return;

    final paint = Paint()
      ..color = color
      ..strokeWidth = strokeWidth
      ..style = PaintingStyle.stroke
      ..strokeCap = StrokeCap.round
      ..strokeJoin = StrokeJoin.round;

    final path = Path();
    path.moveTo(points[0].dx, points[0].dy);

    for (int i = 0; i < points.length - 1; i++) {
      final current = points[i];
      final next = points[i + 1];
      final midX = (current.dx + next.dx) / 2;
      final midY = (current.dy + next.dy) / 2;
      path.quadraticBezierTo(current.dx, current.dy, midX, midY);
    }
    
    path.lineTo(points.last.dx, points.last.dy);
    canvas.drawPath(path, paint);
  }

  @override
  bool shouldRepaint(covariant PathRoadPainter old) =>
      old.points != points || old.color != color || old.strokeWidth != strokeWidth;
}

// ======= Painter de línea punteada central =======
class DashedPathPainter extends CustomPainter {
  final List<Offset> points;
  final Color color;
  final double strokeWidth;
  final double dashWidth;
  final double dashSpace;

  DashedPathPainter({
    required this.points,
    required this.color,
    this.strokeWidth = 3,
    this.dashWidth = 15,
    this.dashSpace = 10,
  });

  @override
  void paint(Canvas canvas, Size size) {
    if (points.length < 2) return;

    final paint = Paint()
      ..color = color
      ..strokeWidth = strokeWidth
      ..style = PaintingStyle.stroke
      ..strokeCap = StrokeCap.round;

    for (int i = 0; i < points.length - 1; i++) {
      final path = Path();
      final current = points[i];
      final next = points[i + 1];
      
      path.moveTo(current.dx, current.dy);
      final midX = (current.dx + next.dx) / 2;
      final midY = (current.dy + next.dy) / 2;
      path.quadraticBezierTo(current.dx, current.dy, midX, midY);
      path.lineTo(next.dx, next.dy);

      _drawDashedPath(canvas, path, paint);
    }
  }

  void _drawDashedPath(Canvas canvas, Path path, Paint paint) {
    final metric = path.computeMetrics().first;
    double distance = 0;

    while (distance < metric.length) {
      final start = metric.getTangentForOffset(distance)?.position;
      distance += dashWidth;
      final end = metric.getTangentForOffset(distance)?.position;

      if (start != null && end != null) {
        canvas.drawLine(start, end, paint);
      }
      distance += dashSpace;
    }
  }

  @override
  bool shouldRepaint(covariant DashedPathPainter old) =>
      old.points != points ||
      old.color != color ||
      old.strokeWidth != strokeWidth ||
      old.dashWidth != dashWidth ||
      old.dashSpace != dashSpace;
}

// ======= Painter de puntos decorativos en los bordes =======
class PathDotsPainter extends CustomPainter {
  final List<Offset> points;
  final Color color;
  final double dotRadius;
  final double spacing;
  final double lateralOffset;

  PathDotsPainter({
    required this.points,
    required this.color,
    this.dotRadius = 2,
    this.spacing = 25,
    this.lateralOffset = 8,
  });

  @override
  void paint(Canvas canvas, Size size) {
    if (points.length < 2) return;

    final paint = Paint()
      ..color = color
      ..style = PaintingStyle.fill;

    for (int i = 0; i < points.length - 1; i++) {
      final path = Path();
      final current = points[i];
      final next = points[i + 1];
      
      path.moveTo(current.dx, current.dy);
      final midX = (current.dx + next.dx) / 2;
      final midY = (current.dy + next.dy) / 2;
      path.quadraticBezierTo(current.dx, current.dy, midX, midY);
      path.lineTo(next.dx, next.dy);

      final metric = path.computeMetrics().first;
      double distance = 0;

      while (distance < metric.length) {
        final tangent = metric.getTangentForOffset(distance);
        if (tangent != null) {
          final pos = tangent.position;
          final angle = tangent.angle;
          
          // Punto a la izquierda
          final leftX = pos.dx + math.cos(angle + math.pi / 2) * lateralOffset;
          final leftY = pos.dy + math.sin(angle + math.pi / 2) * lateralOffset;
          canvas.drawCircle(Offset(leftX, leftY), dotRadius, paint);
          
          // Punto a la derecha
          final rightX = pos.dx + math.cos(angle - math.pi / 2) * lateralOffset;
          final rightY = pos.dy + math.sin(angle - math.pi / 2) * lateralOffset;
          canvas.drawCircle(Offset(rightX, rightY), dotRadius, paint);
        }
        distance += spacing;
      }
    }
  }

  @override
  bool shouldRepaint(covariant PathDotsPainter old) =>
      old.points != points ||
      old.color != color ||
      old.dotRadius != dotRadius ||
      old.spacing != spacing ||
      old.lateralOffset != lateralOffset;
}

// ======= Painter de líneas suaves (YA NO SE USA) =======
class PathLinePainter extends CustomPainter {
  final List<Offset> points;
  final Color color;
  final double strokeWidth;
  final double offsetY;

  PathLinePainter({
    required this.points,
    required this.color,
    this.strokeWidth = 4,
    this.offsetY = 0,
  });

  @override
  void paint(Canvas canvas, Size size) {
    if (points.length < 2) return;

    final paint = Paint()
      ..color = color
      ..strokeWidth = strokeWidth
      ..style = PaintingStyle.stroke
      ..strokeCap = StrokeCap.round
      ..strokeJoin = StrokeJoin.round;

    final path = Path();
    
    // Ajustar puntos si hay offset (para sombra)
    final adjustedPoints = offsetY != 0
        ? points.map((p) => Offset(p.dx, p.dy + offsetY)).toList()
        : points;

    path.moveTo(adjustedPoints[0].dx, adjustedPoints[0].dy);

    // Crear curvas suaves entre puntos
    for (int i = 0; i < adjustedPoints.length - 1; i++) {
      final current = adjustedPoints[i];
      final next = adjustedPoints[i + 1];
      
      // Punto medio para la curva
      final midX = (current.dx + next.dx) / 2;
      final midY = (current.dy + next.dy) / 2;
      
      // Crear curva cuadrática suave
      path.quadraticBezierTo(current.dx, current.dy, midX, midY);
    }
    
    // Conectar al último punto
    final lastPoint = adjustedPoints.last;
    path.lineTo(lastPoint.dx, lastPoint.dy);

    canvas.drawPath(path, paint);
  }

  @override
  bool shouldRepaint(covariant PathLinePainter old) =>
      old.points != points ||
      old.color != color ||
      old.strokeWidth != strokeWidth ||
      old.offsetY != offsetY;
}

// ======= Painter de huellitas (YA NO SE USA) =======
class PawInlinePathPainter extends CustomPainter {
  final List<Offset> points;
  final Color color;
  final double stepSpacing;
  final double iconSize;
  final double tiltAngle;
  final bool smooth;
  final double lateralShift;
  final bool sideLeft;
  final double edgeSkip;
  final bool lockOrientation;
  final double fixedAngle;

  PawInlinePathPainter({
    required this.points,
    this.color = const Color(0xFF424242),
    this.stepSpacing = 24,
    this.iconSize = 18,
    this.tiltAngle = .28,
    this.smooth = true,
    this.lateralShift = 12,
    this.sideLeft = true,
    this.edgeSkip = 16,
    this.lockOrientation = true,
    this.fixedAngle = -math.pi / 6,
  });

  Path _segmentPath(Offset a, Offset b) {
    if (!smooth)
      return Path()
        ..moveTo(a.dx, a.dy)
        ..lineTo(b.dx, b.dy);
    final mid = Offset((a.dx + b.dx) / 2, (a.dy + b.dy) / 2);
    final dir = b - a;
    final len = dir.distance == 0 ? 1.0 : dir.distance;
    final n = Offset(-dir.dy / len, dir.dx / len);
    final control = mid + n * 12;
    return Path()
      ..moveTo(a.dx, a.dy)
      ..quadraticBezierTo(control.dx, control.dy, b.dx, b.dy);
  }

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

    for (int i = 0; i < points.length - 1; i++) {
      final path = _segmentPath(points[i], points[i + 1]);

      for (final metric in path.computeMetrics()) {
        double d = edgeSkip;
        final maxLen = metric.length - edgeSkip;

        while (d < maxLen) {
          final pos = metric.getTangentForOffset(d);
          if (pos == null) break;

          final theta = pos.angle;

          final nx = -math.sin(theta);
          final ny = math.cos(theta);
          final sign = sideLeft ? 1.0 : -1.0;

          final tp = TextPainter(
            text: TextSpan(text: char, style: textStyle),
            textDirection: TextDirection.ltr,
          )..layout();

          canvas.save();
          canvas.translate(
            pos.position.dx + nx * lateralShift * sign,
            pos.position.dy + ny * lateralShift * sign,
          );

          final angle = lockOrientation ? fixedAngle : (theta + tiltAngle);
          canvas.rotate(angle);

          canvas.translate(-tp.width / 2, -tp.height / 2);
          tp.paint(canvas, Offset.zero);
          canvas.restore();

          d += stepSpacing;
        }
      }
    }
  }

  @override
  bool shouldRepaint(covariant PawInlinePathPainter old) =>
      old.points != points ||
      old.color != color ||
      old.stepSpacing != stepSpacing ||
      old.iconSize != iconSize ||
      old.tiltAngle != tiltAngle ||
      old.smooth != smooth ||
      old.lateralShift != lateralShift ||
      old.sideLeft != sideLeft ||
      old.edgeSkip != edgeSkip ||
      old.lockOrientation != lockOrientation ||
      old.fixedAngle != fixedAngle;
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