/// Configuracion por entorno.
///
/// La URL se puede fijar al compilar sin tocar codigo:
///   flutter run --dart-define=API_URL=http://192.168.1.20:5220/api
class Entorno {
  const Entorno._();

  static const _definida = String.fromEnvironment('API_URL');

  /// Base del API: producción, con dominio y HTTPS. Para probar contra otro servidor se pasa `API_URL` al compilar.
  static String get apiUrl {
    if (_definida.isNotEmpty) return _definida;
    return 'https://distributor.brintech.tech/api';
  }

  static const nombreApp = 'Titanic D';
  static const timeout = Duration(seconds: 20);
}
