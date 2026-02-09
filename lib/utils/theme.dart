import 'package:flutter/material.dart';

/// =====================================================
/// PALETA / ESTILOS BÁSICOS
/// =====================================================
class Styles {
  // Botón 1 (Paciente)
  static const Color colorUno = Color(0xFF87E3E7);
  // Botón 2 (Psicólogo)
  //static const Color colorDos = Color(0xFFA6E695); 
  static const Color colorDos = Color(0xFF808DFB); //808DFB
  // Color auxiliar (si lo necesitas en algún lado)
  static const Color colorTres = Color(0xFFDA739B);

  // Iconos en botones claros
  static const Color iconoUno = Color(0xFF000000);

  // Fondos
  static const Color fondo = Color(0xFFFFFFFF);
  static const Color fondocontenedores = Color.fromARGB(255, 236, 236, 237);
  static const Color contenedorDark = Color(0xFF1E1E1E);

  // Inputs
  static const Color tfBorderGrey = Color(0xFFBDBDBD);
  static const Color tfIconGrey   = Color(0xFFB0BEC5);
  static const Color tfLabelGrey  = Color(0xFF9E9E9E);

  // Links
  static const Color linkPurple = Color(0xFF684DB4);
}

class AppPalette {
  static const moduleColors = <Color>[
    Color(0xFF81D4FA), // M1
    Color(0xFFA5D6A7), // M2
    Color(0xFFFFAB91), // M3
    Color(0xFFCE93D8), // M4
    Color(0xFF90CAF9), // M5
    Color(0xFFFFCC80), // M6
  ];
}

/// =====================================================
/// BORDES
/// =====================================================
class Borde {
  static const BorderRadius radius8  = BorderRadius.all(Radius.circular(8));
  static const BorderRadius radius12 = BorderRadius.all(Radius.circular(12));

  // Formas listas para usar
  static const RoundedRectangleBorder shape8  = RoundedRectangleBorder(borderRadius: radius8);
  static const RoundedRectangleBorder shape12 = RoundedRectangleBorder(borderRadius: radius12);

  static const CircleBorder circular = CircleBorder();
}

/// =====================================================
/// DECORACIONES REUTILIZABLES
/// =====================================================
class AppDecorations {
  /// Decoración para cards/contenedores con borde
  static BoxDecoration cardWithBorder(BuildContext context) {
    final isDark = Theme.of(context).brightness == Brightness.dark;
    
    return BoxDecoration(
      color: Theme.of(context).colorScheme.surface,
      border: Border.all(
        color: isDark ? Colors.grey.shade700 : Colors.grey.shade300,
      ),
      borderRadius: BorderRadius.circular(12),
    );
  }

  /// Decoración para cards simples (sin borde)
  static BoxDecoration card(BuildContext context) {
    return BoxDecoration(
      color: Theme.of(context).colorScheme.surface,
      borderRadius: BorderRadius.circular(12),
    );
  }

  /// Decoración con sombra suave
  static BoxDecoration cardWithShadow(BuildContext context) {
    final isDark = Theme.of(context).brightness == Brightness.dark;
    
    return BoxDecoration(
      color: Theme.of(context).colorScheme.surface,
      borderRadius: BorderRadius.circular(12),
      boxShadow: isDark 
        ? null 
        : [
            BoxShadow(
              color: Colors.black.withOpacity(0.05),
              blurRadius: 8,
              offset: const Offset(0, 2),
            ),
          ],
    );
  }
}

/// =====================================================
/// ESTILOS DE TEXTO (SIN fontFamily)
/// =====================================================
class TextStyles {
  // Botones
  static const TextStyle tituloBotonUno = TextStyle(
    fontSize: 16,
    fontWeight: FontWeight.w700,
    color: Colors.white,
  );
  static const TextStyle tituloBotonDos = TextStyle(
    fontSize: 16,
    fontWeight: FontWeight.w700,
    color: Colors.black,
  );

  // Titulares
  static const TextStyle titulo1 = TextStyle(
    fontSize: 20,
    letterSpacing: 1.1,
    fontWeight: FontWeight.w700,
    color: Color(0xFF6A84C5),
  );
  static const TextStyle titulo2 = TextStyle(
    fontSize: 22,
    fontWeight: FontWeight.w800,
    letterSpacing: 1.2,
    color: Colors.black87,
  );
  static const TextStyle titulo3 = TextStyle(
    fontSize: 14.5,
    fontWeight: FontWeight.w700,
    letterSpacing: 1.1,
    color: Colors.black87,
  );

