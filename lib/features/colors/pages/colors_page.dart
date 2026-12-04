import 'package:flutter/material.dart';
import '../../../core/theme/app_colors.dart';
import '../../../shared/data/mock_data.dart';
import '../../../shared/widgets/status_toggle.dart';

class ColorsPage extends StatefulWidget {
  const ColorsPage({super.key});

  @override
  State<ColorsPage> createState() => _ColorsPageState();
}

class _ColorsPageState extends State<ColorsPage> {
  static const List<Map<String, dynamic>> _quickSwatches = [
    {'name': 'Negro', 'hex': '#000000', 'colorInt': 0xFF000000},
    {'name': 'Blanco Hueso', 'hex': '#F5F5F0', 'colorInt': 0xFFF5F5F0},
    {'name': 'Gris Carbón', 'hex': '#374151', 'colorInt': 0xFF374151},
    {'name': 'Verde Esmeralda', 'hex': '#00D06C', 'colorInt': 0xFF00D06C},
    {'name': 'Azul Marino', 'hex': '#1E3A8A', 'colorInt': 0xFF1E3A8A},
    {'name': 'Rojo Vino', 'hex': '#991B1B', 'colorInt': 0xFF991B1B},
    {'name': 'Beige Arena', 'hex': '#D6C7B2', 'colorInt': 0xFFD6C7B2},
    {'name': 'Oliva Militar', 'hex': '#4D5D3B', 'colorInt': 0xFF4D5D3B},
    {'name': 'Café Tierra', 'hex': '#4B2E1E', 'colorInt': 0xFF4B2E1E},
    {'name': 'Morado Urbano', 'hex': '#6B21A8', 'colorInt': 0xFF6B21A8},
  ];

  late List<Map<String, dynamic>> _colors;
  String _search = '';
  String _estadoFilter = 'Todos';

  @override
  void initState() {
    super.initState();
    _colors = MockData.colors.map((e) => Map<String, dynamic>.from(e)).toList();
  }

  int _parseHexToInt(String hex) {
    final cleaned = hex.replaceAll('#', '').trim();
    if (RegExp(r'^[0-9A-Fa-f]{6}$').hasMatch(cleaned)) {
      return int.parse('FF$cleaned', radix: 16);
    }
    return 0xFF000000;
  }

  List<Map<String, dynamic>> get _filtered {
    final q = _search.trim().toLowerCase();
    return _colors.where((c) {
      final matchSearch =
          q.isEmpty ||
          c['nombre'].toString().toLowerCase().contains(q) ||
          c['hex'].toString().toLowerCase().contains(q);
      final matchEstado =
          _estadoFilter == 'Todos' ||
          c['estado'].toString().toLowerCase() == _estadoFilter.toLowerCase();
      return matchSearch && matchEstado;
    }).toList();
  }

