import 'package:flutter/material.dart';
import '../../../core/theme/app_colors.dart';
import '../../../shared/data/mock_data.dart';
import '../../../shared/widgets/kpi_card.dart';
import '../../../shared/widgets/status_badge.dart';
import '../../../shared/widgets/status_toggle.dart';

class UsersPage extends StatefulWidget {
  const UsersPage({super.key});

  @override
  State<UsersPage> createState() => _UsersPageState();
}

class _UsersPageState extends State<UsersPage> {
  late List<Map<String, dynamic>> _users;
  String _search = '';
  String _rolFilter = 'Todos';
  String _estadoFilter = 'Todos';

  @override
  void initState() {
    super.initState();
    _users = MockData.users.map((u) => Map<String, dynamic>.from(u)).toList();
  }

  List<String> get _roleOptions {
    final baseRoles = MockData.roles.map((r) => r['nombre'].toString()).toSet();
    for (final u in _users) {
      baseRoles.add(u['rol'].toString());
    }
    final sorted = baseRoles.toList()..sort();
    return ['Todos', ...sorted];
  }

  List<Map<String, dynamic>> get _filtered {
    final q = _search.trim().toLowerCase();
    return _users.where((u) {
      final matchSearch = q.isEmpty ||
          u['nombre'].toString().toLowerCase().contains(q) ||
          u['email'].toString().toLowerCase().contains(q) ||
          u['rol'].toString().toLowerCase().contains(q);
      final matchRol = _rolFilter == 'Todos' || u['rol'] == _rolFilter;
      final matchEstado = _estadoFilter == 'Todos' ||
          u['estado'].toString().toLowerCase() == _estadoFilter.toLowerCase();
      return matchSearch && matchRol && matchEstado;
    }).toList();
  }

  String _computeInitials(String name) {
    final parts = name
        .trim()
        .split(RegExp(r'\s+'))
        .where((p) => p.isNotEmpty)
        .toList();
    if (parts.isEmpty) return 'US';
    if (parts.length == 1) {
      return parts.first
          .substring(0, parts.first.length >= 2 ? 2 : 1)
          .toUpperCase();
    }
    return '${parts.first[0]}${parts[1][0]}'.toUpperCase();
  }

