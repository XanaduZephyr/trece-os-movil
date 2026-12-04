import 'package:flutter/material.dart';
import '../../../core/theme/app_colors.dart';
import '../../../shared/data/mock_data.dart';
import '../../../shared/widgets/kpi_card.dart';
import '../../../shared/widgets/status_toggle.dart';

class RolesPage extends StatefulWidget {
  const RolesPage({super.key});

  @override
  State<RolesPage> createState() => _RolesPageState();
}

class _RolesPageState extends State<RolesPage> {
  static const List<String> _controlledModules = [
    'Dashboard & Analítica',
    'Ventas & Caja',
    'Pedidos & Devoluciones',
    'Inventario & Catálogo',
    'Entradas & Atributos',
    'Clientes (CRM)',
    'Gobierno & Seguridad',
  ];

  late List<Map<String, dynamic>> _roles;
  late Map<int, Map<String, Map<String, bool>>> _permissionsByRole;
  String _lastChange = 'Hoy';

  @override
  void initState() {
    super.initState();
    _roles = MockData.roles.map((r) => Map<String, dynamic>.from(r)).toList();
    _permissionsByRole = {
      1: _buildModulePerms(ver: true, crear: true, editar: true, eliminar: true),
      2: {
        'Dashboard & Analítica': _permSet(ver: true),
        'Ventas & Caja': _permSet(),
        'Pedidos & Devoluciones': _permSet(ver: true),
        'Inventario & Catálogo': _permSet(ver: true, crear: true, editar: true),
        'Entradas & Atributos': _permSet(ver: true, crear: true, editar: true),
        'Clientes (CRM)': _permSet(),
        'Gobierno & Seguridad': _permSet(),
      },
      3: {
        'Dashboard & Analítica': _permSet(ver: true),
        'Ventas & Caja': _permSet(ver: true, crear: true, editar: true),
        'Pedidos & Devoluciones': _permSet(ver: true, crear: true, editar: true),
        'Inventario & Catálogo': _permSet(ver: true),
        'Entradas & Atributos': _permSet(),
        'Clientes (CRM)': _permSet(ver: true, crear: true, editar: true),
        'Gobierno & Seguridad': _permSet(),
      },
      4: {
        'Dashboard & Analítica': _permSet(),
        'Ventas & Caja': _permSet(),
        'Pedidos & Devoluciones': _permSet(ver: true, editar: true),
        'Inventario & Catálogo': _permSet(),
        'Entradas & Atributos': _permSet(),
        'Clientes (CRM)': _permSet(ver: true),
        'Gobierno & Seguridad': _permSet(),
      },
    };
  }

  Map<String, bool> _permSet({
    bool ver = false,
    bool crear = false,
    bool editar = false,
    bool eliminar = false,
  }) =>
      {
        'Ver': ver,
        'Crear': crear,
        'Editar': editar,
        'Eliminar': eliminar,
      };

  Map<String, Map<String, bool>> _buildModulePerms({
    bool ver = false,
    bool crear = false,
    bool editar = false,
    bool eliminar = false,
  }) {
    return {
      for (final module in _controlledModules)
        module: _permSet(
          ver: ver,
          crear: crear,
          editar: editar,
          eliminar: eliminar,
        ),
    };
  }