  // Cuerpo
  static const TextStyle cuerpo = TextStyle(
    fontSize: 16,
    fontWeight: FontWeight.normal,
    color: Colors.black87,
  );

  static const TextStyle bodyLight = TextStyle(
    fontSize: 16,
    fontWeight: FontWeight.normal,
    color: Colors.grey,
  );

  // Pequeños
  static const TextStyle caption = TextStyle(
    fontSize: 12,
    fontWeight: FontWeight.w400,
    color: Colors.black54,
  );

  static const TextStyle button = TextStyle(
    fontSize: 16,
    fontWeight: FontWeight.bold,
    color: Colors.white,
    letterSpacing: 1.2,
  );
}

/// =====================================================
/// BOTONES DEDICADOS (Paciente / Psicólogo)
/// =====================================================
class AppButtons {
  static ButtonStyle solid(Color bg, {Color fg = Colors.white, OutlinedBorder? shape}) {
    return ElevatedButton.styleFrom(
      backgroundColor: bg,
      foregroundColor: fg,
      minimumSize: const Size.fromHeight(48),
      shape: shape ?? Borde.shape8,
      textStyle: const TextStyle(fontSize: 16, fontWeight: FontWeight.w700),
    );
  }

  /// Botón 1 (Paciente)
  static final ButtonStyle patient = solid(Styles.colorUno, fg: Colors.white);

  /// Botón 2 (Psicólogo)
  static final ButtonStyle psych = solid(Styles.colorDos, fg: Colors.black);
}

/// =====================================================
/// INPUT THEMES
/// =====================================================
final InputDecorationTheme _lightInput = const InputDecorationTheme(
  border: OutlineInputBorder(borderRadius: Borde.radius8),
  enabledBorder: OutlineInputBorder(
    borderRadius: Borde.radius8,
    borderSide: BorderSide(color: Styles.tfBorderGrey),
  ),
  focusedBorder: OutlineInputBorder(
    borderRadius: Borde.radius8,
    borderSide: BorderSide(color: Styles.colorUno, width: 2),
  ),
  labelStyle: TextStyle(color: Styles.tfLabelGrey),
  hintStyle: TextStyle(color: Styles.tfLabelGrey),
  prefixIconColor: Styles.tfIconGrey,
  suffixIconColor: Styles.tfIconGrey,
);

final InputDecorationTheme _darkInput = _lightInput.copyWith(
  enabledBorder: const OutlineInputBorder(
    borderRadius: Borde.radius8,
    borderSide: BorderSide(color: Colors.white70),
  ),
  focusedBorder: const OutlineInputBorder(
    borderRadius: Borde.radius8,
    borderSide: BorderSide(color: Colors.white, width: 2),
  ),
  labelStyle: const TextStyle(color: Colors.white70),
  hintStyle: const TextStyle(color: Colors.white60),
  prefixIconColor: Colors.white70,
  suffixIconColor: Colors.white70,
);

/// =====================================================
/// COLOR SCHEMES
/// =====================================================
const _lightScheme = ColorScheme(
  brightness: Brightness.light,
  primary: Styles.colorUno,
  onPrimary: Colors.white,
  secondary: Styles.colorDos,
  onSecondary: Colors.black,
  error: Colors.red,
  onError: Colors.white,
  background: Styles.fondo,
  onBackground: Colors.black87,
  surface: Color.fromARGB(255, 242, 242, 242),
  onSurface: Colors.black87,
);
 
const _darkScheme = ColorScheme(
  brightness: Brightness.dark,
  primary: Styles.colorUno,
  onPrimary: Colors.white,
  secondary: Styles.colorDos,
  onSecondary: Colors.black,
  error: Colors.redAccent,
  onError: Colors.white,
  background: Color(0xFF121212),
  onBackground: Colors.white,
  surface: Color(0xFF1E1E1E),
  onSurface: Colors.white,
);

/// =====================================================
/// THEMES
/// =====================================================

