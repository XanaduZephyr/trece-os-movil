import 'package:flutter/material.dart';
import '../../../core/theme/app_colors.dart';
import '../../../shared/data/mock_data.dart';
import '../../../shared/utils/formatters.dart';
import '../../../shared/widgets/kpi_card.dart';
import '../../../shared/widgets/status_badge.dart';

class EntriesPage extends StatefulWidget {
  const EntriesPage({super.key});

  @override
  State<EntriesPage> createState() => _EntriesPageState();
}

class _EntriesPageState extends State<EntriesPage> {
  late List<Map<String, dynamic>> _entries;
  String _search = '';
  String _tallerFilter = 'Todos';
  String _estadoFilter = 'Todos';

  @override
  void initState() {
    super.initState();
    _entries = MockData.entries.map((e) => Map<String, dynamic>.from(e)).toList();
  }

  List<Map<String, dynamic>> get _filtered {
    final q = _search.trim().toLowerCase();
    return _entries.where((item) {
      final matchSearch =
          q.isEmpty ||
          item['lote'].toString().toLowerCase().contains(q) ||
          item['taller'].toString().toLowerCase().contains(q);
      final matchTaller = _tallerFilter == 'Todos' || item['taller'] == _tallerFilter;
      final matchEstado =
          _estadoFilter == 'Todos' ||
          item['estado'].toString().toLowerCase() == _estadoFilter.toLowerCase();
      return matchSearch && matchTaller && matchEstado;
    }).toList();
  }

