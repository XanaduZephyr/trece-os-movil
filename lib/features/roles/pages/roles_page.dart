import 'package:flutter/material.dart';
import '../../../shared/widgets/module_starter_page.dart';

class RolesPage extends StatelessWidget {
  const RolesPage({super.key});

  @override
  Widget build(BuildContext context) {
    return const ModuleStarterPage(
      title: 'Gestión de roles',
      subtitle: 'Administra los roles del sistema y sus permisos por módulo',
      processGroup: 'Gobierno & Seguridad',
      assignedBranch: 'feature/gobierno-seguridad',
      icon: Icons.verified_user_outlined,
      checklist: [
        '4 KPIs superiores: Roles activos (4), Usuarios con rol (5), Módulos controlados (7), Último cambio.',
        'Tabla limpia con solo: Rol, Usuarios, Estado (toggle ACTIVO / INACTIVO) y Acciones.',
        'Permisos detallados ocultos por defecto: se abren en modal al tocar la fila o el icono de ojo (👁).',
      ],
    );
  }
}
