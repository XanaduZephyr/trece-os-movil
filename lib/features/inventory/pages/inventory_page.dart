import 'package:flutter/material.dart';
import '../../../shared/widgets/module_starter_page.dart';

class InventoryPage extends StatelessWidget {
  const InventoryPage({super.key});

  @override
  Widget build(BuildContext context) {
    return const ModuleStarterPage(
      title: 'Inventario de productos',
      subtitle: 'Administra SKUs, variantes y existencias en tiempo real',
      processGroup: 'Inventario & Entradas',
      assignedBranch: 'feature/inventario-catalogo',
      icon: Icons.inventory_2_outlined,
      checklist: [
        'Filtros por tela (240 GSM / 400 GSM), estado (Disponible, Bajo, Crítico) y buscador por SKU/nombre.',
        'Lista con foto en miniatura, talla, stock con color de alerta y acciones (Ver detalle, Ajustar stock, Editar).',
        'Sin panel lateral fijo: el detalle completo y ajuste de existencias se abren en modal bajo demanda.',
      ],
    );
  }
}
