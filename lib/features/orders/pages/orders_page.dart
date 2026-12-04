import 'package:flutter/material.dart';
import '../../../shared/widgets/module_starter_page.dart';

class OrdersPage extends StatelessWidget {
  const OrdersPage({super.key});

  @override
  Widget build(BuildContext context) {
    return const ModuleStarterPage(
      title: 'Pedidos',
      subtitle: 'Gestiona, cambia el estado directamente y consulta el historial del cliente',
      processGroup: 'Ventas y Pedidos',
      assignedBranch: 'feature/ventas-pedidos',
      icon: Icons.local_shipping_outlined,
      checklist: [
        'Tabs de estado con contadores dinámicos (Todos, Pendientes, Pagados, En envío, Entregados).',
        'Selector de estado directo en cada fila (Pendiente, Pagado, En envío, Entregado).',
        'BottomSheet / detalle con historial del cliente, últimos pedidos y botón Enviar WhatsApp.',
      ],
    );
  }
}