/// LIGHT THEME
final ThemeData lightTheme = ThemeData(
  useMaterial3: true,
  brightness: Brightness.light,
  colorScheme: _lightScheme,
  scaffoldBackgroundColor: _lightScheme.background,

  textTheme: const TextTheme(
    titleLarge: TextStyle(fontSize: 28, fontWeight: FontWeight.w700, color: Colors.black),
    titleMedium: TextStyle(fontSize: 20, fontWeight: FontWeight.w700, color: Color(0xFF6A84C5)),
    titleSmall: TextStyle(fontSize: 16, color: Colors.black),
    bodyMedium: TextStyle(fontSize: 16, color: Colors.black),
    labelMedium: TextStyle(fontSize: 14, color: Styles.tfLabelGrey),
  ),

  inputDecorationTheme: _lightInput.copyWith(
    filled: true,
    fillColor: Colors.white,
  ),

  elevatedButtonTheme: ElevatedButtonThemeData(
    style: AppButtons.solid(_lightScheme.primary, fg: _lightScheme.onPrimary),
  ),

  textButtonTheme: TextButtonThemeData(
    style: TextButton.styleFrom(
      foregroundColor: Styles.linkPurple,
      textStyle: const TextStyle(
        fontSize: 14,
        fontWeight: FontWeight.w600,
        decoration: TextDecoration.underline,
      ),
    ),
  ),

  appBarTheme: AppBarTheme(
    backgroundColor: _lightScheme.surface,
    foregroundColor: _lightScheme.onSurface,
    elevation: 0,
    centerTitle: true,
    titleTextStyle: const TextStyle(
      fontSize: 20,
      fontWeight: FontWeight.w600,
      color: Colors.black,
    ),
    iconTheme: const IconThemeData(color: Colors.black),
  ),

  cardTheme: CardThemeData(
    color: _lightScheme.surface,
    shape: Borde.shape12,
    elevation: 1,
  ),

  dividerColor: Colors.grey.shade300,
);

/// DARK THEME
final ThemeData darkTheme = ThemeData(
  useMaterial3: true,
  brightness: Brightness.dark,
  colorScheme: _darkScheme,
  scaffoldBackgroundColor: _darkScheme.background,

  textTheme: const TextTheme(
    titleLarge: TextStyle(fontSize: 28, fontWeight: FontWeight.w700, color: Colors.white),
    titleMedium: TextStyle(fontSize: 18, color: Colors.white70),
    titleSmall: TextStyle(fontSize: 18, color: Colors.white),
    bodyMedium: TextStyle(fontSize: 14, color: Colors.white),
    labelMedium: TextStyle(fontSize: 14, color: Colors.white70),
  ),

  inputDecorationTheme: _darkInput.copyWith(
    filled: true,
    fillColor: const Color(0xFF1A1A1A),
  ),

  elevatedButtonTheme: ElevatedButtonThemeData(
    style: AppButtons.solid(_darkScheme.primary, fg: _darkScheme.onPrimary),
  ),

  textButtonTheme: TextButtonThemeData(
    style: TextButton.styleFrom(
      foregroundColor: Colors.purpleAccent,
      textStyle: const TextStyle(
        fontSize: 14,
        fontWeight: FontWeight.w600,
        decoration: TextDecoration.underline,
      ),
    ),
  ),

  appBarTheme: AppBarTheme(
    backgroundColor: _darkScheme.surface,
    foregroundColor: _darkScheme.onSurface,
    elevation: 0,
    centerTitle: true,
    titleTextStyle: const TextStyle(
      fontSize: 20,
      fontWeight: FontWeight.w600,
      color: Colors.white,
    ),
    iconTheme: const IconThemeData(color: Colors.white),
  ),

  cardTheme: CardThemeData(
    color: _darkScheme.surface,
    shape: Borde.shape12,
    elevation: 0,
  ),

  dividerColor: Colors.grey.shade700,
);

/// =====================================================
/// USO DE BOTONES POR ROL
/// =====================================================
/// - Paciente:
///   ElevatedButton(
///     style: AppButtons.patient,
///     onPressed: ...,
///     child: const Text('Entrar'),
///   )
///
/// - Psicólogo:
///   ElevatedButton(
///     style: AppButtons.psych,
///     onPressed: ...,
///     child: const Text('Entrar'),
///   )