import 'package:flutter/material.dart';

import '../../state/app_state.dart';
import '../widgets/common.dart';
import 'cost_calculator_tab.dart';
import 'infrastructure_map_tab.dart';
import 'trip_planner_tab.dart';
import 'vehicles_tab.dart';

/// Módulo Comparar: núcleo funcional de la app.
class CompareScreen extends StatefulWidget {
  const CompareScreen({super.key});

  @override
  State<CompareScreen> createState() => _CompareScreenState();
}

class _CompareScreenState extends State<CompareScreen> with SingleTickerProviderStateMixin {
  late final TabController _controller = TabController(length: 4, vsync: this);

  static const _tabs = [
    (Icons.alt_route, 'Recorrido'),
    (Icons.calculate_outlined, '¿Necesito carro?'),
    (Icons.electric_car_outlined, 'Vehículos'),
    (Icons.map_outlined, 'Mapa'),
  ];

  @override
  void initState() {
    super.initState();
    _controller.addListener(() {
      // Sincroniza sin notificar: el estado solo guarda la pestaña actual.
      if (!_controller.indexIsChanging) {
        AppScope.read(context).compareSubTab = _controller.index;
      }
      if (mounted) setState(() {});
    });
  }

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final state = AppScope.of(context);
    if (_controller.index != state.compareSubTab && !_controller.indexIsChanging) {
      // Navegación pedida desde otro módulo (Inicio, Prudencia, Comunidad).
      WidgetsBinding.instance.addPostFrameCallback((_) {
        if (mounted && _controller.index != state.compareSubTab) {
          _controller.animateTo(state.compareSubTab);
        }
      });
    }
    return Scaffold(
      body: Column(
        children: [
          const ScreenHeader(title: 'Comparar'),
          SizedBox(
            height: 52,
            child: ListView.separated(
              scrollDirection: Axis.horizontal,
              padding: const EdgeInsets.symmetric(horizontal: 20),
              itemCount: _tabs.length,
              separatorBuilder: (_, __) => const SizedBox(width: 8),
              itemBuilder: (_, i) => Center(
                child: SelectChip(
                  icon: _tabs[i].$1,
                  label: _tabs[i].$2,
                  selected: _controller.index == i,
                  onTap: () => _controller.animateTo(i),
                ),
              ),
            ),
          ),
          const SizedBox(height: 8),
          Expanded(
            child: TabBarView(
              controller: _controller,
              children: const [
                TripPlannerTab(),
                CostCalculatorTab(),
                VehiclesTab(),
                InfrastructureMapTab(),
              ],
            ),
          ),
        ],
      ),
    );
  }
}
