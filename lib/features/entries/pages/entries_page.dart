import 'package:flutter/material.dart';
import '../../../shared/widgets/module_starter_page.dart';

class EntriesPage extends StatelessWidget {
  const EntriesPage({super.key});

  @override
  Widget build(BuildContext context) {
    return const ModuleStarterPage(
      title: 'Entradas',
      subtitle: 'Registra y consulta las entradas de mercancía desde talleres',
      processGroup: 'Inventario & Entradas',
      assignedBranch: 'feature/entradas-crm',
      icon: Icons.factory_outlined,
      checklist: [
        '3 KPIs: Unidades · Sep (223), Costo entradas (\$5.893.000), Movimientos pendientes (1).',
        'Buscador + filtros por taller (Aranjuez, Castilla, Robledo, Manrique) y estado (Recibido, Pendiente, Anulado).',
        'Botón + Registrar entrada y acciones por lote (Ver detalle, Ajustar existencias, Anular movimiento).',
      ],
    );
  }
}
