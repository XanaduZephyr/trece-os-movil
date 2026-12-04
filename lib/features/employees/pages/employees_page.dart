import 'package:flutter/material.dart';
import '../../../core/theme/app_colors.dart';
import '../../../shared/data/mock_data.dart';
import '../../../shared/widgets/kpi_card.dart';
import '../../../shared/widgets/status_badge.dart';
import '../../../shared/widgets/status_toggle.dart';

class EmployeesPage extends StatefulWidget {
  const EmployeesPage({super.key});

  @override
  State<EmployeesPage> createState() => _EmployeesPageState();
}

class _EmployeesPageState extends State<EmployeesPage> {
  static const List<String> _cargos = [
    'Director',
    'Diseño',
    'Corte y confección',
    'Ventas',
    'Bodega',
    'Domicilios',
  ];

  static const List<String> _turnos = [
    'Mañana (07:00 - 15:00)',
    'Jornada (08:30 - 17:30)',
    'Tarde (12:00 - 20:00)',
    'Descanso',
  ];

  late List<Map<String, dynamic>> _employees;
  int _selectedTab = 0; // 0 = Personal, 1 = Agenda & turnos
  String _search = '';
  String _estadoFilter = 'Todos';

  @override
  void initState() {
    super.initState();
    final defaultShifts = [
      'Jornada (08:30 - 17:30)',
      'Mañana (07:00 - 15:00)',
      'Mañana (07:00 - 15:00)',
      'Tarde (12:00 - 20:00)',
      'Jornada (08:30 - 17:30)',
    ];
    _employees = MockData.employees.asMap().entries.map((entry) {
      final map = Map<String, dynamic>.from(entry.value);
      map['turno'] = defaultShifts[entry.key % defaultShifts.length];
      return map;
    }).toList();
  }

  List<Map<String, dynamic>> get _filtered {
    final q = _search.trim().toLowerCase();
    return _employees.where((e) {
      final matchSearch = q.isEmpty ||
          e['nombre'].toString().toLowerCase().contains(q) ||
          e['cargo'].toString().toLowerCase().contains(q) ||
          e['telefono'].toString().toLowerCase().contains(q);
      final matchEstado = _estadoFilter == 'Todos' ||
          e['estado'].toString().toLowerCase() == _estadoFilter.toLowerCase();
      return matchSearch && matchEstado;
    }).toList();
  }

  String _computeInitials(String name) {
    final parts = name
        .trim()
        .split(RegExp(r'\s+'))
        .where((p) => p.isNotEmpty)
        .toList();
    if (parts.isEmpty) return 'EM';
    if (parts.length == 1) {
      return parts.first
          .substring(0, parts.first.length >= 2 ? 2 : 1)
          .toUpperCase();
    }
    return '${parts.first[0]}${parts[1][0]}'.toUpperCase();
  }

