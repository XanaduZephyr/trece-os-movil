import 'package:flutter/material.dart';
import '../../../shared/widgets/module_starter_page.dart';

class CrmPage extends StatelessWidget {
  const CrmPage({super.key});

  @override
  Widget build(BuildContext context) {
    return const ModuleStarterPage(
      title: 'Clientes',
      subtitle: 'Gestiona el directorio de clientes y sus datos de contacto',
      processGroup: 'Relación con Clientes',
      assignedBranch: 'feature/entradas-crm',
      icon: Icons.person_search_outlined,
      checklist: [
        'Buscador + filtros por ciudad y estado, sin panel lateral de pedidos (el historial vive en Pedidos).',
        'Modal ligero de ficha de contacto (teléfono, correo, ciudad y botón WhatsApp).',
        'Formulario modal Nuevo cliente.',
      ],
    );
  }
}
