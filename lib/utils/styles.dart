import 'package:flutter/material.dart';

class Styles {
  // static const Color colorUno = Color(0xFF85DFF3);
  static const Color colorUno = Color(0xFF00A9B8);

  static const Color colorDos = Color(0xFFA6E695);
  //static const Color colorTres = Color(0xFF7392DA);
  static const Color colorTres = Color.fromARGB(255, 218, 115, 155);
  static const Color iconoUno = Color.fromARGB(255, 0, 0, 0); //icono blanco
  //static const Color fondo = Color(0xFFF2F1FE);
  static const Color fondo = Color(0xFFFFFFFF);
  static const Color fondocontenedores = Color(0xFFFBFBFD);
  /* static const List<Color> fondo = [
    Color(0xFFF7F7FF),
    Color(0xFFEDEBFE),
  ];*/
}

class Borde {
  static final RoundedRectangleBorder borde = RoundedRectangleBorder(
    borderRadius: BorderRadius.circular(8),
  );
  // Opcional: borde ovalado (Stadium)
  //static const StadiumBorder oval = StadiumBorder();
  static const CircleBorder circular = CircleBorder();

  static const BorderRadius bordecontenedor = BorderRadius.all(
    Radius.circular(12),
  );
}

class TextStyles {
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
    color: const Color(0xFF6A84C5),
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

  // Texto del cuerpo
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

  // Texto pequeño
  static const TextStyle caption = TextStyle(
    fontSize: 12,
    fontWeight: FontWeight.w400,
    color: Colors.black54,
  );

  // Botones
  static const TextStyle button = TextStyle(
    fontSize: 16,
    fontWeight: FontWeight.bold,
    color: Colors.white,
    letterSpacing: 1.2,
  );
}