  void _openNewEntryModal() {
    final tallerCtrl = TextEditingController(text: 'Taller Aranjuez');
    final unitsCtrl = TextEditingController(text: '30');
    final costCtrl = TextEditingController(text: '950000');

    showModalBottomSheet(
      context: context,
      isScrollControlled: true,
      backgroundColor: AppColors.bgCard,
      shape: const RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(top: Radius.circular(20)),
      ),
      builder: (ctx) => Padding(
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
              'Registrar entrada de mercancía',
              style: TextStyle(fontSize: 16, fontWeight: FontWeight.w700),
            ),
            const SizedBox(height: 14),
            TextField(
              controller: tallerCtrl,
              decoration: const InputDecoration(labelText: 'Taller de confección'),
            ),
            const SizedBox(height: 10),
            Row(
              children: [
                Expanded(
                  child: TextField(
                    controller: unitsCtrl,
                    keyboardType: TextInputType.number,
                    decoration: const InputDecoration(labelText: 'Unidades'),
                  ),
                ),
                const SizedBox(width: 10),
                Expanded(
                  child: TextField(
                    controller: costCtrl,
                    keyboardType: TextInputType.number,
                    decoration: const InputDecoration(labelText: 'Costo total (COP)'),
                  ),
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
                final nextNum = _entries.length + 1;
                setState(() {
                  _entries.insert(0, {
                    'id': DateTime.now().millisecondsSinceEpoch,
                    'lote': 'LT-2026-${nextNum.toString().padLeft(3, '0')}',
                    'taller': tallerCtrl.text.trim().isEmpty
                        ? 'Taller Aranjuez'
                        : tallerCtrl.text.trim(),
                    'unidades': int.tryParse(unitsCtrl.text) ?? 30,
                    'costoTotal': int.tryParse(costCtrl.text) ?? 950000,
                    'estado': 'Recibido',
                    'fecha': '24/09/2026',
                  });
                });
                Navigator.pop(ctx);
              },
              child: const Text(
                'Guardar entrada',
                style: TextStyle(fontWeight: FontWeight.w700),
              ),
            ),
          ],
        ),
      ),
    );
  }

  void _openDetailModal(Map<String, dynamic> entry) {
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
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                Text(
                  entry['lote'].toString(),
                  style: const TextStyle(
                    color: AppColors.emerald,
                    fontSize: 16,
                    fontWeight: FontWeight.w800,
                    fontFamily: 'monospace',
                  ),
                ),
                StatusBadge(status: entry['estado'].toString()),
              ],
            ),
            const SizedBox(height: 12),
            _DetailRow(label: 'Taller', value: entry['taller'].toString()),
            _DetailRow(label: 'Unidades recibidas', value: '${entry['unidades']} und.'),
            _DetailRow(
              label: 'Costo de entrada',
              value: formatCurrency(entry['costoTotal'] as num),
            ),
            _DetailRow(label: 'Fecha recepción', value: entry['fecha'].toString()),
            const SizedBox(height: 14),
            if (entry['estado'] != 'Anulado')
              SizedBox(
                width: double.infinity,
                child: OutlinedButton.icon(
                  style: OutlinedButton.styleFrom(
                    foregroundColor: AppColors.red,
                    side: BorderSide(color: AppColors.red.withValues(alpha: 0.45)),
                  ),
                  onPressed: () {
                    setState(() => entry['estado'] = 'Anulado');
                    Navigator.pop(ctx);
                  },
                  icon: const Icon(Icons.block, size: 16),
                  label: const Text('Anular movimiento'),
                ),
              ),
          ],
        ),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final list = _filtered;
    final totalUnits = _entries
        .where((e) => e['estado'] != 'Anulado')
        .fold<int>(0, (sum, e) => sum + (e['unidades'] as int));
    final pendingCount = _entries.where((e) => e['estado'] == 'Pendiente').length;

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
                    'Entradas',
                    style: TextStyle(fontSize: 22, fontWeight: FontWeight.w800),
                  ),
                  SizedBox(height: 2),
                  Text(
                    'Registra y consulta las entradas de mercancía desde talleres',
                    style: TextStyle(color: AppColors.textMuted, fontSize: 12),
                  ),
                ],
              ),
            ),
            const SizedBox(width: 8),
            ElevatedButton.icon(
              onPressed: _openNewEntryModal,
              style: ElevatedButton.styleFrom(
                backgroundColor: AppColors.emerald,
                foregroundColor: Colors.black,
                padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 10),
                shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(10)),
              ),
              icon: const Icon(Icons.add, size: 16),
              label: const Text(
                'Registrar entrada',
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
              title: 'Unidades · Sep',
              value: '$totalUnits',
              subtitle: '+18% vs. agosto',
              icon: Icons.inventory_2_outlined,
              iconColor: AppColors.emerald,
            ),
            const KpiCard(
              title: 'Costo entradas',
              value: '\$ 5.893.000',
              subtitle: '5 lotes liquidados',
              icon: Icons.monetization_on_outlined,
              iconColor: AppColors.blue,
              subtitleColor: AppColors.textMuted,
            ),
          ],
        ),
        const SizedBox(height: 10),
        KpiCard(
          title: 'Movimientos pendientes',
          value: '$pendingCount',
          subtitle: pendingCount > 0 ? 'LT-2026-004 por verificar' : 'Todo verificado',
          icon: Icons.warning_amber_rounded,
          iconColor: AppColors.amber,
          subtitleColor: AppColors.textMuted,
        ),
        const SizedBox(height: 14),

        TextField(
          onChanged: (v) => setState(() => _search = v),
          decoration: const InputDecoration(
            prefixIcon: Icon(Icons.search, size: 18),
            hintText: 'Buscar lote o taller...',
          ),
        ),
        const SizedBox(height: 10),
        Row(
          children: [
            Expanded(
              child: _FilterDropdown(
                value: _tallerFilter,
                items: const [
                  'Todos',
                  'Taller Aranjuez',
                  'Taller Castilla',
                  'Taller Robledo',
                  'Taller Manrique',
                ],
                onChanged: (v) => setState(() => _tallerFilter = v),
              ),
            ),
            const SizedBox(width: 8),
            Expanded(
              child: _FilterDropdown(
                value: _estadoFilter,
                items: const ['Todos', 'Recibido', 'Pendiente', 'Anulado'],
                onChanged: (v) => setState(() => _estadoFilter = v),
              ),
            ),
          ],
        ),
        const SizedBox(height: 10),
        Text(
          '${list.length} entradas listadas',
          style: const TextStyle(color: AppColors.textMuted, fontSize: 12),
        ),
        const SizedBox(height: 8),

        ...list.map((item) {
          return Card(
            margin: const EdgeInsets.only(bottom: 10),
            child: ListTile(
              onTap: () => _openDetailModal(item),
              title: Row(
                children: [
                  Text(
                    item['lote'].toString(),
                    style: const TextStyle(
                      color: AppColors.emerald,
                      fontFamily: 'monospace',
                      fontWeight: FontWeight.w700,
                      fontSize: 12,
                    ),
                  ),
                  const SizedBox(width: 8),
                  Expanded(
                    child: Text(
                      item['taller'].toString(),
                      overflow: TextOverflow.ellipsis,
                      style: const TextStyle(fontWeight: FontWeight.w600, fontSize: 13),
                    ),
                  ),
                ],
              ),
              subtitle: Padding(
                padding: const EdgeInsets.only(top: 4),
                child: Text(
                  '${item['unidades']} und. · ${formatCurrency(item['costoTotal'] as num)} · ${item['fecha']}',
                  style: const TextStyle(color: AppColors.textMuted, fontSize: 11),
                ),
              ),
              trailing: StatusBadge(status: item['estado'].toString()),
            ),
          );
        }),
      ],
    );
  }
}

class _FilterDropdown extends StatelessWidget {
  final String value;
  final List<String> items;
  final ValueChanged<String> onChanged;

  const _FilterDropdown({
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
          items: items.map((e) => DropdownMenuItem(value: e, child: Text(e))).toList(),
          onChanged: (v) {
            if (v != null) onChanged(v);
          },
        ),
      ),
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
          Text(label, style: const TextStyle(color: AppColors.textMuted, fontSize: 12)),
          Text(value, style: const TextStyle(fontWeight: FontWeight.w600, fontSize: 12)),
        ],
      ),
    );
  }
}
