import 'package:flutter/material.dart';
import 'package:flutter_dotenv/flutter_dotenv.dart';
import 'services/weather_api.dart';
import 'models/weather.dart';

void main() async {
  WidgetsFlutterBinding.ensureInitialized();
  await dotenv.load(fileName: ".env");
  runApp(const WeatherApp());
}

class WeatherApp extends StatelessWidget {
  const WeatherApp({super.key});

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      debugShowCheckedModeBanner: false,
      title: 'App Clima',
      theme: ThemeData(
        useMaterial3: true,
        colorSchemeSeed: Colors.blue,
        fontFamily: 'Inter',
      ),
      home: const WeatherPage(),
    );
  }
}

class WeatherPage extends StatefulWidget {
  const WeatherPage({super.key});
  @override
  State<WeatherPage> createState() => _WeatherPageState();
}

enum ViewState { empty, loading, data, error }

class _WeatherPageState extends State<WeatherPage> {
  final _controller = TextEditingController(text: 'Querétaro,MX');
  ViewState _state = ViewState.empty;
  String? _error;
  Weather? _weather;

  Future<void> _search() async {
    setState(() {
      _state = ViewState.loading;
      _error = null;
      _weather = null;
    });
    try {
      final w = await WeatherApi.getByCity(_controller.text);
      setState(() {
        _weather = w;
        _state = ViewState.data;
      });
    } catch (e) {
      setState(() {
        _error = e.toString();
        _state = ViewState.error;
      });
    }
  }

  Widget _buildWeatherIcon(String description) {
    final desc = description.toLowerCase();
    if (desc.contains('lluvia') || desc.contains('rain')) {
      return Icon(Icons.water_drop, size: 64, color: Colors.blue.shade300);
    } else if (desc.contains('nublado') || desc.contains('cloud')) {
      return Icon(Icons.cloud, size: 64, color: Colors.grey.shade400);
    } else if (desc.contains('sol') || desc.contains('clear')) {
      return Icon(Icons.wb_sunny, size: 64, color: Colors.orange.shade400);
    } else if (desc.contains('nieve') || desc.contains('snow')) {
      return Icon(Icons.ac_unit, size: 64, color: Colors.blue.shade100);
    } else {
      return Icon(Icons.device_thermostat, size: 64, color: Colors.blue.shade400);
    }
  }

