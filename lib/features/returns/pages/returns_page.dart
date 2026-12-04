import 'package:flutter/material.dart';
import '../../../shared/widgets/module_starter_page.dart';

class ReturnsPage extends StatelessWidget {
  const ReturnsPage({super.key});

  @override
  Widget build(BuildContext context) {
    return const ModuleStarterPage(
      title: 'Solicitudes de devolución',
      subtitle: 'Gestiona devoluciones, garantías y logística inversa',
      processGroup: 'Ventas y Pedidos',
      assignedBranch: 'feature/ventas-pedidos',
      icon: Icons.assignment_return_outlined,
      checklist: [
        '3 tarjetas KPI en la parte superior: Tasa de devolución (3,1%), Tiempo resolución (2,4 días), Reintegrado (11 und.).',
        'Tabs por estado (Todas, Pendientes, En revisión, Aprobadas, Rechazadas).',
        'Modal/detalle con pestañas Información, Evidencia y acciones (Aprobar, Rechazar, Reintegrar al inventario).',
      ],
    );
  }
}