  void _openEmployeeDetailModal(Map<String, dynamic> emp) {
    showModalBottomSheet(
      context: context,
      backgroundColor: AppColors.bgCard,
      shape: const RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(top: Radius.circular(20)),
      ),
      builder: (ctx) => Padding(
        padding: const EdgeInsets.all(20),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            Row(
              children: [
                CircleAvatar(
                  radius: 22,
                  backgroundColor: AppColors.emeraldSurface,
                  child: Text(
                    emp['iniciales'].toString(),
                    style: const TextStyle(
                      color: AppColors.emerald,
                      fontWeight: FontWeight.w800,
                    ),
                  ),
                ),
                const SizedBox(width: 12),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        emp['nombre'].toString(),
                        style: const TextStyle(
                          fontSize: 16,
                          fontWeight: FontWeight.w700,
                        ),
                      ),
                      Text(
                        emp['cargo'].toString(),
                        style: const TextStyle(
                          color: AppColors.emerald,
                          fontSize: 12,
                          fontWeight: FontWeight.w600,
                        ),
                      ),
                    ],
                  ),
                ),
                StatusBadge(status: emp['estado'].toString()),
              ],
            ),
            const SizedBox(height: 14),
            const Divider(height: 1),
            const SizedBox(height: 12),
            _DetailRow(label: 'Teléfono', value: emp['telefono'].toString()),
            _DetailRow(label: 'Turno', value: emp['turno'].toString()),
            _DetailRow(label: 'Novedad hoy', value: emp['novedad'].toString()),
            const SizedBox(height: 16),
            Row(
              children: [
                Expanded(
                  child: OutlinedButton.icon(
                    onPressed: () {
                      Navigator.pop(ctx);
                      _openCargoTurnoModal(emp);
                    },
                    style: OutlinedButton.styleFrom(
                      foregroundColor: AppColors.textPrimary,
                      side: const BorderSide(color: AppColors.borderInput),
                      padding: const EdgeInsets.symmetric(vertical: 12),
                    ),
                    icon: const Icon(Icons.work_outline, size: 16),
                    label: const Text('Cargo / Turno'),
                  ),
                ),
                const SizedBox(width: 10),
                Expanded(
                  child: ElevatedButton.icon(
                    onPressed: () {
                      Navigator.pop(ctx);
                      _openEmployeeFormModal(existing: emp);
                    },
                    style: ElevatedButton.styleFrom(
                      backgroundColor: AppColors.emerald,
                      foregroundColor: Colors.black,
                      padding: const EdgeInsets.symmetric(vertical: 12),
                    ),
                    icon: const Icon(Icons.edit_outlined, size: 16),
                    label: const Text(
                      'Editar',
                      style: TextStyle(fontWeight: FontWeight.w700),
                    ),
                  ),
                ),
              ],
            ),
          ],
        ),
      ),
    );
  }

  void _openEmployeeFormModal({Map<String, dynamic>? existing}) {
    final nameCtrl =
        TextEditingController(text: existing?['nombre']?.toString() ?? '');
    final phoneCtrl =
        TextEditingController(text: existing?['telefono']?.toString() ?? '');
    final novedadCtrl = TextEditingController(
      text: existing?['novedad']?.toString() ?? 'Sin novedad',
    );

    final cargosList = List<String>.from(_cargos);
    String selectedCargo = existing?['cargo']?.toString() ?? cargosList.first;
    if (!cargosList.contains(selectedCargo)) cargosList.add(selectedCargo);

    final turnosList = List<String>.from(_turnos);
    String selectedTurno = existing?['turno']?.toString() ?? turnosList.first;
    if (!turnosList.contains(selectedTurno)) turnosList.add(selectedTurno);

    bool activo = (existing?['estado'] ?? 'Activo') == 'Activo';
    String? errorMsg;

    showModalBottomSheet(
      context: context,
      isScrollControlled: true,
      backgroundColor: AppColors.bgCard,
      shape: const RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(top: Radius.circular(20)),
      ),
      builder: (ctx) => StatefulBuilder(
        builder: (ctx, setModalState) => Padding(
          padding: EdgeInsets.fromLTRB(
            20,
            20,
            20,
            MediaQuery.of(ctx).viewInsets.bottom + 20,
          ),
          child: SingleChildScrollView(
            child: Column(
              mainAxisSize: MainAxisSize.min,
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                Text(
                  existing == null ? 'Registrar empleado' : 'Editar empleado',
                  style: const TextStyle(
                    fontSize: 16,
                    fontWeight: FontWeight.w700,
                  ),
                ),
                const SizedBox(height: 14),
                TextField(
                  controller: nameCtrl,
                  decoration: const InputDecoration(
                    labelText: 'Nombre completo',
                    hintText: 'Ej. Mateo Valencia',
                  ),
                ),
                const SizedBox(height: 10),
                TextField(
                  controller: phoneCtrl,
                  keyboardType: TextInputType.phone,
                  decoration: const InputDecoration(
                    labelText: 'Teléfono',
                    hintText: '310 000 0000',
                  ),
                ),
                const SizedBox(height: 10),
                DropdownButtonFormField<String>(
                  initialValue: selectedCargo,
                  dropdownColor: AppColors.bgCard,
                  decoration: const InputDecoration(labelText: 'Cargo'),
                  items: cargosList
                      .map((c) => DropdownMenuItem(value: c, child: Text(c)))
                      .toList(),
                  onChanged: (v) {
                    if (v != null) setModalState(() => selectedCargo = v);
                  },
                ),
                const SizedBox(height: 10),
                DropdownButtonFormField<String>(
                  initialValue: selectedTurno,
                  dropdownColor: AppColors.bgCard,
                  decoration: const InputDecoration(labelText: 'Turno asignado'),
                  items: turnosList
                      .map((t) => DropdownMenuItem(value: t, child: Text(t)))
                      .toList(),
                  onChanged: (v) {
                    if (v != null) setModalState(() => selectedTurno = v);
                  },
                ),
                const SizedBox(height: 10),
                TextField(
                  controller: novedadCtrl,
                  decoration: const InputDecoration(
                    labelText: 'Novedad',
                    hintText: 'Sin novedad',
                  ),
                ),
                const SizedBox(height: 12),
                Row(
                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                  children: [
                    const Text(
                      'Estado',
                      style: TextStyle(
                        color: AppColors.textSecondary,
                        fontSize: 12,
                      ),
                    ),
                    StatusToggle(
                      isActive: activo,
                      onChanged: (v) => setModalState(() => activo = v),
                    ),
                  ],
                ),
                if (errorMsg != null) ...[
                  const SizedBox(height: 10),
                  Text(
                    errorMsg!,
                    style: const TextStyle(color: AppColors.red, fontSize: 12),
                  ),
                ],
                const SizedBox(height: 16),
                ElevatedButton(
                  style: ElevatedButton.styleFrom(
                    backgroundColor: AppColors.emerald,
                    foregroundColor: Colors.black,
                    padding: const EdgeInsets.symmetric(vertical: 13),
                  ),
                  onPressed: () {
                    final nombre = nameCtrl.text.trim();
                    final telefono = phoneCtrl.text.trim();
                    if (nombre.isEmpty || telefono.isEmpty) {
                      setModalState(() {
                        errorMsg = 'Nombre y teléfono son obligatorios.';
                      });
                      return;
                    }
                    setState(() {
                      final novedad = novedadCtrl.text.trim().isEmpty
                          ? 'Sin novedad'
                          : novedadCtrl.text.trim();
                      if (existing != null) {
                        existing['nombre'] = nombre;
                        existing['iniciales'] = _computeInitials(nombre);
                        existing['telefono'] = telefono;
                        existing['cargo'] = selectedCargo;
                        existing['turno'] = selectedTurno;
                        existing['novedad'] = novedad;
                        existing['estado'] = activo ? 'Activo' : 'Inactivo';
                      } else {
                        _employees.insert(0, {
                          'id': DateTime.now().millisecondsSinceEpoch,
                          'iniciales': _computeInitials(nombre),
                          'nombre': nombre,
                          'cargo': selectedCargo,
                          'telefono': telefono,
                          'turno': selectedTurno,
                          'novedad': novedad,
                          'estado': activo ? 'Activo' : 'Inactivo',
                        });
                      }
                    });
                    Navigator.pop(ctx);
                  },
                  child: Text(
                    existing == null ? 'Registrar' : 'Guardar cambios',
                    style: const TextStyle(fontWeight: FontWeight.w700),
                  ),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }

  void _openCargoTurnoModal(Map<String, dynamic> emp) {
    final cargosList = List<String>.from(_cargos);
    String cargo = emp['cargo'].toString();
    if (!cargosList.contains(cargo)) cargosList.add(cargo);

    final turnosList = List<String>.from(_turnos);
    String turno = emp['turno'].toString();
    if (!turnosList.contains(turno)) turnosList.add(turno);

    final novedadCtrl = TextEditingController(text: emp['novedad'].toString());

    showModalBottomSheet(
      context: context,
      isScrollControlled: true,
      backgroundColor: AppColors.bgCard,
      shape: const RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(top: Radius.circular(20)),
      ),
      builder: (ctx) => StatefulBuilder(
        builder: (ctx, setModalState) => Padding(
          padding: EdgeInsets.fromLTRB(
            20,
            20,
            20,
            MediaQuery.of(ctx).viewInsets.bottom + 20,
          ),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              Text(
                'Cargo y turno · ${emp['nombre']}',
                style: const TextStyle(
                  fontSize: 16,
                  fontWeight: FontWeight.w700,
                ),
              ),
              const SizedBox(height: 14),
              DropdownButtonFormField<String>(
                initialValue: cargo,
                dropdownColor: AppColors.bgCard,
                decoration: const InputDecoration(labelText: 'Cargo'),
                items: cargosList
                    .map((c) => DropdownMenuItem(value: c, child: Text(c)))
                    .toList(),
                onChanged: (v) {
                  if (v != null) setModalState(() => cargo = v);
                },
              ),
              const SizedBox(height: 10),
              DropdownButtonFormField<String>(
                initialValue: turno,
                dropdownColor: AppColors.bgCard,
                decoration: const InputDecoration(labelText: 'Turno'),
                items: turnosList
                    .map((t) => DropdownMenuItem(value: t, child: Text(t)))
                    .toList(),
                onChanged: (v) {
                  if (v != null) setModalState(() => turno = v);
                },
              ),
              const SizedBox(height: 10),
              TextField(
                controller: novedadCtrl,
                decoration: const InputDecoration(labelText: 'Novedad del día'),
              ),
              const SizedBox(height: 16),
              ElevatedButton(
                style: ElevatedButton.styleFrom(
                  backgroundColor: AppColors.emerald,
                  foregroundColor: Colors.black,
                  padding: const EdgeInsets.symmetric(vertical: 13),
                ),
                onPressed: () {
                  setState(() {
                    emp['cargo'] = cargo;
                    emp['turno'] = turno;
                    emp['novedad'] = novedadCtrl.text.trim().isEmpty
                        ? 'Sin novedad'
                        : novedadCtrl.text.trim();
                  });
                  Navigator.pop(ctx);
                },
                child: const Text(
                  'Actualizar cargo y turno',
                  style: TextStyle(fontWeight: FontWeight.w700),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final total = _employees.length;
    final active = _employees.where((e) => e['estado'] == 'Activo').length;
    final onShift = _employees
        .where((e) => e['estado'] == 'Activo' && e['turno'] != 'Descanso')
        .length;
    final eventsToday = _employees
        .where((e) =>
            e['novedad'].toString().toLowerCase() != 'sin novedad')
        .length;

    final list = _filtered;

    return ListView(
      padding: const EdgeInsets.all(16),
      children: [
        Row(
          mainAxisAlignment: MainAxisAlignment.spaceBetween,
          children: [
            const Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    'Empleados & Horarios',
                    style: TextStyle(fontSize: 22, fontWeight: FontWeight.w800),
                  ),
                  SizedBox(height: 2),
                  Text(
                    'Gestiona el personal, cargos, estado del equipo y turnos',
                    style: TextStyle(color: AppColors.textMuted, fontSize: 12),
                  ),
                ],
              ),
            ),
            ElevatedButton.icon(
              onPressed: () => _openEmployeeFormModal(),
              style: ElevatedButton.styleFrom(
                backgroundColor: AppColors.emerald,
                foregroundColor: Colors.black,
                padding: const EdgeInsets.symmetric(
                  horizontal: 12,
                  vertical: 10,
                ),
                shape: RoundedRectangleBorder(
                  borderRadius: BorderRadius.circular(10),
                ),
              ),
              icon: const Icon(Icons.add, size: 16),
              label: const Text(
                'Registrar',
                style: TextStyle(fontSize: 12, fontWeight: FontWeight.w700),
              ),
            ),
          ],
        ),
        const SizedBox(height: 14),
        GridView.count(
          crossAxisCount: 2,
          shrinkWrap: true,
          physics: const NeverScrollableScrollPhysics(),
          crossAxisSpacing: 10,
          mainAxisSpacing: 10,
          childAspectRatio: 1.5,
          children: [
            KpiCard(
              title: 'Equipo total',
              value: '$total',
              subtitle: 'Colaboradores registrados',
              icon: Icons.badge_outlined,
              iconColor: AppColors.blue,
              subtitleColor: AppColors.textMuted,
            ),
            KpiCard(
              title: 'Activos',
              value: '$active',
              subtitle: 'Personal habilitado',
              icon: Icons.check_circle_outline,
              iconColor: AppColors.emerald,
            ),
            KpiCard(
              title: 'En turno',
              value: '$onShift',
              subtitle: 'Jornada activa hoy',
              icon: Icons.schedule_rounded,
              iconColor: AppColors.purple,
              subtitleColor: AppColors.textMuted,
            ),
            KpiCard(
              title: 'Eventos hoy',
              value: '$eventsToday',
              subtitle: eventsToday > 0 ? 'Novedades reportadas' : 'Sin novedades',
              icon: Icons.event_note_outlined,
              iconColor: AppColors.amber,
              subtitleColor: AppColors.textMuted,
            ),
          ],
        ),
        const SizedBox(height: 14),

        // Tabs Personal / Agenda & turnos
        Container(
          padding: const EdgeInsets.all(4),
          decoration: BoxDecoration(
            color: AppColors.bgCard,
            borderRadius: BorderRadius.circular(12),
            border: Border.all(color: AppColors.border),
          ),
          child: Row(
            children: [
              Expanded(
                child: _TabPill(
                  label: 'Personal',
                  selected: _selectedTab == 0,
                  onTap: () => setState(() => _selectedTab = 0),
                ),
              ),
              Expanded(
                child: _TabPill(
                  label: 'Agenda & turnos',
                  selected: _selectedTab == 1,
                  onTap: () => setState(() => _selectedTab = 1),
                ),
              ),
            ],
          ),
        ),
        const SizedBox(height: 12),

        if (_selectedTab == 0) ...[
          Row(
            children: [
              Expanded(
                flex: 3,
                child: TextField(
                  onChanged: (v) => setState(() => _search = v),
                  decoration: const InputDecoration(
                    prefixIcon: Icon(Icons.search, size: 18),
                    hintText: 'Buscar por nombre o cargo...',
                  ),
                ),
              ),
              const SizedBox(width: 8),
              Expanded(
                flex: 2,
                child: Container(
                  padding: const EdgeInsets.symmetric(
                    horizontal: 10,
                    vertical: 2,
                  ),
                  decoration: BoxDecoration(
                    color: AppColors.bgCard,
                    borderRadius: BorderRadius.circular(10),
                    border: Border.all(color: AppColors.borderInput),
                  ),
                  child: DropdownButtonHideUnderline(
                    child: DropdownButton<String>(
                      value: _estadoFilter,
                      isExpanded: true,
                      dropdownColor: AppColors.bgCard,
                      style: const TextStyle(color: Colors.white, fontSize: 12),
                      items: const ['Todos', 'Activo', 'Inactivo']
                          .map((e) => DropdownMenuItem(value: e, child: Text(e)))
                          .toList(),
                      onChanged: (v) {
                        if (v != null) setState(() => _estadoFilter = v);
                      },
                    ),
                  ),
                ),
              ),
            ],
          ),
          const SizedBox(height: 10),
          ...list.map((emp) {
            final isActive = emp['estado'] == 'Activo';
            final hasNovedad =
                emp['novedad'].toString().toLowerCase() != 'sin novedad';
            return Card(
              margin: const EdgeInsets.only(bottom: 10),
              child: Padding(
                padding: const EdgeInsets.all(14),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Row(
                      children: [
                        CircleAvatar(
                          radius: 18,
                          backgroundColor: AppColors.emeraldSurface,
                          child: Text(
                            emp['iniciales'].toString(),
                            style: const TextStyle(
                              color: AppColors.emerald,
                              fontWeight: FontWeight.w800,
                              fontSize: 12,
                            ),
                          ),
                        ),
                        const SizedBox(width: 10),
                        Expanded(
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              Text(
                                emp['nombre'].toString(),
                                style: const TextStyle(
                                  fontWeight: FontWeight.w700,
                                  fontSize: 13,
                                ),
                              ),
                              Text(
                                '${emp['cargo']} · ${emp['telefono']}',
                                style: const TextStyle(
                                  color: AppColors.textMuted,
                                  fontSize: 11,
                                ),
                              ),
                            ],
                          ),
                        ),
                        StatusToggle(
                          isActive: isActive,
                          onChanged: (val) => setState(
                            () => emp['estado'] = val ? 'Activo' : 'Inactivo',
                          ),
                        ),
                      ],
                    ),
                    const SizedBox(height: 10),
                    const Divider(height: 1),
                    const SizedBox(height: 8),
                    Row(
                      children: [
                        if (hasNovedad)
                          Container(
                            padding: const EdgeInsets.symmetric(
                              horizontal: 8,
                              vertical: 3,
                            ),
                            decoration: BoxDecoration(
                              color: AppColors.amberSurface,
                              borderRadius: BorderRadius.circular(8),
                              border: Border.all(
                                color: AppColors.amber.withValues(alpha: 0.35),
                              ),
                            ),
                            child: Text(
                              emp['novedad'].toString(),
                              style: const TextStyle(
                                color: AppColors.amber,
                                fontSize: 11,
                                fontWeight: FontWeight.w600,
                              ),
                            ),
                          )
                        else
                          Text(
                            emp['turno'].toString(),
                            style: const TextStyle(
                              color: AppColors.textDim,
                              fontSize: 11,
                            ),
                          ),
                        const Spacer(),
                        _ActionIcon(
                          icon: Icons.visibility_outlined,
                          tooltip: 'Ver detalle',
                          onTap: () => _openEmployeeDetailModal(emp),
                        ),
                        _ActionIcon(
                          icon: Icons.edit_outlined,
                          tooltip: 'Editar empleado',
                          onTap: () => _openEmployeeFormModal(existing: emp),
                        ),
                        _ActionIcon(
                          icon: Icons.work_outline,
                          tooltip: 'Cambiar cargo',
                          onTap: () => _openCargoTurnoModal(emp),
                        ),
                      ],
                    ),
                  ],
                ),
              ),
            );
          }),
        ] else ...[
          ..._employees.map((emp) {
            final onDuty =
                emp['estado'] == 'Activo' && emp['turno'] != 'Descanso';
            return Card(
              margin: const EdgeInsets.only(bottom: 10),
              child: ListTile(
                onTap: () => _openCargoTurnoModal(emp),
                leading: CircleAvatar(
                  backgroundColor: onDuty
                      ? AppColors.emeraldSurface
                      : AppColors.bgCardAlt,
                  child: Icon(
                    Icons.schedule_rounded,
                    size: 18,
                    color: onDuty ? AppColors.emerald : AppColors.textDim,
                  ),
                ),
                title: Text(
                  '${emp['nombre']} · ${emp['cargo']}',
                  style: const TextStyle(
                    fontWeight: FontWeight.w700,
                    fontSize: 13,
                  ),
                ),
                subtitle: Padding(
                  padding: const EdgeInsets.only(top: 4),
                  child: Text(
                    '${emp['turno']} · ${emp['novedad']}',
                    style: const TextStyle(
                      color: AppColors.textMuted,
                      fontSize: 11,
                    ),
                  ),
                ),
                trailing: StatusBadge(
                  status: onDuty ? 'Activo' : 'Inactivo',
                ),
              ),
            );
          }),
        ],
      ],
    );
  }
}