  void _openPermissionsModal(Map<String, dynamic> role) {
    final roleId = role['id'] as int;
    final currentPerms = _permissionsByRole[roleId] ?? _buildModulePerms();
    final draft = {
      for (final entry in currentPerms.entries)
        entry.key: Map<String, bool>.from(entry.value),
    };

    showModalBottomSheet(
      context: context,
      isScrollControlled: true,
      backgroundColor: AppColors.bgCard,
      shape: const RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(top: Radius.circular(20)),
      ),
      builder: (ctx) => StatefulBuilder(
        builder: (ctx, setModalState) => DraggableScrollableSheet(
          initialChildSize: 0.78,
          maxChildSize: 0.92,
          minChildSize: 0.5,
          expand: false,
          builder: (_, scrollController) => Column(
            children: [
              const SizedBox(height: 10),
              Container(
                width: 40,
                height: 4,
                decoration: BoxDecoration(
                  color: AppColors.borderInput,
                  borderRadius: BorderRadius.circular(99),
                ),
              ),
              Padding(
                padding: const EdgeInsets.fromLTRB(20, 14, 20, 10),
                child: Row(
                  children: [
                    Container(
                      width: 36,
                      height: 36,
                      decoration: BoxDecoration(
                        color: AppColors.emeraldSurface,
                        borderRadius: BorderRadius.circular(10),
                      ),
                      child: const Icon(
                        Icons.verified_user_outlined,
                        color: AppColors.emerald,
                        size: 18,
                      ),
                    ),
                    const SizedBox(width: 12),
                    Expanded(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text(
                            'Permisos · ${role['nombre']}',
                            style: const TextStyle(
                              fontSize: 16,
                              fontWeight: FontWeight.w700,
                            ),
                          ),
                          Text(
                            role['descripcion'].toString(),
                            style: const TextStyle(
                              color: AppColors.textMuted,
                              fontSize: 11,
                            ),
                          ),
                        ],
                      ),
                    ),
                  ],
                ),
              ),
              const Divider(height: 1),
              Expanded(
                child: ListView.builder(
                  controller: scrollController,
                  padding: const EdgeInsets.all(16),
                  itemCount: _controlledModules.length,
                  itemBuilder: (_, idx) {
                    final mod = _controlledModules[idx];
                    final flags = draft[mod]!;
                    return Container(
                      margin: const EdgeInsets.only(bottom: 10),
                      padding: const EdgeInsets.all(12),
                      decoration: BoxDecoration(
                        color: AppColors.bgCardAlt,
                        borderRadius: BorderRadius.circular(12),
                        border: Border.all(color: AppColors.border),
                      ),
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text(
                            mod,
                            style: const TextStyle(
                              fontWeight: FontWeight.w700,
                              fontSize: 13,
                            ),
                          ),
                          const SizedBox(height: 8),
                          Wrap(
                            spacing: 8,
                            runSpacing: 6,
                            children: ['Ver', 'Crear', 'Editar', 'Eliminar']
                                .map((action) {
                              final enabled = flags[action] ?? false;
                              return FilterChip(
                                label: Text(
                                  action,
                                  style: TextStyle(
                                    fontSize: 11,
                                    fontWeight: FontWeight.w600,
                                    color: enabled
                                        ? Colors.black
                                        : AppColors.textMuted,
                                  ),
                                ),
                                selected: enabled,
                                selectedColor: AppColors.emerald,
                                backgroundColor: AppColors.bgCard,
                                checkmarkColor: Colors.black,
                                side: BorderSide(
                                  color: enabled
                                      ? AppColors.emerald
                                      : AppColors.borderInput,
                                ),
                                onSelected: (val) =>
                                    setModalState(() => flags[action] = val),
                              );
                            }).toList(),
                          ),
                        ],
                      ),
                    );
                  },
                ),
              ),
              Padding(
                padding: const EdgeInsets.fromLTRB(16, 8, 16, 16),
                child: SizedBox(
                  width: double.infinity,
                  child: ElevatedButton(
                    style: ElevatedButton.styleFrom(
                      backgroundColor: AppColors.emerald,
                      foregroundColor: Colors.black,
                      padding: const EdgeInsets.symmetric(vertical: 13),
                    ),
                    onPressed: () {
                      setState(() {
                        _permissionsByRole[roleId] = draft;
                        _lastChange = 'Hace un momento';
                      });
                      Navigator.pop(ctx);
                      ScaffoldMessenger.of(context).showSnackBar(
                        SnackBar(
                          content: Text(
                            'Permisos actualizados para ${role['nombre']}',
                          ),
                        ),
                      );
                    },
                    child: const Text(
                      'Guardar permisos',
                      style: TextStyle(fontWeight: FontWeight.w700),
                    ),
                  ),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }

  void _openNewRoleModal() {
    final nameCtrl = TextEditingController();
    final descCtrl = TextEditingController();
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
          child: Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              const Text(
                'Nuevo rol',
                style: TextStyle(fontSize: 16, fontWeight: FontWeight.w700),
              ),
              const SizedBox(height: 14),
              TextField(
                controller: nameCtrl,
                decoration: const InputDecoration(
                  labelText: 'Nombre del rol',
                  hintText: 'Ej. Auditor de Inventario',
                ),
              ),
              const SizedBox(height: 10),
              TextField(
                controller: descCtrl,
                decoration: const InputDecoration(
                  labelText: 'Descripción breve',
                  hintText: 'Ej. Consulta de stock y reportes',
                ),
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
                  if (nombre.isEmpty) {
                    setModalState(
                      () => errorMsg = 'El nombre del rol es obligatorio.',
                    );
                    return;
                  }
                  final newId = DateTime.now().millisecondsSinceEpoch;
                  setState(() {
                    _roles.add({
                      'id': newId,
                      'nombre': nombre,
                      'descripcion': descCtrl.text.trim().isEmpty
                          ? 'Rol personalizado'
                          : descCtrl.text.trim(),
                      'usuarios': 0,
                      'estado': 'Activo',
                    });
                    _permissionsByRole[newId] = _buildModulePerms(ver: true);
                    _lastChange = 'Hace un momento';
                  });
                  Navigator.pop(ctx);
                },
                child: const Text(
                  'Crear rol',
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
    final activeRoles = _roles.where((r) => r['estado'] == 'Activo').length;
    final assignedUsers = _roles.fold<int>(
      0,
      (sum, r) => sum + ((r['usuarios'] as int?) ?? 0),
    );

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
                    'Gestión de roles',
                    style: TextStyle(fontSize: 22, fontWeight: FontWeight.w800),
                  ),
                  SizedBox(height: 2),
                  Text(
                    'Administra los roles del sistema y sus permisos por módulo',
                    style: TextStyle(color: AppColors.textMuted, fontSize: 12),
                  ),
                ],
              ),
            ),
            ElevatedButton.icon(
              onPressed: _openNewRoleModal,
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
                'Nuevo rol',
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
              title: 'Roles activos',
              value: '$activeRoles',
              subtitle: 'De ${_roles.length} configurados',
              icon: Icons.verified_user_outlined,
              iconColor: AppColors.emerald,
            ),
            KpiCard(
              title: 'Usuarios con rol',
              value: '$assignedUsers',
              subtitle: 'Asignaciones activas',
              icon: Icons.people_outline_rounded,
              iconColor: AppColors.blue,
              subtitleColor: AppColors.textMuted,
            ),
            KpiCard(
              title: 'Módulos controlados',
              value: '${_controlledModules.length}',
              subtitle: 'Control RBAC por vista',
              icon: Icons.grid_view_outlined,
              iconColor: AppColors.purple,
              subtitleColor: AppColors.textMuted,
            ),
            KpiCard(
              title: 'Último cambio',
              value: _lastChange,
              subtitle: 'Auditoría de permisos',
              icon: Icons.history_rounded,
              iconColor: AppColors.amber,
              subtitleColor: AppColors.textMuted,
            ),
          ],
        ),
        const SizedBox(height: 14),
        Container(
          decoration: BoxDecoration(
            color: AppColors.bgCard,
            borderRadius: BorderRadius.circular(14),
            border: Border.all(color: AppColors.border),
          ),
          child: Column(
            children: [
              const Padding(
                padding: EdgeInsets.fromLTRB(14, 12, 14, 10),
                child: Row(
                  children: [
                    Expanded(
                      flex: 4,
                      child: Text(
                        'ROL',
                        style: TextStyle(
                          color: AppColors.textDim,
                          fontSize: 10,
                          fontWeight: FontWeight.w700,
                          letterSpacing: 0.6,
                        ),
                      ),
                    ),
                    SizedBox(
                      width: 62,
                      child: Text(
                        'USUARIOS',
                        textAlign: TextAlign.center,
                        style: TextStyle(
                          color: AppColors.textDim,
                          fontSize: 10,
                          fontWeight: FontWeight.w700,
                          letterSpacing: 0.6,
                        ),
                      ),
                    ),
                    SizedBox(width: 8),
                    SizedBox(
                      width: 110,
                      child: Text(
                        'ESTADO',
                        textAlign: TextAlign.center,
                        style: TextStyle(
                          color: AppColors.textDim,
                          fontSize: 10,
                          fontWeight: FontWeight.w700,
                          letterSpacing: 0.6,
                        ),
                      ),
                    ),
                    SizedBox(
                      width: 36,
                      child: Text(
                        'VER',
                        textAlign: TextAlign.center,
                        style: TextStyle(
                          color: AppColors.textDim,
                          fontSize: 10,
                          fontWeight: FontWeight.w700,
                          letterSpacing: 0.6,
                        ),
                      ),
                    ),
                  ],
                ),
              ),
              const Divider(height: 1),
              ..._roles.asMap().entries.map((entry) {
                final idx = entry.key;
                final role = entry.value;
                final isActive = role['estado'] == 'Activo';
                return Column(
                  children: [
                    InkWell(
                      onTap: () => _openPermissionsModal(role),
                      child: Padding(
                        padding: const EdgeInsets.symmetric(
                          horizontal: 14,
                          vertical: 12,
                        ),
                        child: Row(
                          children: [
                            Expanded(
                              flex: 4,
                              child: Column(
                                crossAxisAlignment: CrossAxisAlignment.start,
                                children: [
                                  Text(
                                    role['nombre'].toString(),
                                    style: const TextStyle(
                                      fontWeight: FontWeight.w700,
                                      fontSize: 13,
                                    ),
                                  ),
                                  const SizedBox(height: 2),
                                  Text(
                                    role['descripcion'].toString(),
                                    maxLines: 1,
                                    overflow: TextOverflow.ellipsis,
                                    style: const TextStyle(
                                      color: AppColors.textMuted,
                                      fontSize: 11,
                                    ),
                                  ),
                                ],
                              ),
                            ),
                            SizedBox(
                              width: 62,
                              child: Center(
                                child: Container(
                                  padding: const EdgeInsets.symmetric(
                                    horizontal: 8,
                                    vertical: 3,
                                  ),
                                  decoration: BoxDecoration(
                                    color: AppColors.bgCardAlt,
                                    borderRadius: BorderRadius.circular(8),
                                    border: Border.all(
                                      color: AppColors.borderInput,
                                    ),
                                  ),
                                  child: Text(
                                    '${role['usuarios']}',
                                    style: const TextStyle(
                                      fontWeight: FontWeight.w700,
                                      fontSize: 12,
                                    ),
                                  ),
                                ),
                              ),
                            ),
                            const SizedBox(width: 8),
                            StatusToggle(
                              isActive: isActive,
                              onChanged: (val) => setState(() {
                                role['estado'] = val ? 'Activo' : 'Inactivo';
                                _lastChange = 'Hace un momento';
                              }),
                            ),
                            SizedBox(
                              width: 36,
                              child: IconButton(
                                tooltip: 'Ver permisos',
                                padding: EdgeInsets.zero,
                                constraints: const BoxConstraints(
                                  minWidth: 32,
                                  minHeight: 32,
                                ),
                                icon: const Icon(
                                  Icons.visibility_outlined,
                                  size: 18,
                                  color: AppColors.emerald,
                                ),
                                onPressed: () => _openPermissionsModal(role),
                              ),
                            ),
                          ],
                        ),
                      ),
                    ),
                    if (idx < _roles.length - 1) const Divider(height: 1),
                  ],
                );
              }),
            ],
          ),
        ),
        const SizedBox(height: 10),
        const Text(
          'Toca un rol o el ícono de ojo para ver y editar sus permisos por módulo.',
          style: TextStyle(color: AppColors.textDim, fontSize: 11),
        ),
      ],
    );
  }
}
