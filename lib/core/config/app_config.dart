/// Configuración de cálculo (sección 7): factores, tarifas, costos, umbrales.
///
/// En el producto final se descarga del panel de la SDM (GET /config) y se
/// guarda para uso sin conexión. En la muestra los valores están fijos aquí,
/// SIEMPRE con fuente y fecha, y los que no son oficiales se marcan como
/// «valor de ejemplo». Ningún número de cálculo vive en los widgets.
class ConfigValue {
  const ConfigValue(this.key, this.value, this.unit, this.label, this.source, this.updatedAt, {this.example = false});

  final String key;
  final double value;
  final String unit;
  final String label;
  final String source;
  final DateTime updatedAt;

  /// true = valor ilustrativo pendiente de validar con la fuente oficial.
  final bool example;
}

class AppConfig {
  AppConfig._(this._values);

  final Map<String, ConfigValue> _values;

  double v(String key) => _values[key]!.value;
  ConfigValue item(String key) => _values[key]!;
  Iterable<ConfigValue> get all => _values.values;

  /// Fecha de la última «descarga» de configuración (para el aviso sin conexión).
  static final DateTime downloadedAt = DateTime(2026, 11, 28);

  static final AppConfig instance = AppConfig._({for (final c in _defaults) c.key: c});

  static final _d = DateTime(2026, 11, 28);
  static const _ej = 'Valor de ejemplo de la muestra; validar con la SDM';
  static const _upme = 'UPME, FECOC+ (valor de ejemplo, cargar el oficial)';

