import 'package:flutter/material.dart';
import 'package:font_awesome_flutter/font_awesome_flutter.dart';
import 'package:login/features/paciente/modules/level_map_page.dart';
import 'package:login/configuracion/configuracion.dart';
import 'package:login/features/paciente/herramientas/kits.dart';

class HomePacientePage extends StatefulWidget {
  const HomePacientePage({super.key});

  @override
  State<HomePacientePage> createState() => _HomePacientePageState();
}

class _HomePacientePageState extends State<HomePacientePage> {
  int _seleccionadoIndex = 0;

  
  @override
  Widget build(BuildContext context) {
    // lista de widgets según el ítem seleccionado
    final List<Widget> _pantallas = [
      // INICIO
     //ModulosPage(),

    LevelMapPage(),
      // Kit
    tecnicas(),

      // CONFIGURACIÓN
      const ConfiguracionPage(),

    ];

    return Scaffold(
      body: _pantallas[_seleccionadoIndex],
      bottomNavigationBar: BottomNavigationBar(
        currentIndex: _seleccionadoIndex,
        onTap: (index) {
          setState(() {
            _seleccionadoIndex = index;
          });
        },
        type: BottomNavigationBarType.fixed,
        backgroundColor: Colors.white,
        selectedItemColor: const Color(0xFF30C5CB), // Color seleccionado
        unselectedItemColor: const Color(0xFF306094), // Color no seleccionado
        showUnselectedLabels: true,
        selectedLabelStyle: const TextStyle(fontWeight: FontWeight.normal),
        unselectedLabelStyle: const TextStyle(fontWeight: FontWeight.bold),
        items: const [
          BottomNavigationBarItem(icon: Icon(FontAwesomeIcons.house)  , label: 'Módulos',  backgroundColor: Colors.white,),
          BottomNavigationBarItem(icon: Icon(FontAwesomeIcons.briefcaseMedical), label: 'Tu Kit',  backgroundColor: Colors.white,),
          BottomNavigationBarItem(icon: Icon(Icons.settings), label: 'Configuración',  backgroundColor: Colors.white,),
          //Icon(FontAwesomeIcons.grip)
         // Icon(FontAwesomeIcons.house) 
          //Icon(Icons.home_outlined) 
        ],
      ),
    );

    


    
  }
}