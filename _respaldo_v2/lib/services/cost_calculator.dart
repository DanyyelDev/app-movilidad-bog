import 'dart:math' as math;

/// Calculadora "¿Necesito carro?": compara el costo mensual de tener un
/// vehículo con el de combinar transporte público, bicicleta y taxi.
///
/// Todos los valores por defecto son DE EJEMPLO y editables por el usuario.
class CostParams {
  // Uso
  double daysPerWeek = 5;
  double kmPerDay = 20;
  double extraKmPerMonth = 150;

  // Vehículo
  bool electric = false;
  double vehiclePrice = 90000000;
  double depreciationRate = 0.12; // por año
  double insuranceRate = 0.035; // por año, sobre el precio
  double soatYear = 1000000;
  double taxRate = 0.015; // impuesto vehicular por año, sobre el precio
  double parkingMonth = 250000;
  double energyPerKm = 350;
  double maintenancePerKm = 120;

  // Alternativas
  double transitFare = 3200;
  double bikeShare = 0.3; // fracción de viajes cotidianos en bici
  double taxiTripsPerMonth = 6;
  double taxiTripCost = 22000;
  double bikeMonth = 25000; // mantenimiento y accesorios
  double carRentalDaysPerYear = 4; // viajes fuera de la ciudad
  double carRentalPerDay = 220000;

  /// Ajusta los valores de ejemplo al cambiar entre gasolina y eléctrico.
  void setElectric(bool value) {
    electric = value;
    if (value) {
      energyPerKm = 150;
      maintenancePerKm = 60;
      taxRate = 0.01;
    } else {
      energyPerKm = 350;
      maintenancePerKm = 120;
      taxRate = 0.015;
    }
  }

  double get weeksPerMonth => 52 / 12;
  double get kmPerMonth => daysPerWeek * weeksPerMonth * kmPerDay + extraKmPerMonth;
  double get dailyTripsPerMonth => daysPerWeek * weeksPerMonth * 2;
}

class CostLine {
  const CostLine(this.label, this.monthly);

  final String label;
  final double monthly;
}

class CostResult {
  const CostResult({required this.owning, required this.alternatives});

  final List<CostLine> owning;
  final List<CostLine> alternatives;

  double get owningTotal => owning.fold<double>(0.0, (s, l) => s + l.monthly);
  double get alternativesTotal => alternatives.fold<double>(0.0, (s, l) => s + l.monthly);

  /// Positivo = las alternativas son más baratas.
  double get monthlySavings => owningTotal - alternativesTotal;
  double get yearlySavings => monthlySavings * 12;
}

class CostCalculator {
  const CostCalculator();

  CostResult compute(CostParams p) {
    final km = p.kmPerMonth;
    final owning = <CostLine>[
      CostLine('Depreciación', p.vehiclePrice * p.depreciationRate / 12),
      CostLine('Seguro', p.vehiclePrice * p.insuranceRate / 12),
      CostLine('SOAT', p.soatYear / 12),
      CostLine('Impuesto vehicular', p.vehiclePrice * p.taxRate / 12),
      CostLine('Parqueadero', p.parkingMonth),
      CostLine(p.electric ? 'Energía (carga)' : 'Combustible', km * p.energyPerKm),
      CostLine('Mantenimiento', km * p.maintenancePerKm),
    ];

    final trips = p.dailyTripsPerMonth;
    final bikeTrips = trips * math.min(1.0, math.max(0.0, p.bikeShare));
    final transitTrips = trips - bikeTrips;
    final alternatives = <CostLine>[
      CostLine('TransMilenio / SITP', transitTrips * p.transitFare),
      if (bikeTrips > 0) CostLine('Bicicleta (mantenimiento)', p.bikeMonth),
      CostLine('Taxi o plataforma', p.taxiTripsPerMonth * p.taxiTripCost),
      CostLine('Alquiler de carro ocasional', p.carRentalDaysPerYear * p.carRentalPerDay / 12),
    ];

    return CostResult(owning: owning, alternatives: alternatives);
  }
}
