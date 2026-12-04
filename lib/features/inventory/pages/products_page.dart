import 'package:flutter/material.dart';
import '../../../shared/widgets/module_starter_page.dart';

class ProductsPage extends StatelessWidget {
  const ProductsPage({super.key});

  @override
  Widget build(BuildContext context) {
    return const ModuleStarterPage(
      title: 'Productos y Categorías',
      subtitle: 'Catálogo con variantes talla/color, precios y alertas de stock',
      processGroup: 'Inventario & Entradas',
      assignedBranch: 'feature/inventario-catalogo',
      icon: Icons.checkroom_outlined,
      checklist: [
        '4 KPIs superiores: Productos, Variantes SKU, Stock total y Bajo mínimo.',
        '3 pestañas unificadas: Productos, Categorías (con conteo dinámico 1:N) y Disponibilidad por talla.',
        'Chips de filtro rápido por categoría y formulario de registro con selector de categoría vinculada.',
      ],
    );
  }
}
