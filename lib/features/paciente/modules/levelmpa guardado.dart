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

  // Posiciones fijas (SOLO 1..5). El 6 es el cofre aparte.
  final List<LevelData> niveles = const [
    LevelData(id: 1, x: .18, y: .08, iconPath: 'images/mo1.png'),
    LevelData(id: 2, x: .50, y: .18, iconPath: 'images/mo2.png'),
    LevelData(id: 3, x: .78, y: .32, iconPath: 'images/mo3.png'),
    LevelData(id: 4, x: .56, y: .51, iconPath: 'images/mo4.png'),
    LevelData(id: 5, x: .20, y: .65, iconPath: 'images/mo5.png'),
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
              final w = constraints.maxWidth;
              final h = constraints.maxHeight;

              // Reserva por barra inferior para que no se superponga el cofre
              final bottomReserve =
                  MediaQuery.of(context).padding.bottom + 76; // ~altura nav bar
              const double badgeSize = 110;

              // Posición del cofre (módulo 6)
              double badgeLeft = (w * .50) - (badgeSize / 2);
              double badgeTop =
                  (h * .80) -
                  (badgeSize / 2); // más arriba que .90 para evitar solape
              badgeLeft = badgeLeft.clamp(
                kScreenPad,
                w - badgeSize - kScreenPad,
              );
              badgeTop = badgeTop.clamp(
                kScreenPad,
                h - badgeSize - bottomReserve,
              );

              // Camino de huellitas: 1..5 + centro del cofre (6)
              final pathPoints = <Offset>[
                for (final n in niveles) Offset(w * n.x, h * n.y),
                Offset(badgeLeft + badgeSize / 2, badgeTop + badgeSize / 2),
              ];

              // const Color pawColor = Color(0xFF424242);
              final Color pawColor = Theme.of(context).colorScheme.primary;

              final children = <Widget>[
                // Halo suave
                CustomPaint(
                  size: Size.infinite,
                  painter: PawInlinePathPainter(
                    points: pathPoints,
                    color: pawColor.withOpacity(0.18),
                    stepSpacing: 24,
                    iconSize: 22,
                    lateralShift: 12,
                    sideLeft: false,
                    lockOrientation: true,
                    fixedAngle: -math.pi / 6 + math.pi,
                  ),
                ),
                // Trazo principal
                CustomPaint(
                  size: Size.infinite,
                  painter: PawInlinePathPainter(
                    points: pathPoints,
                    color: pawColor,
                    stepSpacing: 24,
                    iconSize: 18,
                    lateralShift: 12,
                    sideLeft: false,
                    lockOrientation: true,
                    fixedAngle: -math.pi / 6 + math.pi,
                  ),
                ),
              ];

              // Botones 1..5 (gris si !enabled)
              for (final nivel in niveles) {
                final colWidth = math.max(kModuleSize, kLabelWidth);
                double left = (w * nivel.x) - colWidth / 2;
                left = left.clamp(kScreenPad, w - colWidth - kScreenPad);
                double top = (h * nivel.y) - kModuleSize / 2;
                top = top.clamp(kScreenPad, h - kModuleSize - bottomReserve);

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
                        onTap: () =>
                            _abrirModalNivel(context, nivel.id, isEnabled),
                      ),
                    ),
                  ),
                );
              }

              // ---- Cofre = MÓDULO 6 (gris si está deshabilitado) ----
              final badgeEnabled = enabledIds.contains(6);
              final badgeBaseColor = badgeEnabled
                  ? AppPalette.moduleColors[5]
                  : Colors.grey;

              children.add(
                Positioned(
                  left: badgeLeft,
                  top: badgeTop,
                  child: Column(
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      GestureDetector(
                        onTap: badgeEnabled
                            ? () => _abrirModalNivel(context, 6, true)
                            : null,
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
                width: 260, // 🔹 ajusta el tamaño (o usa double.infinity si quieres que ocupe todo)
                child: FilledButton(
                  style: FilledButton.styleFrom(
                    backgroundColor: Styles.colorUno, // 🔹 color personalizado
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

// ======= Painter de huellitas =======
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

    //// CAMBIO PARA EL ICONO
    final icon = FontAwesomeIcons.shoePrints;
    //final icon = FontAwesomeIcons.paw;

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