  static final List<ConfigValue> _defaults = [
    // Tarifas y costos
    ConfigValue('tarifaTransporte', 3550, 'COP', 'Pasaje TransMilenio / SITP', 'Alcaldía de Bogotá, tarifa SITP 2026', DateTime(2026, 1, 1)),
    ConfigValue('costoKmCarro', 1300, 'COP/km', 'Costo total por km del carro de referencia (combustible, mantenimiento, SOAT, impuesto, seguro, depreciación)', 'Ejemplo basado en el rango del estudio U. Manuela Beltrán 2026', _d, example: true),
    ConfigValue('parqueoViaje', 6000, 'COP', 'Parqueo estimado por viaje en carro', _ej, _d, example: true),
    ConfigValue('tarifaTaxiBase', 5200, 'COP', 'Arranque de taxi o plataforma', _ej, _d, example: true),
    ConfigValue('tarifaTaxiKm', 1900, 'COP/km', 'Costo por km de taxi o plataforma', _ej, _d, example: true),
    // Factores de emisión por vehículo-km (g CO₂/km)
    ConfigValue('feCarro', 192, 'g CO₂/km', 'Carro a gasolina', _upme, _d, example: true),
    ConfigValue('feMoto', 75, 'g CO₂/km', 'Moto a gasolina', _upme, _d, example: true),
    ConfigValue('feTransporte', 45, 'g CO₂/pasajero-km', 'TransMilenio / SITP por pasajero-km', 'TransMilenio (valor de ejemplo, cargar el oficial)', _d, example: true),
    ConfigValue('feRed', 126, 'g CO₂/kWh', 'Factor de emisión de la red eléctrica colombiana', 'UPME (valor de ejemplo, cargar el oficial)', _d, example: true),
    ConfigValue('feGasolinaLitro', 2310, 'g CO₂/L', 'Emisión por litro de gasolina quemado', _upme, _d, example: true),
    // Ocupación (personas por vehículo)
    ConfigValue('ocupCarro', 1.4, 'personas', 'Ocupación del carro particular', _ej, _d, example: true),
    ConfigValue('ocupCompartido', 2.5, 'personas', 'Ocupación del viaje compartido', _ej, _d, example: true),
    ConfigValue('ocupMoto', 1.1, 'personas', 'Ocupación de la moto', _ej, _d, example: true),
    // Energía por vehículo-km (MJ/km)
    ConfigValue('ceCarro', 2.6, 'MJ/km', 'Energía del carro a gasolina', _upme, _d, example: true),
    ConfigValue('ceCarroElectrico', 0.58, 'MJ/km', 'Energía del carro eléctrico (0,16 kWh/km)', _ej, _d, example: true),
    ConfigValue('ceMoto', 1.1, 'MJ/km', 'Energía de la moto', _upme, _d, example: true),
    ConfigValue('ceTransporte', 0.65, 'MJ/pasajero-km', 'Energía del transporte público por pasajero-km', _ej, _d, example: true),
    ConfigValue('ceBici', 0.1, 'MJ/km', 'Energía humana en bici (referencia)', _ej, _d, example: true),
    ConfigValue('ceCaminar', 0.2, 'MJ/km', 'Energía humana al caminar (referencia)', _ej, _d, example: true),
    // Velocidades y desvíos (motor de rutas simulado)
    ConfigValue('velCaminar', 4.8, 'km/h', 'Velocidad a pie', _ej, _d, example: true),
    ConfigValue('velBici', 15, 'km/h', 'Velocidad en bici', _ej, _d, example: true),
    ConfigValue('velTransporte', 19, 'km/h', 'Velocidad comercial de TransMilenio / SITP', _ej, _d, example: true),
    ConfigValue('velCarroPico', 17, 'km/h', 'Velocidad del carro en hora pico', 'Referencia TomTom Traffic Index 2025 (valor de ejemplo)', _d, example: true),
    ConfigValue('esperaTransporte', 10, 'min', 'Caminata y espera promedio en transporte público', _ej, _d, example: true),
    ConfigValue('busquedaParqueo', 8, 'min', 'Búsqueda de parqueo', _ej, _d, example: true),
    // Umbrales de practicidad (sección 7.1)
    ConfigValue('maxCaminarMin', 60, 'min', 'Caminata máxima práctica', 'Guía de desarrollo CALLEJERO 7.1', _d),
    ConfigValue('maxBiciMin', 75, 'min', 'Recorrido máximo práctico en bici', 'Guía de desarrollo CALLEJERO 7.1', _d),
    // Gamificación (sección 7.6)
    ConfigValue('diasRacha', 3, 'días', 'Días activos por semana para mantener la racha', 'Guía de desarrollo CALLEJERO 7.6 (sugerido)', _d),
    ConfigValue('metaActividad', 150, 'min/semana', 'Meta de actividad física semanal', 'OPS/OMS, directrices de actividad física', _d),
    ConfigValue('maxViajesDia', 8, 'viajes', 'Máximo de viajes que suman por día (antifraude)', _ej, _d, example: true),
    // Privacidad (sección 7.5)
    ConfigValue('mascaraMetros', 400, 'm', 'Recorte de privacidad al inicio y al final', 'Guía de desarrollo CALLEJERO 7.5', _d),
    ConfigValue('minKmTrazado', 1.2, 'km', 'Distancia mínima para publicar el trazado', 'Guía de desarrollo CALLEJERO 7.5', _d),
    // Vehículos y costo total (sección 7.4)
    ConfigValue('precioGasolinaLitro', 4250, 'COP/L', 'Precio de la gasolina', _ej, _d, example: true),
    ConfigValue('precioKwh', 900, 'COP/kWh', 'Precio de la energía eléctrica residencial', _ej, _d, example: true),
    ConfigValue('seguroAnual', 0.035, '× precio', 'Seguro anual sobre el precio', _ej, _d, example: true),
    ConfigValue('impuestoCombustion', 0.015, '× precio', 'Impuesto vehicular anual (combustión)', _ej, _d, example: true),
    ConfigValue('impuestoElectrico', 0.01, '× precio', 'Impuesto vehicular anual máximo para eléctricos', 'Ley 1964 de 2019 (tope del 1 %)', DateTime(2019, 7, 11)),
    ConfigValue('soatCarro', 1000000, 'COP/año', 'SOAT de carro', _ej, _d, example: true),
    ConfigValue('soatMoto', 600000, 'COP/año', 'SOAT de moto', _ej, _d, example: true),
    ConfigValue('parqueoMes', 250000, 'COP/mes', 'Parqueadero mensual de carro', _ej, _d, example: true),
    ConfigValue('parqueoMotoMes', 90000, 'COP/mes', 'Parqueadero mensual de moto', _ej, _d, example: true),
    ConfigValue('depCombustion', 0.15, '/año', 'Depreciación anual: combustión', _ej, _d, example: true),
    ConfigValue('depHibrido', 0.13, '/año', 'Depreciación anual: híbrido', _ej, _d, example: true),
    ConfigValue('depElectrico', 0.12, '/año', 'Depreciación anual: eléctrico', _ej, _d, example: true),
    ConfigValue('depMicro', 0.2, '/año', 'Depreciación anual: bici y patineta eléctrica', _ej, _d, example: true),
    ConfigValue('bicicompartidaMes', 45000, 'COP/mes', 'Suscripción de bici compartida', _ej, _d, example: true),
    ConfigValue('carroCompartidoKm', 1500, 'COP/km', 'Carro compartido por km', _ej, _d, example: true),
  ];
}
