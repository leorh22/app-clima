import 'dart:async';
import 'dart:convert';
import 'package:http/http.dart' as http;
import 'package:flutter_dotenv/flutter_dotenv.dart';
import '../models/weather.dart';
import '../utils/input_sanitizer.dart';
import '../utils/memory_cache.dart';

class WeatherApi {
  static const _host = 'api.openweathermap.org';
  static const _path = '/data/2.5/weather';
  static final _cache = MemoryCache<Weather>();

  /// Retorna Weather o lanza excepción con mensaje claro.
  static Future<Weather> getByCity(String cityRaw) async {
    final city = InputSanitizer.sanitizeCity(cityRaw);
    if (city.isEmpty) {
      throw Exception('Ingresa una ciudad válida (solo letras, espacios y comas).');
    }

    // Cache defensiva (rápido y evita golpear la API si ya consultamos)
    final cached = _cache.get(city.toLowerCase());
    if (cached != null) return cached;

    final apiKey = dotenv.env['OWM_API_KEY'];
    if (apiKey == null || apiKey.isEmpty) {
      throw Exception('API key no configurada. Revisa .env (OWM_API_KEY).');
    }

    final query = {
      'q': city,
      'appid': apiKey,
      'units': 'metric',
      'lang': 'es',
    };
    final uri = Uri.https(_host, _path, query);

    // Retry exponencial para 408/429/5xx
    const maxAttempts = 3;
    int attempt = 0;
    while (true) {
      attempt++;
      try {
        final resp = await http.get(uri).timeout(const Duration(seconds: 8));
        if (resp.statusCode == 200) {
          final map = json.decode(resp.body) as Map<String, dynamic>;
          final w = Weather.fromJson(map);
          // Cachea 2 min para no re-pegar la API si el profe vuelve a buscar
          _cache.set(city.toLowerCase(), w, ttl: const Duration(minutes: 2));
          return w;
        }

        // Manejo específico de errores comunes
        if (resp.statusCode == 401) {
          throw Exception('No autorizado: API key inválida o ausente (401).');
        } else if (resp.statusCode == 404) {
          throw Exception('Ciudad no encontrada (404). Verifica el nombre.');
        } else if (resp.statusCode == 429) {
          // rate limit: intentamos retry
          if (attempt < maxAttempts) {
            await _backoff(attempt);
            continue;
          }
          throw Exception('Límite de peticiones excedido (429). Intenta más tarde.');
        } else if (resp.statusCode >= 500 && resp.statusCode < 600) {
          // servidor: retry
          if (attempt < maxAttempts) {
            await _backoff(attempt);
            continue;
          }
          throw Exception('Servidor de OpenWeather temporalmente indisponible (${resp.statusCode}).');
        } else {
          throw Exception('Error HTTP ${resp.statusCode}: ${resp.reasonPhrase ?? 'desconocido'}');
        }
      } on TimeoutException {
        if (attempt < maxAttempts) {
          await _backoff(attempt);
          continue;
        }
        throw Exception('Timeout al consultar el clima. Verifica tu conexión.');
      } on http.ClientException catch (e) {
        // Puede ser DNS/red; no reintentes infinitamente
        if (attempt < maxAttempts) {
          await _backoff(attempt);
          continue;
        }
        throw Exception('Error de red/cliente: ${e.message}');
      }
    }
  }

  static Future<void> _backoff(int attempt) async {
    final base = 500; // ms
    final delayMs = base * (1 << (attempt - 1)); // 0.5s, 1s, 2s
    await Future.delayed(Duration(milliseconds: delayMs));
  }
}