  @override
  Widget build(BuildContext context) {
    Widget body;
    switch (_state) {
      case ViewState.empty:
        body = Center(
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              Icon(Icons.search, size: 80, color: Colors.grey.shade400),
              const SizedBox(height: 16),
              Text(
                'Busca el clima de tu ciudad',
                style: Theme.of(context).textTheme.headlineSmall?.copyWith(
                  color: Colors.grey.shade600,
                ),
              ),
              const SizedBox(height: 8),
              Text(
                'Ingresa una ciudad y presiona Buscar',
                style: Theme.of(context).textTheme.bodyMedium?.copyWith(
                  color: Colors.grey.shade500,
                ),
                textAlign: TextAlign.center,
              ),
            ],
          ),
        );
        break;
      case ViewState.loading:
        body = Center(
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              CircularProgressIndicator(
                valueColor: AlwaysStoppedAnimation<Color>(Colors.blue.shade400),
                strokeWidth: 3,
              ),
              const SizedBox(height: 16),
              Text(
                'Buscando clima...',
                style: Theme.of(context).textTheme.titleMedium?.copyWith(
                  color: Colors.grey.shade600,
                ),
              ),
            ],
          ),
        );
        break;
      case ViewState.error:
        body = Center(
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              Icon(Icons.error_outline, size: 64, color: Colors.red.shade400),
              const SizedBox(height: 16),
              Text(
                '¡Ups! Algo salió mal',
                style: Theme.of(context).textTheme.titleLarge?.copyWith(
                  color: Colors.red.shade600,
                ),
              ),
              const SizedBox(height: 8),
              Padding(
                padding: const EdgeInsets.symmetric(horizontal: 32),
                child: Text(
                  (_error ?? 'Error').replaceAll(RegExp(r'[\x00-\x1F\x7F]'), ''),
                  style: Theme.of(context).textTheme.bodyMedium?.copyWith(
                    color: Colors.grey.shade600,
                  ),
                  textAlign: TextAlign.center,
                ),
              ),
              const SizedBox(height: 16),
              FilledButton.icon(
                onPressed: _search,
                icon: const Icon(Icons.refresh),
                label: const Text('Intentar de nuevo'),
                style: FilledButton.styleFrom(
                  backgroundColor: Colors.blue.shade400,
                ),
              ),
            ],
          ),
        );
        break;
      case ViewState.data:
        final w = _weather!;
        body = Center(
          child: Container(
            width: double.infinity,
            constraints: const BoxConstraints(maxWidth: 400),
            child: Card(
              elevation: 8,
              shape: RoundedRectangleBorder(
                borderRadius: BorderRadius.circular(20),
              ),
              child: Padding(
                padding: const EdgeInsets.all(24),
                child: Column(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    // Icono del clima
                    _buildWeatherIcon(w.description),
                    const SizedBox(height: 16),
                    
                    // Ciudad
                    Text(
                      w.city.isEmpty ? '—' : w.city,
                      style: Theme.of(context).textTheme.headlineMedium?.copyWith(
                        fontWeight: FontWeight.bold,
                        color: Colors.blue.shade800,
                      ),
                      textAlign: TextAlign.center,
                    ),
                    const SizedBox(height: 8),
                    
                    // Descripción
                    Text(
                      w.description,
                      style: Theme.of(context).textTheme.titleMedium?.copyWith(
                        color: Colors.grey.shade600,
                        fontStyle: FontStyle.italic,
                      ),
                      textAlign: TextAlign.center,
                    ),
                    const SizedBox(height: 24),
                    
                    // Temperatura
                    Container(
                      padding: const EdgeInsets.symmetric(horizontal: 24, vertical: 16),
                      decoration: BoxDecoration(
                        color: Colors.blue.shade50,
                        borderRadius: BorderRadius.circular(16),
                      ),
                      child: Row(
                        mainAxisSize: MainAxisSize.min,
                        children: [
                          Icon(Icons.thermostat, color: Colors.blue.shade600),
                          const SizedBox(width: 8),
                          Text(
                            '${w.tempC.toStringAsFixed(1)} °C',
                            style: Theme.of(context).textTheme.headlineSmall?.copyWith(
                              fontWeight: FontWeight.bold,
                              color: Colors.blue.shade800,
                            ),
                          ),
                        ],
                      ),
                    ),
                    const SizedBox(height: 24),
                    
                    // Información adicional
                    Row(
                      mainAxisAlignment: MainAxisAlignment.spaceAround,
                      children: [
                        _buildInfoItem(
                          Icons.water_drop,
                          'Humedad',
                          '${w.humidity}%',
                          Colors.blue.shade400,
                        ),
                        _buildInfoItem(
                          Icons.air,
                          'Viento',
                          '${w.windMs.toStringAsFixed(1)} m/s',
                          Colors.green.shade400,
                        ),
                      ],
                    ),
                  ],
                ),
              ),
            ),
          ),
        );
        break;
    }

    return Scaffold(
      appBar: AppBar(
        title: const Text('OpenWeather • App Clima'),
        backgroundColor: Colors.blue.shade50,
        elevation: 0,
        centerTitle: true,
      ),
      body: Container(
        decoration: BoxDecoration(
          gradient: LinearGradient(
            begin: Alignment.topCenter,
            end: Alignment.bottomCenter,
            colors: [
              Colors.blue.shade50,
              Colors.blue.shade100,
            ],
          ),
        ),
        child: Padding(
          padding: const EdgeInsets.all(20),
          child: Column(
            children: [
              // Barra de búsqueda
              Container(
                decoration: BoxDecoration(
                  color: Colors.white,
                  borderRadius: BorderRadius.circular(16),
                  boxShadow: [
                    BoxShadow(
                      color: Colors.black.withOpacity(0.1),
                      blurRadius: 8,
                      offset: const Offset(0, 2),
                    ),
                  ],
                ),
                child: Padding(
                  padding: const EdgeInsets.all(4),
                  child: Row(
                    children: [
                      Expanded(
                        child: TextField(
                          controller: _controller,
                          textInputAction: TextInputAction.search,
                          decoration: const InputDecoration(
                            labelText: 'Ciudad (ej. Querétaro,MX)',
                            border: InputBorder.none,
                            contentPadding: EdgeInsets.symmetric(horizontal: 16),
                          ),
                          onSubmitted: (_) => _search(),
                        ),
                      ),
                      const SizedBox(width: 8),
                      Container(
                        decoration: BoxDecoration(
                          color: Colors.blue.shade400,
                          borderRadius: BorderRadius.circular(12),
                        ),
                        child: IconButton(
                          onPressed: _search,
                          icon: const Icon(Icons.search, color: Colors.white),
                          tooltip: 'Buscar',
                        ),
                      ),
                    ],
                  ),
                ),
              ),
              const SizedBox(height: 24),
              Expanded(child: body),
            ],
          ),
        ),
      ),
    );
  }

  Widget _buildInfoItem(IconData icon, String label, String value, Color color) {
    return Column(
      children: [
        Icon(icon, size: 32, color: color),
        const SizedBox(height: 8),
        Text(
          label,
          style: Theme.of(context).textTheme.bodySmall?.copyWith(
            color: Colors.grey.shade600,
          ),
        ),
        Text(
          value,
          style: Theme.of(context).textTheme.titleMedium?.copyWith(
            fontWeight: FontWeight.bold,
            color: Colors.blue.shade800,
          ),
        ),
      ],
    );
  }
}