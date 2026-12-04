import 'package:flutter/material.dart';
import '../../../shared/widgets/module_starter_page.dart';

class AnalyticsPage extends StatelessWidget {
  const AnalyticsPage({super.key});

  @override
  Widget build(BuildContext context) {
    return const ModuleStarterPage(
      title: 'Dashboard Ejecutivo · Analítica',
      subtitle: 'Métricas consolidadas de facturación, canales y rendimiento',
      processGroup: 'Gestión & Control Gerencial',
      assignedBranch: 'feature/analitica-reportes',
      icon: Icons.bar_chart_rounded,
      checklist: [
        '4 tarjetas KPI: Ventas totales (\$140.050.000), Pedidos activos (16), Alertas stock bajo (8), Estado de caja.',
        'Filtros de rango de fecha, comparación mensual y exportar reportes.',
        'Gráfica de ventas diarias (curva suave) + dona de canales por ingresos (\$140,1M).',
      ],
    );
  }
}
