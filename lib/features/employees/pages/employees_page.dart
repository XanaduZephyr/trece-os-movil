import 'package:flutter/material.dart';
import '../../../shared/widgets/module_starter_page.dart';

class EmployeesPage extends StatelessWidget {
  const EmployeesPage({super.key});

  @override
  Widget build(BuildContext context) {
    return const ModuleStarterPage(
      title: 'Empleados & Horarios',
      subtitle: 'Gestiona el personal, cargos, estado del equipo y turnos',
      processGroup: 'Gobierno & Seguridad',
      assignedBranch: 'feature/gobierno-seguridad',
      icon: Icons.badge_outlined,
      checklist: [
        '4 KPIs: Equipo total, Activos, En turno, Eventos hoy (o tabs Personal / Agenda & turnos).',
        'Lista limpia de ancho completo con toggle ACTIVO / INACTIVO y acciones (Ver, Editar, Cargo).',
        'Modal Registrar empleado y modal de detalle.',
      ],
    );
  }
}
