import 'package:shared_preferences/shared_preferences.dart';

/// Guarda el texto crudo de la última lista cargada en el dispositivo,
/// para no tener que volver a pegarla/escribirla cada vez.
/// No incluye ninguna lista por defecto: queda vacío hasta que el usuario
/// carga la suya.
class StorageService {
  static const _key = 'senal_m3u_text_v1';

  static Future<void> saveList(String text) async {
    final prefs = await SharedPreferences.getInstance();
    await prefs.setString(_key, text);
  }

  static Future<String?> loadSavedList() async {
    final prefs = await SharedPreferences.getInstance();
    return prefs.getString(_key);
  }

  static Future<void> forgetList() async {
    final prefs = await SharedPreferences.getInstance();
    await prefs.remove(_key);
  }
}
