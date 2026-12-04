import 'package:flutter/material.dart';
import '../../../core/theme/app_colors.dart';
import '../../../shared/data/mock_data.dart';
import '../../../shared/utils/formatters.dart';
import '../../../shared/widgets/status_badge.dart';
import '../../../shared/widgets/status_toggle.dart';

class CrmPage extends StatefulWidget {
  const CrmPage({super.key});

  @override
  State<CrmPage> createState() => _CrmPageState();
}

class _CrmPageState extends State<CrmPage> {
  late List<Map<String, dynamic>> _customers;
  String _search = '';
  String _ciudadFilter = 'Todas';
  String _estadoFilter = 'Todos';

  @override
  void initState() {
    super.initState();
    _customers = MockData.customers
        .map((c) => Map<String, dynamic>.from(c))
        .toList();
  }

  List<String> get _cityOptions {
    final cities = _customers
        .map((c) => c['ciudad'].toString())
        .toSet()
        .toList()
      ..sort();
    return ['Todas', ...cities];
  }

  List<Map<String, dynamic>> get _filtered {
    final q = _search.trim().toLowerCase();
    return _customers.where((c) {
      final matchSearch = q.isEmpty ||
          c['nombre'].toString().toLowerCase().contains(q) ||
          c['email'].toString().toLowerCase().contains(q) ||
          c['telefono'].toString().toLowerCase().contains(q) ||
          c['ciudad'].toString().toLowerCase().contains(q);
      final matchCiudad =
          _ciudadFilter == 'Todas' || c['ciudad'] == _ciudadFilter;
      final matchEstado = _estadoFilter == 'Todos' ||
          c['estado'].toString().toLowerCase() == _estadoFilter.toLowerCase();
      return matchSearch && matchCiudad && matchEstado;
    }).toList();
  }

  String _computeInitials(String name) {
    final parts = name
        .trim()
        .split(RegExp(r'\s+'))
        .where((p) => p.isNotEmpty)
        .toList();
    if (parts.isEmpty) return 'CL';
    if (parts.length == 1) {
      return parts.first.substring(0, parts.first.length >= 2 ? 2 : 1).toUpperCase();
    }
    return '${parts.first[0]}${parts[1][0]}'.toUpperCase();
  }

