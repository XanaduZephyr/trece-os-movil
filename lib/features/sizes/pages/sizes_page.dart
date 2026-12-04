import 'package:flutter/material.dart';
import '../../../shared/widgets/module_starter_page.dart';

class SizesPage extends StatelessWidget {
  const SizesPage({super.key});

  @override
  Widget build(BuildContext context) {
    return const ModuleStarterPage(
      title: 'Tallas',
      subtitle: 'Administra las tallas disponibles y la guía de medidas en centímetros',
      processGroup: 'Inventario & Entradas',
      assignedBranch: 'feature/tallas-colores',
      icon: Icons.straighten_outlined,
      checklist: [
        'Lista de tallas con toggle ACTIVO / INACTIVO y conteo de productos asociados.',
        'Tabla Guía de medidas · camisetas con unidad explícita en cm (S cm, M cm, L cm, XL cm, Oversize cm).',
        'Formulario Registrar nueva talla con campo "Orden de medida" (no "Orden en catálogo").',
      ],
    );
  }
}
