import 'package:flutter/material.dart';
import '../../../shared/widgets/module_starter_page.dart';

class UsersPage extends StatelessWidget {
  const UsersPage({super.key});

  @override
  Widget build(BuildContext context) {
    return const ModuleStarterPage(
      title: 'Usuarios',
      subtitle: 'Administra los usuarios del sistema, su rol y su acceso',
      processGroup: 'Gobierno & Seguridad',
      assignedBranch: 'feature/gobierno-seguridad',
      icon: Icons.manage_accounts_outlined,
      checklist: [
        '4 KPIs superiores: Usuarios registrados, Activos, Inactivos, Sesiones hoy.',
        'Columna Estado unificada con toggle ACTIVO / INACTIVO (sin columna redundante de Acceso).',
        'Acciones por fila: Ver detalle, Editar usuario y Cambiar rol.',
      ],
    );
  }
}
