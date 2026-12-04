import 'package:flutter/material.dart';
import '../../../shared/widgets/module_starter_page.dart';

class ColorsPage extends StatelessWidget {
  const ColorsPage({super.key});

  @override
  Widget build(BuildContext context) {
    return const ModuleStarterPage(
      title: 'Colores',
      subtitle: 'Administra los colores disponibles del catálogo y su paleta HEX',
      processGroup: 'Inventario & Entradas',
      assignedBranch: 'feature/tallas-colores',
      icon: Icons.palette_outlined,
      checklist: [
        'Lista de colores con círculo de muestra, nombre, stock disponible y toggle ACTIVO / INACTIVO.',
        'Panel/modal Editar color con selector de paleta interactivo + paleta rápida de colección (swatches).',
        'Validación segura de código HEX en tiempo real.',
      ],
    );
  }
}
