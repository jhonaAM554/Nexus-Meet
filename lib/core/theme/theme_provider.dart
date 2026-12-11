import 'package:flutter/material.dart';
import '../utils/theme_storage.dart';


class ThemeProvider extends ChangeNotifier {


  ThemeMode _themeMode = ThemeMode.system;


  ThemeMode get themeMode => _themeMode;



  ThemeProvider() {

    cargarTema();

  }




  Future<void> cargarTema() async {

    final tema = await ThemeStorage.obtenerTema();


    switch (tema) {

      case 'claro':

        _themeMode = ThemeMode.light;

        break;


      case 'oscuro':

        _themeMode = ThemeMode.dark;

        break;


      default:

        _themeMode = ThemeMode.system;

    }


    notifyListeners();

  }




  Future<void> cambiarTema(ThemeMode modo) async {


    _themeMode = modo;


    String valor;


    switch (modo) {

      case ThemeMode.light:

        valor = 'claro';

        break;


      case ThemeMode.dark:

        valor = 'oscuro';

        break;


      default:

        valor = 'sistema';

    }



    await ThemeStorage.guardarTema(valor);


    notifyListeners();

  }


}