  void _openColorEditor({Map<String, dynamic>? existing}) {
    final nameCtrl = TextEditingController(text: existing?['nombre']?.toString() ?? 'Nuevo color');
    final hexCtrl = TextEditingController(text: existing?['hex']?.toString() ?? '#1E3A8A');
    bool activo = (existing?['estado'] ?? 'Activo') == 'Activo';

    showModalBottomSheet(
      context: context,
      isScrollControlled: true,
      backgroundColor: AppColors.bgCard,
      shape: const RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(top: Radius.circular(20)),
      ),
      builder: (ctx) => StatefulBuilder(
        builder: (ctx, setModalState) {
          final previewColor = Color(_parseHexToInt(hexCtrl.text));
          return Padding(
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
                  existing == null ? 'Nuevo color' : 'Editar color',
                  style: const TextStyle(fontSize: 16, fontWeight: FontWeight.w700),
                ),
                const SizedBox(height: 14),
                TextField(
                  controller: nameCtrl,
                  decoration: const InputDecoration(labelText: 'Nombre del color'),
                ),
                const SizedBox(height: 12),
                Row(
                  children: [
                    Expanded(
                      child: TextField(
                        controller: hexCtrl,
                        onChanged: (_) => setModalState(() {}),
                        style: const TextStyle(fontFamily: 'monospace'),
                        decoration: const InputDecoration(
                          labelText: 'Código HEX y paleta',
                          hintText: '#00D06C',
                        ),
                      ),
                    ),
                    const SizedBox(width: 10),
                    Container(
                      width: 44,
                      height: 44,
                      decoration: BoxDecoration(
                        color: previewColor,
                        borderRadius: BorderRadius.circular(10),
                        border: Border.all(color: Colors.white30),
                      ),
                    ),
                  ],
                ),
                const SizedBox(height: 12),
                const Text(
                  'Paleta rápida de colección:',
                  style: TextStyle(color: AppColors.textMuted, fontSize: 11),
                ),
                const SizedBox(height: 8),
                Wrap(
                  spacing: 8,
                  runSpacing: 8,
                  children: _quickSwatches.map((swatch) {
                    final selected =
                        hexCtrl.text.trim().toUpperCase() == swatch['hex'].toString().toUpperCase();
                    return GestureDetector(
                      onTap: () => setModalState(() {
                        hexCtrl.text = swatch['hex'].toString();
                        if (nameCtrl.text.trim() == 'Nuevo color' || nameCtrl.text.trim().isEmpty) {
                          nameCtrl.text = swatch['name'].toString();
                        }
                      }),
                      child: Container(
                        width: 34,
                        height: 28,
                        decoration: BoxDecoration(
                          color: Color(swatch['colorInt'] as int),
                          borderRadius: BorderRadius.circular(6),
                          border: Border.all(
                            color: selected ? AppColors.emerald : Colors.white24,
                            width: selected ? 2.2 : 1,
                          ),
                        ),
                      ),
                    );
                  }).toList(),
                ),
                const SizedBox(height: 14),
                Row(
                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                  children: [
                    const Text('Estado', style: TextStyle(fontSize: 13)),
                    StatusToggle(
                      isActive: activo,
                      onChanged: (v) => setModalState(() => activo = v),
                    ),
                  ],
                ),
                const SizedBox(height: 16),
                ElevatedButton(
                  style: ElevatedButton.styleFrom(
                    backgroundColor: AppColors.emerald,
                    foregroundColor: Colors.black,
                    padding: const EdgeInsets.symmetric(vertical: 13),
                  ),
                  onPressed: () {
                    if (nameCtrl.text.trim().isEmpty) return;
                    final finalHex = hexCtrl.text.trim().toUpperCase();
                    final finalColorInt = _parseHexToInt(finalHex);
                    setState(() {
                      if (existing != null) {
                        existing['nombre'] = nameCtrl.text.trim();
                        existing['hex'] = finalHex;
                        existing['colorInt'] = finalColorInt;
                        existing['estado'] = activo ? 'Activo' : 'Inactivo';
                      } else {
                        _colors.add({
                          'id': DateTime.now().millisecondsSinceEpoch,
                          'nombre': nameCtrl.text.trim(),
                          'hex': finalHex,
                          'colorInt': finalColorInt,
                          'productos': 0,
                          'stock': 0,
                          'estado': activo ? 'Activo' : 'Inactivo',
                        });
                      }
                    });
                    Navigator.pop(ctx);
                  },
                  child: const Text('Guardar', style: TextStyle(fontWeight: FontWeight.w700)),
                ),
              ],
            ),
          );
        },
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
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
                  Text('Colores', style: TextStyle(fontSize: 22, fontWeight: FontWeight.w800)),
                  SizedBox(height: 2),
                  Text(
                    'Administra los colores disponibles del catálogo',
                    style: TextStyle(color: AppColors.textMuted, fontSize: 12),
                  ),
                ],
              ),
            ),
            ElevatedButton.icon(
              onPressed: () => _openColorEditor(),
              style: ElevatedButton.styleFrom(
                backgroundColor: AppColors.emerald,
                foregroundColor: Colors.black,
                padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 10),
                shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(10)),
              ),
              icon: const Icon(Icons.add, size: 16),
              label: const Text(
                'Nuevo color',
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
            hintText: 'Buscar color por nombre o código HEX...',
          ),
        ),
        const SizedBox(height: 10),
        Row(
          mainAxisAlignment: MainAxisAlignment.spaceBetween,
          children: [
            Container(
              padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 2),
              decoration: BoxDecoration(
                color: AppColors.bgCard,
                borderRadius: BorderRadius.circular(10),
                border: Border.all(color: AppColors.borderInput),
              ),
              child: DropdownButtonHideUnderline(
                child: DropdownButton<String>(
                  value: _estadoFilter,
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
            Text(
              '${list.length} colores · ${_colors.where((c) => (c['stock'] as int) > 0).length} con stock',
              style: const TextStyle(color: AppColors.textMuted, fontSize: 11),
            ),
          ],
        ),
        const SizedBox(height: 12),

        ...list.map((item) => Card(
              margin: const EdgeInsets.only(bottom: 8),
              child: ListTile(
                onTap: () => _openColorEditor(existing: item),
                leading: Container(
                  width: 26,
                  height: 26,
                  decoration: BoxDecoration(
                    color: Color(item['colorInt'] as int),
                    shape: BoxShape.circle,
                    border: Border.all(color: Colors.white30),
                  ),
                ),
                title: Text(
                  item['nombre'].toString(),
                  style: const TextStyle(fontWeight: FontWeight.w700, fontSize: 13),
                ),
                subtitle: Text(
                  '${item['hex']} · ${item['stock']} und. · ${item['productos']} productos',
                  style: const TextStyle(color: AppColors.textMuted, fontSize: 11),
                ),
                trailing: StatusToggle(
                  isActive: item['estado'] == 'Activo',
                  onChanged: (val) =>
                      setState(() => item['estado'] = val ? 'Activo' : 'Inactivo'),
                ),
              ),
            )),
      ],
    );
  }
}
