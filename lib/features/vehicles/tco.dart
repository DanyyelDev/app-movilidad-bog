import 'dart:math' as math;

import '../../core/config/app_config.dart';
import '../../core/models/models.dart';

/// Desglose del costo total de propiedad.
class TcoBreakdown {
  const TcoBreakdown({
    required this.purchase,
    required this.energy,
    required this.maintenance,
    required this.insurance,
    required this.taxes,
    required this.parking,
    required this.residual,
  });

  final int purchase;
  final int energy;
  final int maintenance;
  final int insurance;
  final int taxes;
  final int parking;

  /// Valor residual que se resta.
  final int residual;

  int get total => purchase + energy + maintenance + insurance + taxes + parking - residual;

  List<(String, int)> get parts => [
        ('Compra', purchase),
        ('Energía', energy),
        ('Mantenimiento', maintenance),
        ('Seguros', insurance),
        ('Impuestos', taxes),
        ('Parqueo', parking),
      ];
}

class TcoResult {
  const TcoResult({required this.vehicle, required this.kmPerMonth, required this.y1, required this.y3, required this.y5, required this.co2KgYear, required this.incentives});

  final Vehicle vehicle;
  final double kmPerMonth;
  final TcoBreakdown y1;
  final TcoBreakdown y3;
  final TcoBreakdown y5;
  final double co2KgYear;
  final List<String> incentives;

  TcoBreakdown years(int n) => n == 1 ? y1 : (n == 3 ? y3 : y5);
}

/// Costo total de propiedad (guía 7.4):
/// TCO_n = P + Σ(energía + mantenimiento + seguros + impuestos + parqueo) − V_residual
/// con V_residual = P × (1 − depreciación)^n.
class TcoCalculator {
  TcoCalculator([AppConfig? config]) : cfg = config ?? AppConfig.instance;

  final AppConfig cfg;

  double depreciation(Vehicle v) {
    if (v.kind.micro) return cfg.v('depMicro');
    return switch (v.powertrain) {
      Powertrain.bev => cfg.v('depElectrico'),
      Powertrain.phev || Powertrain.hev => cfg.v('depHibrido'),
      Powertrain.ice => cfg.v('depCombustion'),
    };
  }

  /// Energía por año (COP).
  int energyYear(Vehicle v, double kmYear) =>
      (kmYear * (v.kwhPerKm * cfg.v('precioKwh') + v.litersPerKm * cfg.v('precioGasolinaLitro'))).round();

  int insuranceYear(Vehicle v) {
    final soat = switch (v.kind) {
      VehicleKind.car => cfg.v('soatCarro'),
      VehicleKind.moto => cfg.v('soatMoto'),
      _ => 0.0,
    };
    final voluntary = v.kind.micro ? 0.0 : v.priceCOP * cfg.v('seguroAnual');
    return (soat + voluntary).round();
  }

  /// Impuesto vehicular; los eléctricos tienen tope (Ley 1964 de 2019).
  int taxesYear(Vehicle v) {
    if (v.kind.micro) return 0;
    final rate = v.powertrain == Powertrain.bev ? cfg.v('impuestoElectrico') : cfg.v('impuestoCombustion');
    return (v.priceCOP * rate).round();
  }

  int parkingYear(Vehicle v) => switch (v.kind) {
        VehicleKind.car => (cfg.v('parqueoMes') * 12).round(),
        VehicleKind.moto => (cfg.v('parqueoMotoMes') * 12).round(),
        _ => 0,
      };

  TcoBreakdown breakdown(Vehicle v, double kmPerMonth, int n) {
    final kmYear = kmPerMonth * 12;
    final residual = (v.priceCOP * math.pow(1 - depreciation(v), n)).round();
    return TcoBreakdown(
      purchase: v.priceCOP,
      energy: energyYear(v, kmYear) * n,
      maintenance: v.maintenanceCOPYear * n,
      insurance: insuranceYear(v) * n,
      taxes: taxesYear(v) * n,
      parking: parkingYear(v) * n,
      residual: residual,
    );
  }

  /// Emisiones al año (kg CO₂): gasolina por litro + electricidad por kWh.
  double co2KgYear(Vehicle v, double kmPerMonth) {
    final kmYear = kmPerMonth * 12;
    final g = kmYear * (v.litersPerKm * cfg.v('feGasolinaLitro') + v.kwhPerKm * cfg.v('feRed'));
    return g / 1000;
  }

