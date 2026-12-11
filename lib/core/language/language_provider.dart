import 'package:flutter/material.dart';
import 'package:shared_preferences/shared_preferences.dart';

import 'app_translations.dart';

class LanguageProvider extends ChangeNotifier {
  static const String _languageKey = 'language_code';

  String _languageCode = 'es';

  String get languageCode => _languageCode;

  Locale get locale => Locale(_languageCode);

  String get nombreIdioma {
    switch (_languageCode) {
      case 'en':
        return 'English';

      case 'qu':
        return 'Runasimi';

      case 'ay':
        return 'Aymar aru';

      default:
        return 'Español';
    }
  }

  LanguageProvider() {
    cargarIdioma();
  }

  Future<void> cargarIdioma() async {
    final preferences = await SharedPreferences.getInstance();

    final idiomaGuardado = preferences.getString(_languageKey);

    if (idiomaGuardado != null &&
        AppTranslations.values.containsKey(idiomaGuardado)) {
      _languageCode = idiomaGuardado;

      notifyListeners();
    }
  }

  Future<void> cambiarIdioma(String nuevoIdioma) async {
    if (!AppTranslations.values.containsKey(nuevoIdioma) ||
        _languageCode == nuevoIdioma) {
      return;
    }

    _languageCode = nuevoIdioma;

    notifyListeners();

    final preferences = await SharedPreferences.getInstance();

    await preferences.setString(_languageKey, nuevoIdioma);
  }

  // Método principal de traducción
  String t(String key) {
    return AppTranslations.translate(key, _languageCode);
  }

  // Alias por compatibilidad
  String tr(String key) {
    return t(key);
  }
}
