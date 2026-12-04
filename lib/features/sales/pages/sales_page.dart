import 'package:flutter/material.dart';
import '../../../shared/widgets/module_starter_page.dart';

class SalesPage extends StatelessWidget {
  const SalesPage({super.key});

  @override
  Widget build(BuildContext context) {
    return const ModuleStarterPage(
      title: 'Ventas',
      subtitle: 'Consulta el detalle de cada venta directamente en la tabla, cobra y despacha',
      processGroup: 'Ventas y Pedidos',
      assignedBranch: 'feature/ventas-pedidos',
      icon: Icons.receipt_long_outlined,
      checklist: [
        '4 tarjetas KPI superiores: Ventas de hoy, Ticket promedio, Pagos pendientes, Por despachar.',
        'Buscador + filtros por canal (POS, Web, WhatsApp) y estado de pago.',
        'Lista expandible: al tocar una venta se despliega el detalle de SKUs, subtotal, descuento y registro de pago.',
      ],
    );
  }
}
