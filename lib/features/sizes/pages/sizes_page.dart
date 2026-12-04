import 'package:flutter/material.dart';
import '../../../core/theme/app_colors.dart';
import '../../../shared/data/mock_data.dart';
import '../../../shared/widgets/status_toggle.dart';

class SizesPage extends StatefulWidget {
  const SizesPage({super.key});

  @override
  State<SizesPage> createState() => _SizesPageState();
}

class _SizesPageState extends State<SizesPage> {
  late List<Map<String, dynamic>> _sizes;
  String _search = '';
  String _estadoFilter = 'Todos';

  @override
  void initState() {
    super.initState();
    _sizes = MockData.sizes.map((e) => Map<String, dynamic>.from(e)).toList();
  }

  List<Map<String, dynamic>> get _filtered {
    final q = _search.trim().toLowerCase();
    return _sizes.where((s) {
      final matchSearch =
          q.isEmpty ||
          s['talla'].toString().toLowerCase().contains(q) ||
          s['descripcion'].toString().toLowerCase().contains(q);
      final matchEstado =
          _estadoFilter == 'Todos' ||
          s['estado'].toString().toLowerCase() == _estadoFilter.toLowerCase();
      return matchSearch && matchEstado;
    }).toList();
  }

  void _openSizeForm({Map<String, dynamic>? existing}) {
    final tallaCtrl = TextEditingController(text: existing?['talla']?.toString() ?? '');
    final descCtrl = TextEditingController(text: existing?['descripcion']?.toString() ?? '');
    final ordenCtrl = TextEditingController(
      text: (existing?['orden'] ?? (_sizes.length + 1)).toString(),
    );
    bool activa = (existing?['estado'] ?? 'Activo') == 'Activo';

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
                existing == null ? 'Registrar nueva talla' : 'Editar talla',
                style: const TextStyle(fontSize: 16, fontWeight: FontWeight.w700),
              ),
              const SizedBox(height: 14),
              TextField(
                controller: tallaCtrl,
                decoration: const InputDecoration(
                  labelText: 'Talla',
                  hintText: 'Ej. XXL',
                ),
              ),
              const SizedBox(height: 10),
              TextField(
                controller: descCtrl,
                decoration: const InputDecoration(
                  labelText: 'Descripción',
                  hintText: 'Ej. Doble extra grande',
                ),
              ),
              const SizedBox(height: 10),
              TextField(
                controller: ordenCtrl,
                keyboardType: TextInputType.number,
                decoration: const InputDecoration(
                  labelText: 'Orden de medida',
                ),
              ),
              const SizedBox(height: 12),
              Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [
                  const Text('Estado', style: TextStyle(fontSize: 13)),
                  StatusToggle(
                    isActive: activa,
                    onChanged: (v) => setModalState(() => activa = v),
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
                  if (tallaCtrl.text.trim().isEmpty) return;
                  setState(() {
                    if (existing != null) {
                      existing['talla'] = tallaCtrl.text.trim();
                      existing['descripcion'] = descCtrl.text.trim();
                      existing['orden'] = int.tryParse(ordenCtrl.text) ?? existing['orden'];
                      existing['estado'] = activa ? 'Activo' : 'Inactivo';
                    } else {
                      _sizes.add({
                        'id': DateTime.now().millisecondsSinceEpoch,
                        'talla': tallaCtrl.text.trim(),
                        'descripcion': descCtrl.text.trim().isEmpty
                            ? 'Talla de colección'
                            : descCtrl.text.trim(),
                        'productos': 0,
                        'orden': int.tryParse(ordenCtrl.text) ?? (_sizes.length + 1),
                        'estado': activa ? 'Activo' : 'Inactivo',
                      });
                    }
                  });
                  Navigator.pop(ctx);
                },
                child: const Text('Guardar', style: TextStyle(fontWeight: FontWeight.w700)),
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
                  Text('Tallas', style: TextStyle(fontSize: 22, fontWeight: FontWeight.w800)),
                  SizedBox(height: 2),
                  Text(
                    'Administra las tallas disponibles para tus productos',
                    style: TextStyle(color: AppColors.textMuted, fontSize: 12),
                  ),
                ],
              ),
            ),
            ElevatedButton.icon(
              onPressed: () => _openSizeForm(),
              style: ElevatedButton.styleFrom(
                backgroundColor: AppColors.emerald,
                foregroundColor: Colors.black,
                padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 10),
                shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(10)),
              ),
              icon: const Icon(Icons.add, size: 16),
              label: const Text(
                'Nueva talla',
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
            hintText: 'Buscar talla...',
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
              '${list.length} tallas · 167 productos asociados',
              style: const TextStyle(color: AppColors.textMuted, fontSize: 11),
            ),
          ],
        ),
        const SizedBox(height: 12),

        ...list.map((item) => Card(
              margin: const EdgeInsets.only(bottom: 8),
              child: ListTile(
                onTap: () => _openSizeForm(existing: item),
                title: Row(
                  children: [
                    Text(
                      item['talla'].toString(),
                      style: const TextStyle(fontWeight: FontWeight.w800, fontSize: 14),
                    ),
                    const SizedBox(width: 8),
                    Expanded(
                      child: Text(
                        item['descripcion'].toString(),
                        overflow: TextOverflow.ellipsis,
                        style: const TextStyle(color: AppColors.textMuted, fontSize: 12),
                      ),
                    ),
                  ],
                ),
                subtitle: Text(
                  '${item['productos']} productos asociados · Orden de medida: ${item['orden']}',
                  style: const TextStyle(color: AppColors.textDim, fontSize: 11),
                ),
                trailing: Row(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    StatusToggle(
                      isActive: item['estado'] == 'Activo',
                      onChanged: (val) =>
                          setState(() => item['estado'] = val ? 'Activo' : 'Inactivo'),
                    ),
                    IconButton(
                      icon: const Icon(Icons.delete_outline, size: 18, color: AppColors.textMuted),
                      onPressed: () => setState(() => _sizes.remove(item)),
                    ),
                  ],
                ),
              ),
            )),
        const SizedBox(height: 14),

        // Guía de medidas en cm (Mockup 11)
        Card(
          child: Padding(
            padding: const EdgeInsets.all(14),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                const Row(
                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                  children: [
                    Row(
                      children: [
                        Icon(Icons.straighten, size: 16, color: AppColors.emerald),
                        SizedBox(width: 8),
                        Text(
                          'Guía de medidas · camisetas',
                          style: TextStyle(fontWeight: FontWeight.w700, fontSize: 13),
                        ),
                      ],
                    ),
                    Text(
                      'Centímetros (cm)',
                      style: TextStyle(color: AppColors.textDim, fontSize: 11),
                    ),
                  ],
                ),
                const SizedBox(height: 10),
                const Divider(height: 1),
                const SizedBox(height: 8),
                const Row(
                  children: [
                    Expanded(
                      flex: 2,
                      child: Text('Medida', style: TextStyle(color: AppColors.textMuted, fontSize: 10)),
                    ),
                    Expanded(child: Text('S (cm)', textAlign: TextAlign.center, style: TextStyle(color: AppColors.textMuted, fontSize: 10))),
                    Expanded(child: Text('M (cm)', textAlign: TextAlign.center, style: TextStyle(color: AppColors.textMuted, fontSize: 10))),
                    Expanded(child: Text('L (cm)', textAlign: TextAlign.center, style: TextStyle(color: AppColors.textMuted, fontSize: 10))),
                    Expanded(child: Text('XL (cm)', textAlign: TextAlign.center, style: TextStyle(color: AppColors.textMuted, fontSize: 10))),
                    Expanded(child: Text('OS (cm)', textAlign: TextAlign.center, style: TextStyle(color: AppColors.emerald, fontSize: 10, fontWeight: FontWeight.w700))),
                  ],
                ),
                const SizedBox(height: 6),
                ...MockData.sizeGuideCamisetas.map((row) => Padding(
                      padding: const EdgeInsets.symmetric(vertical: 6),
                      child: Row(
                        children: [
                          Expanded(
                            flex: 2,
                            child: Text(row['medida'].toString(), style: const TextStyle(fontSize: 11, fontWeight: FontWeight.w600)),
                          ),
                          Expanded(child: Text('${row['s']} cm', textAlign: TextAlign.center, style: const TextStyle(fontSize: 11, fontFamily: 'monospace'))),
                          Expanded(child: Text('${row['m']} cm', textAlign: TextAlign.center, style: const TextStyle(fontSize: 11, fontFamily: 'monospace'))),
                          Expanded(child: Text('${row['l']} cm', textAlign: TextAlign.center, style: const TextStyle(fontSize: 11, fontFamily: 'monospace'))),
                          Expanded(child: Text('${row['xl']} cm', textAlign: TextAlign.center, style: const TextStyle(fontSize: 11, fontFamily: 'monospace'))),
                          Expanded(
                            child: Text(
                              '${row['oversize']} cm',
                              textAlign: TextAlign.center,
                              style: const TextStyle(fontSize: 11, color: AppColors.emerald, fontWeight: FontWeight.w700, fontFamily: 'monospace'),
                            ),
                          ),
                        ],
                      ),
                    )),
              ],
            ),
          ),
        ),
      ],
    );
  }
}