  List<String> incentives(Vehicle v) {
    if (v.powertrain != Powertrain.bev || v.kind.micro) return const [];
    return const [
      'Impuesto vehicular con tope del 1 % (Ley 1964 de 2019)',
      'Exención de pico y placa para eléctricos (verificar el decreto vigente)',
    ];
  }

  TcoResult compute(Vehicle v, double kmPerMonth) => TcoResult(
        vehicle: v,
        kmPerMonth: kmPerMonth,
        y1: breakdown(v, kmPerMonth, 1),
        y3: breakdown(v, kmPerMonth, 3),
        y5: breakdown(v, kmPerMonth, 5),
        co2KgYear: co2KgYear(v, kmPerMonth),
        incentives: incentives(v),
      );

  /// Orden de la lista: eléctricos y micromovilidad primero, luego costo
  /// total a 5 años y emisiones. Nunca por marca ni por acuerdos.
  static int techRank(Vehicle v) {
    if (v.kind.micro) return 0;
    return switch (v.powertrain) {
      Powertrain.bev => 1,
      Powertrain.phev => 2,
      Powertrain.hev => 3,
      Powertrain.ice => 4,
    };
  }

  /// Costo de cubrir [kmPerMonth] durante un año con alternativas.
  Map<String, int> alternativesYear(double kmPerMonth) {
    final tripsPerMonth = (kmPerMonth / 8).clamp(4, 120).toDouble(); // viajes de ~8 km
    return {
      'Transporte público': (tripsPerMonth * cfg.v('tarifaTransporte') * 12).round(),
      'Bici compartida': (cfg.v('bicicompartidaMes') * 12).round(),
      'Carro compartido': (kmPerMonth * cfg.v('carroCompartidoKm') * 12).round(),
    };
  }
}

/// Calculadora de impacto (guía 7.3): E = d × FE / O ; En = d × CE / O.
class ImpactRow {
  const ImpactRow({required this.label, required this.mode, required this.gCo2, required this.mj, required this.formula});

  final String label;
  final TravelMode mode;
  final double gCo2;
  final double mj;
  final String formula;
}

enum CarFuel { gasoline, electric }

class ImpactCalculator {
  ImpactCalculator([AppConfig? config]) : cfg = config ?? AppConfig.instance;

  final AppConfig cfg;

  List<ImpactRow> compute({required double km, required double carOccupants, CarFuel fuel = CarFuel.gasoline, bool includeMoto = true}) {
    final o = math.max(1.0, carOccupants);
    final feCarE = 0.16 * cfg.v('feRed');
    final feCar = fuel == CarFuel.gasoline ? cfg.v('feCarro') : feCarE;
    final ceCar = fuel == CarFuel.gasoline ? cfg.v('ceCarro') : cfg.v('ceCarroElectrico');
    return [
      ImpactRow(label: 'Caminar', mode: TravelMode.walk, gCo2: 0, mj: km * cfg.v('ceCaminar'), formula: 'FE = 0'),
      ImpactRow(label: 'Bicicleta', mode: TravelMode.bicycle, gCo2: 0, mj: km * cfg.v('ceBici'), formula: 'FE = 0'),
      ImpactRow(
        label: 'Transporte público',
        mode: TravelMode.transit,
        gCo2: km * cfg.v('feTransporte'),
        mj: km * cfg.v('ceTransporte'),
        formula: 'd × ${cfg.v('feTransporte').round()} g por pasajero-km',
      ),
      ImpactRow(
        label: 'Compartido',
        mode: TravelMode.shared,
        gCo2: km * cfg.v('feCarro') / cfg.v('ocupCompartido'),
        mj: km * cfg.v('ceCarro') / cfg.v('ocupCompartido'),
        formula: 'd × ${cfg.v('feCarro').round()} / ${cfg.v('ocupCompartido')}',
      ),
      if (includeMoto)
        ImpactRow(
          label: 'Moto',
          mode: TravelMode.moto,
          gCo2: km * cfg.v('feMoto') / cfg.v('ocupMoto'),
          mj: km * cfg.v('ceMoto') / cfg.v('ocupMoto'),
          formula: 'd × ${cfg.v('feMoto').round()} / ${cfg.v('ocupMoto')}',
        ),
      ImpactRow(
        label: fuel == CarFuel.gasoline ? 'Carro a gasolina' : 'Carro eléctrico',
        mode: TravelMode.car,
        gCo2: km * feCar / o,
        mj: km * ceCar / o,
        formula: 'd × ${feCar.round()} / ${_fmt(o)}',
      ),
    ];
  }

  static String _fmt(double v) => v == v.roundToDouble() ? v.round().toString() : v.toStringAsFixed(1).replaceAll('.', ',');
}