  void _openNewCustomerModal({Map<String, dynamic>? existing}) {
    final nameCtrl =
        TextEditingController(text: existing?['nombre']?.toString() ?? '');
    final phoneCtrl =
        TextEditingController(text: existing?['telefono']?.toString() ?? '');
    final emailCtrl =
        TextEditingController(text: existing?['email']?.toString() ?? '');
    final cityCtrl = TextEditingController(
      text: existing?['ciudad']?.toString() ?? 'Medellín, Ant.',
    );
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
        builder: (ctx, setModalState) {
          return Padding(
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
                    existing == null ? 'Nuevo cliente' : 'Editar cliente',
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
                      hintText: 'Ej. Laura Restrepo',
                    ),
                  ),
                  const SizedBox(height: 10),
                  Row(
                    children: [
                      Expanded(
                        child: TextField(
                          controller: phoneCtrl,
                          keyboardType: TextInputType.phone,
                          decoration: const InputDecoration(
                            labelText: 'Teléfono / WhatsApp',
                            hintText: '300 000 0000',
                          ),
                        ),
                      ),
                      const SizedBox(width: 10),
                      Expanded(
                        child: TextField(
                          controller: cityCtrl,
                          decoration: const InputDecoration(
                            labelText: 'Ciudad',
                            hintText: 'Medellín, Ant.',
                          ),
                        ),
                      ),
                    ],
                  ),
                  const SizedBox(height: 10),
                  TextField(
                    controller: emailCtrl,
                    keyboardType: TextInputType.emailAddress,
                    decoration: const InputDecoration(
                      labelText: 'Correo electrónico',
                      hintText: 'cliente@correo.com',
                    ),
                  ),
                  const SizedBox(height: 12),
                  Row(
                    mainAxisAlignment: MainAxisAlignment.spaceBetween,
                    children: [
                      const Text(
                        'Estado del cliente',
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
                      final email = emailCtrl.text.trim();
                      final ciudad = cityCtrl.text.trim();

                      if (nombre.isEmpty || telefono.isEmpty) {
                        setModalState(() {
                          errorMsg = 'Nombre y teléfono son obligatorios.';
                        });
                        return;
                      }

                      setState(() {
                        if (existing != null) {
                          existing['nombre'] = nombre;
                          existing['iniciales'] = _computeInitials(nombre);
                          existing['telefono'] = telefono;
                          existing['email'] =
                              email.isEmpty ? 'sin-correo@cliente.com' : email;
                          existing['ciudad'] =
                              ciudad.isEmpty ? 'Medellín, Ant.' : ciudad;
                          existing['estado'] = activo ? 'Activo' : 'Inactivo';
                        } else {
                          _customers.insert(0, {
                            'id': DateTime.now().millisecondsSinceEpoch,
                            'iniciales': _computeInitials(nombre),
                            'nombre': nombre,
                            'email':
                                email.isEmpty ? 'sin-correo@cliente.com' : email,
                            'telefono': telefono,
                            'ciudad':
                                ciudad.isEmpty ? 'Medellín, Ant.' : ciudad,
                            'pedidos': 0,
                            'totalCompras': 0,
                            'estado': activo ? 'Activo' : 'Inactivo',
                          });
                        }
                      });
                      Navigator.pop(ctx);
                    },
                    child: Text(
                      existing == null ? 'Guardar cliente' : 'Actualizar cliente',
                      style: const TextStyle(fontWeight: FontWeight.w700),
                    ),
                  ),
                ],
              ),
            ),
          );
        },
      ),
    );
  }

  void _openContactModal(Map<String, dynamic> customer) {
    final phoneDigits =
        customer['telefono'].toString().replaceAll(RegExp(r'[^0-9]'), '');
    final waNumber = phoneDigits.startsWith('57') ? phoneDigits : '57$phoneDigits';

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
                    customer['iniciales'].toString(),
                    style: const TextStyle(
                      color: AppColors.emerald,
                      fontWeight: FontWeight.w800,
                      fontSize: 14,
                    ),
                  ),
                ),
                const SizedBox(width: 12),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        customer['nombre'].toString(),
                        style: const TextStyle(
                          fontSize: 16,
                          fontWeight: FontWeight.w700,
                        ),
                      ),
                      const SizedBox(height: 2),
                      Text(
                        '${customer['pedidos']} pedidos · ${formatCurrency(customer['totalCompras'] as num)}',
                        style: const TextStyle(
                          color: AppColors.textMuted,
                          fontSize: 12,
                        ),
                      ),
                    ],
                  ),
                ),
                StatusBadge(status: customer['estado'].toString()),
              ],
            ),
            const SizedBox(height: 14),
            const Divider(height: 1),
            const SizedBox(height: 12),
            _ContactInfoRow(
              icon: Icons.phone_outlined,
              label: 'Teléfono',
              value: customer['telefono'].toString(),
            ),
            _ContactInfoRow(
              icon: Icons.email_outlined,
              label: 'Correo',
              value: customer['email'].toString(),
            ),
            _ContactInfoRow(
              icon: Icons.location_on_outlined,
              label: 'Ciudad',
              value: customer['ciudad'].toString(),
            ),
            const SizedBox(height: 16),
            Row(
              children: [
                Expanded(
                  child: OutlinedButton.icon(
                    onPressed: () {
                      Navigator.pop(ctx);
                      _openNewCustomerModal(existing: customer);
                    },
                    style: OutlinedButton.styleFrom(
                      foregroundColor: AppColors.textPrimary,
                      side: const BorderSide(color: AppColors.borderInput),
                      padding: const EdgeInsets.symmetric(vertical: 12),
                      shape: RoundedRectangleBorder(
                        borderRadius: BorderRadius.circular(10),
                      ),
                    ),
                    icon: const Icon(Icons.edit_outlined, size: 16),
                    label: const Text('Editar ficha'),
                  ),
                ),
                const SizedBox(width: 10),
                Expanded(
                  child: ElevatedButton.icon(
                    onPressed: () {
                      Navigator.pop(ctx);
                      ScaffoldMessenger.of(context).showSnackBar(
                        SnackBar(
                          content: Text(
                            'Abriendo chat WhatsApp con ${customer['nombre']} (+$waNumber)',
                          ),
                        ),
                      );
                    },
                    style: ElevatedButton.styleFrom(
                      backgroundColor: AppColors.emerald,
                      foregroundColor: Colors.black,
                      padding: const EdgeInsets.symmetric(vertical: 12),
                      shape: RoundedRectangleBorder(
                        borderRadius: BorderRadius.circular(10),
                      ),
                    ),
                    icon: const Icon(Icons.chat_outlined, size: 16),
                    label: const Text(
                      'WhatsApp',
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

  @override
  Widget build(BuildContext context) {
    final list = _filtered;
    final cities = _cityOptions;
    if (!cities.contains(_ciudadFilter)) {
      _ciudadFilter = 'Todas';
    }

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
                    'Clientes',
                    style: TextStyle(fontSize: 22, fontWeight: FontWeight.w800),
                  ),
                  SizedBox(height: 2),
                  Text(
                    'Gestiona el directorio de clientes y sus datos de contacto',
                    style: TextStyle(color: AppColors.textMuted, fontSize: 12),
                  ),
                ],
              ),
            ),
            ElevatedButton.icon(
              onPressed: () => _openNewCustomerModal(),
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
                'Nuevo cliente',
                style: TextStyle(fontSize: 12, fontWeight: FontWeight.w700),
              ),
            ),
          ],
        ),
        const SizedBox(height: 14),
        TextField(
          onChanged: (v) => setState(() => _search = v),
          decoration: const InputDecoration(
            prefixIcon: Icon(Icons.search, size: 18),
            hintText: 'Buscar por nombre, correo, teléfono o ciudad...',
          ),
        ),
        const SizedBox(height: 10),
        Row(
          children: [
            Expanded(
              child: _DropdownBox(
                value: _ciudadFilter,
                items: cities,
                onChanged: (v) => setState(() => _ciudadFilter = v),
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
          '${list.length} clientes · ${_customers.where((c) => c['estado'] == 'Activo').length} activos',
          style: const TextStyle(color: AppColors.textMuted, fontSize: 12),
        ),
        const SizedBox(height: 8),
        if (list.isEmpty)
          const Card(
            child: Padding(
              padding: EdgeInsets.all(24),
              child: Center(
                child: Text(
                  'No hay clientes que coincidan con el filtro.',
                  style: TextStyle(color: AppColors.textMuted, fontSize: 12),
                ),
              ),
            ),
          )
        else
          ...list.map((item) {
            return Card(
              margin: const EdgeInsets.only(bottom: 10),
              child: ListTile(
                onTap: () => _openContactModal(item),
                leading: CircleAvatar(
                  backgroundColor: AppColors.emeraldSurface,
                  child: Text(
                    item['iniciales'].toString(),
                    style: const TextStyle(
                      color: AppColors.emerald,
                      fontWeight: FontWeight.w800,
                      fontSize: 12,
                    ),
                  ),
                ),
                title: Row(
                  children: [
                    Expanded(
                      child: Text(
                        item['nombre'].toString(),
                        overflow: TextOverflow.ellipsis,
                        style: const TextStyle(
                          fontWeight: FontWeight.w700,
                          fontSize: 13,
                        ),
                      ),
                    ),
                    const SizedBox(width: 8),
                    StatusBadge(status: item['estado'].toString()),
                  ],
                ),
                subtitle: Padding(
                  padding: const EdgeInsets.only(top: 4),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        '${item['ciudad']} · ${item['telefono']}',
                        style: const TextStyle(
                          color: AppColors.textSecondary,
                          fontSize: 11,
                        ),
                      ),
                      const SizedBox(height: 2),
                      Text(
                        '${item['email']} · ${item['pedidos']} pedidos',
                        overflow: TextOverflow.ellipsis,
                        style: const TextStyle(
                          color: AppColors.textMuted,
                          fontSize: 11,
                        ),
                      ),
                    ],
                  ),
                ),
                trailing: const Icon(
                  Icons.chevron_right_rounded,
                  color: AppColors.textDim,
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

class _ContactInfoRow extends StatelessWidget {
  final IconData icon;
  final String label;
  final String value;

  const _ContactInfoRow({
    required this.icon,
    required this.label,
    required this.value,
  });

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 6),
      child: Row(
        children: [
          Icon(icon, size: 16, color: AppColors.emerald),
          const SizedBox(width: 10),
          SizedBox(
            width: 68,
            child: Text(
              label,
              style: const TextStyle(color: AppColors.textMuted, fontSize: 12),
            ),
          ),
          Expanded(
            child: Text(
              value,
              style: const TextStyle(fontWeight: FontWeight.w600, fontSize: 12),
            ),
          ),
        ],
      ),
    );
  }
}