class _TabPill extends StatelessWidget {
  final String label;
  final bool selected;
  final VoidCallback onTap;

  const _TabPill({
    required this.label,
    required this.selected,
    required this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    return GestureDetector(
      onTap: onTap,
      child: AnimatedContainer(
        duration: const Duration(milliseconds: 180),
        padding: const EdgeInsets.symmetric(vertical: 9),
        decoration: BoxDecoration(
          color: selected ? AppColors.emerald : Colors.transparent,
          borderRadius: BorderRadius.circular(9),
        ),
        alignment: Alignment.center,
        child: Text(
          label,
          style: TextStyle(
            color: selected ? Colors.black : AppColors.textMuted,
            fontSize: 12,
            fontWeight: FontWeight.w700,
          ),
        ),
      ),
    );
  }
}

class _ActionIcon extends StatelessWidget {
  final IconData icon;
  final String tooltip;
  final VoidCallback onTap;

  const _ActionIcon({
    required this.icon,
    required this.tooltip,
    required this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    return IconButton(
      tooltip: tooltip,
      visualDensity: VisualDensity.compact,
      constraints: const BoxConstraints(minWidth: 32, minHeight: 32),
      padding: EdgeInsets.zero,
      icon: Icon(icon, size: 17, color: AppColors.textMuted),
      onPressed: onTap,
    );
  }
}

class _DetailRow extends StatelessWidget {
  final String label;
  final String value;

  const _DetailRow({required this.label, required this.value});

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 5),
      child: Row(
        mainAxisAlignment: MainAxisAlignment.spaceBetween,
        children: [
          Text(label,
              style: const TextStyle(color: AppColors.textMuted, fontSize: 12)),
          Text(value,
              style:
                  const TextStyle(fontWeight: FontWeight.w600, fontSize: 12)),
        ],
      ),
    );
  }
}
