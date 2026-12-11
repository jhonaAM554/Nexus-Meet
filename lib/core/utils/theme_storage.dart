import 'package:shared_preferences/shared_preferences.dart';


class ThemeStorage {

  static const String _key = 'app_theme';


  static Future<void> guardarTema(String tema) async {

    final prefs = await SharedPreferences.getInstance();

    await prefs.setString(
      _key,
      tema,
    );

  }



  static Future<String> obtenerTema() async {

    final prefs = await SharedPreferences.getInstance();


    return prefs.getString(_key) ?? 'sistema';

  }

}