  void _openUserDetailModal(Map<String, dynamic> user) {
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
                    user['iniciales'].toString(),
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
                        user['nombre'].toString(),
                        style: const TextStyle(
                          fontSize: 16,
                          fontWeight: FontWeight.w700,
                        ),
                      ),
                      Text(
                        user['email'].toString(),
                        style: const TextStyle(
                          color: AppColors.textMuted,
                          fontSize: 12,
                        ),
                      ),
                    ],
                  ),
                ),
                StatusBadge(status: user['estado'].toString()),
              ],
            ),
            const SizedBox(height: 14),
            const Divider(height: 1),
            const SizedBox(height: 12),
            _DetailRow(label: 'Rol asignado', value: user['rol'].toString()),
            _DetailRow(
              label: 'Último acceso',
              value: user['ultimoAcceso'].toString(),
            ),
            _DetailRow(label: 'Estado', value: user['estado'].toString()),
            const SizedBox(height: 16),
            Row(
              children: [
                Expanded(
                  child: OutlinedButton.icon(
                    onPressed: () {
                      Navigator.pop(ctx);
                      _openChangeRoleModal(user);
                    },
                    style: OutlinedButton.styleFrom(
                      foregroundColor: AppColors.textPrimary,
                      side: const BorderSide(color: AppColors.borderInput),
                      padding: const EdgeInsets.symmetric(vertical: 12),
                    ),
                    icon: const Icon(Icons.verified_user_outlined, size: 16),
                    label: const Text('Cambiar rol'),
                  ),
                ),
                const SizedBox(width: 10),
                Expanded(
                  child: ElevatedButton.icon(
                    onPressed: () {
                      Navigator.pop(ctx);
                      _openUserFormModal(existing: user);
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

  void _openUserFormModal({Map<String, dynamic>? existing}) {
    final nameCtrl =
        TextEditingController(text: existing?['nombre']?.toString() ?? '');
    final emailCtrl =
        TextEditingController(text: existing?['email']?.toString() ?? '');
    final roles = MockData.roles.map((r) => r['nombre'].toString()).toList();
    String selectedRol = existing?['rol']?.toString() ?? roles.first;
    if (!roles.contains(selectedRol)) {
      roles.add(selectedRol);
    }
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
                  existing == null ? 'Nuevo usuario' : 'Editar usuario',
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
                    hintText: 'Ej. Sofía Mendoza',
                  ),
                ),
                const SizedBox(height: 10),
                TextField(
                  controller: emailCtrl,
                  keyboardType: TextInputType.emailAddress,
                  decoration: const InputDecoration(
                    labelText: 'Correo corporativo',
                    hintText: 'usuario@trecebarrio.com',
                  ),
                ),
                const SizedBox(height: 10),
                DropdownButtonFormField<String>(
                  initialValue: selectedRol,
                  dropdownColor: AppColors.bgCard,
                  decoration: const InputDecoration(labelText: 'Rol asignado'),
                  items: roles
                      .map((r) => DropdownMenuItem(value: r, child: Text(r)))
                      .toList(),
                  onChanged: (v) {
                    if (v != null) setModalState(() => selectedRol = v);
                  },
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
                    final email = emailCtrl.text.trim();
                    if (nombre.isEmpty || email.isEmpty) {
                      setModalState(() {
                        errorMsg = 'Nombre y correo son obligatorios.';
                      });
                      return;
                    }
                    setState(() {
                      if (existing != null) {
                        existing['nombre'] = nombre;
                        existing['iniciales'] = _computeInitials(nombre);
                        existing['email'] = email;
                        existing['rol'] = selectedRol;
                        existing['estado'] = activo ? 'Activo' : 'Inactivo';
                      } else {
                        _users.insert(0, {
                          'id': DateTime.now().millisecondsSinceEpoch,
                          'iniciales': _computeInitials(nombre),
                          'nombre': nombre,
                          'email': email,
                          'rol': selectedRol,
                          'estado': activo ? 'Activo' : 'Inactivo',
                          'ultimoAcceso': 'Hoy · Nuevo',
                        });
                      }
                    });
                    Navigator.pop(ctx);
                  },
                  child: Text(
                    existing == null ? 'Crear usuario' : 'Guardar cambios',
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

  void _openChangeRoleModal(Map<String, dynamic> user) {
    final roles = MockData.roles.map((r) => r['nombre'].toString()).toList();
    String selected = user['rol'].toString();
    if (!roles.contains(selected)) {
      roles.add(selected);
    }

    showModalBottomSheet(
      context: context,
      backgroundColor: AppColors.bgCard,
      shape: const RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(top: Radius.circular(20)),
      ),
      builder: (ctx) => StatefulBuilder(
        builder: (ctx, setModalState) => Padding(
          padding: const EdgeInsets.all(20),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              Text(
                'Cambiar rol · ${user['nombre']}',
                style: const TextStyle(
                  fontSize: 16,
                  fontWeight: FontWeight.w700,
                ),
              ),
              const SizedBox(height: 12),
              ...roles.map(
                (r) => ListTile(
                  dense: true,
                  contentPadding: EdgeInsets.zero,
                  leading: Icon(
                    selected == r
                        ? Icons.radio_button_checked
                        : Icons.radio_button_off,
                    color: selected == r
                        ? AppColors.emerald
                        : AppColors.textDim,
                    size: 20,
                  ),
                  title: Text(r, style: const TextStyle(fontSize: 13)),
                  onTap: () => setModalState(() => selected = r),
                ),
              ),
              const SizedBox(height: 12),
              ElevatedButton(
                style: ElevatedButton.styleFrom(
                  backgroundColor: AppColors.emerald,
                  foregroundColor: Colors.black,
                  padding: const EdgeInsets.symmetric(vertical: 13),
                ),
                onPressed: () {
                  setState(() => user['rol'] = selected);
                  Navigator.pop(ctx);
                },
                child: const Text(
                  'Aplicar rol',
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
    final list = _filtered;
    final total = _users.length;
    final activeCount = _users.where((u) => u['estado'] == 'Activo').length;
    final inactiveCount = total - activeCount;
    final todaySessions = _users
        .where((u) => u['ultimoAcceso'].toString().startsWith('Hoy'))
        .length;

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
                    'Usuarios',
                    style: TextStyle(fontSize: 22, fontWeight: FontWeight.w800),
                  ),
                  SizedBox(height: 2),
                  Text(
                    'Administra los usuarios del sistema, su rol y su acceso',
                    style: TextStyle(color: AppColors.textMuted, fontSize: 12),
                  ),
                ],
              ),
            ),
            ElevatedButton.icon(
              onPressed: () => _openUserFormModal(),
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
              icon: const Icon(Icons.person_add_alt_1_outlined, size: 16),
              label: const Text(
                'Nuevo',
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
              title: 'Usuarios registrados',
              value: '$total',
              subtitle: 'Equipo habilitado',
              icon: Icons.group_outlined,
              iconColor: AppColors.blue,
              subtitleColor: AppColors.textMuted,
            ),
            KpiCard(
              title: 'Activos',
              value: '$activeCount',
              subtitle: 'Con acceso vigente',
              icon: Icons.verified_outlined,
              iconColor: AppColors.emerald,
            ),
            KpiCard(
              title: 'Inactivos',
              value: '$inactiveCount',
              subtitle: 'Acceso suspendido',
              icon: Icons.block_outlined,
              iconColor: AppColors.red,
              subtitleColor: AppColors.textMuted,
            ),
            KpiCard(
              title: 'Sesiones hoy',
              value: '$todaySessions',
              subtitle: 'Últimas 24 horas',
              icon: Icons.login_rounded,
              iconColor: AppColors.purple,
              subtitleColor: AppColors.textMuted,
            ),
          ],
        ),
        const SizedBox(height: 14),
        TextField(
          onChanged: (v) => setState(() => _search = v),
          decoration: const InputDecoration(
            prefixIcon: Icon(Icons.search, size: 18),
            hintText: 'Buscar por nombre, correo o rol...',
          ),
        ),
        const SizedBox(height: 10),
        Row(
          children: [
            Expanded(
              child: _DropdownBox(
                value: _rolFilter,
                items: _roleOptions,
                onChanged: (v) => setState(() => _rolFilter = v),
              ),
            ),
            const SizedBox(width: 8),
            Expanded(
              child: _DropdownBox(
                value: _estadoFilter,
                items: const ['Todos', 'Activo', 'Inactivo'],
                onChanged: (v) => setState(() => _estadoFilter = v),
              ),
            ),
          ],
        ),
        const SizedBox(height: 10),
        Text(
          '${list.length} usuarios mostrados',
          style: const TextStyle(color: AppColors.textMuted, fontSize: 12),
        ),
        const SizedBox(height: 8),
        ...list.map((user) {
          final isActive = user['estado'] == 'Activo';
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
                          user['iniciales'].toString(),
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
                              user['nombre'].toString(),
                              style: const TextStyle(
                                fontWeight: FontWeight.w700,
                                fontSize: 13,
                              ),
                            ),
                            Text(
                              user['email'].toString(),
                              overflow: TextOverflow.ellipsis,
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
                          () => user['estado'] = val ? 'Activo' : 'Inactivo',
                        ),
                      ),
                    ],
                  ),
                  const SizedBox(height: 10),
                  const Divider(height: 1),
                  const SizedBox(height: 8),
                  Row(
                    children: [
                      Container(
                        padding: const EdgeInsets.symmetric(
                          horizontal: 8,
                          vertical: 4,
                        ),
                        decoration: BoxDecoration(
                          color: AppColors.bgCardAlt,
                          borderRadius: BorderRadius.circular(8),
                          border: Border.all(color: AppColors.borderInput),
                        ),
                        child: Text(
                          user['rol'].toString(),
                          style: const TextStyle(
                            color: AppColors.textSecondary,
                            fontSize: 11,
                            fontWeight: FontWeight.w600,
                          ),
                        ),
                      ),
                      const SizedBox(width: 8),
                      Expanded(
                        child: Text(
                          'Acceso: ${user['ultimoAcceso']}',
                          overflow: TextOverflow.ellipsis,
                          style: const TextStyle(
                            color: AppColors.textDim,
                            fontSize: 11,
                          ),
                        ),
                      ),
                      _RowActionIcon(
                        icon: Icons.visibility_outlined,
                        tooltip: 'Ver detalle',
                        onTap: () => _openUserDetailModal(user),
                      ),
                      _RowActionIcon(
                        icon: Icons.edit_outlined,
                        tooltip: 'Editar usuario',
                        onTap: () => _openUserFormModal(existing: user),
                      ),
                      _RowActionIcon(
                        icon: Icons.swap_horiz_rounded,
                        tooltip: 'Cambiar rol',
                        onTap: () => _openChangeRoleModal(user),
                      ),
                    ],
                  ),
                ],
              ),
            ),
          );
        }),
      ],
    );
  }
}

class _DropdownBox extends StatelessWidget {
  final String value;
  final List<String> items;
  final ValueChanged<String> onChanged;

  const _DropdownBox({
    required this.value,
    required this.items,
    required this.onChanged,
  });

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 2),
      decoration: BoxDecoration(
        color: AppColors.bgCard,
        borderRadius: BorderRadius.circular(10),
        border: Border.all(color: AppColors.borderInput),
      ),
      child: DropdownButtonHideUnderline(
        child: DropdownButton<String>(
          value: value,
          isExpanded: true,
          dropdownColor: AppColors.bgCard,
          style: const TextStyle(color: Colors.white, fontSize: 12),
          items: items
              .map((e) => DropdownMenuItem(value: e, child: Text(e)))
              .toList(),
          onChanged: (v) {
            if (v != null) onChanged(v);
          },
        ),
      ),
    );
  }
}

class _RowActionIcon extends StatelessWidget {
  final IconData icon;
  final String tooltip;
  final VoidCallback onTap;

  const _RowActionIcon({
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
