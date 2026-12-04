import 'package:flutter/material.dart';

import '../../../core/theme/app_colors.dart';
import '../../../shared/data/mock_data.dart';
import '../../../shared/widgets/kpi_card.dart';
import '../../../shared/widgets/status_badge.dart';

/// Devoluciones - Deimer (feature/ventas-pedidos).
/// 3 KPIs arriba, tabs por estado y gestión (Aprobar/Rechazar) en un BottomSheet.
class ReturnsPage extends StatefulWidget {
  const ReturnsPage({super.key});

  @override
  State<ReturnsPage> createState() => _ReturnsPageState();
}

class _ReturnsPageState extends State<ReturnsPage>
    with SingleTickerProviderStateMixin {
  static const List<String> _tabs = [
    'Todas',
    'Pendientes',
    'En revisión',
    'Aprobadas',
    'Rechazadas',
  ];

  late final TabController _tabController =
      TabController(length: _tabs.length, vsync: this);
  late final List<Map<String, dynamic>> _devoluciones = MockData.returns
      .map((devolucion) => Map<String, dynamic>.from(devolucion))
      .toList();

  @override
  void initState() {
    super.initState();
    _tabController.addListener(() {
      if (!_tabController.indexIsChanging) setState(() {});
    });
  }

  @override
  void dispose() {
    _tabController.dispose();
    super.dispose();
  }

  String _estadoDeTab(String tab) {
    switch (tab) {
      case 'Pendientes':
        return 'Pendiente';
      case 'En revisión':
        return 'En revisión';
      case 'Aprobadas':
        return 'Aprobada';
      case 'Rechazadas':
        return 'Rechazada';
      default:
        return '';
    }
  }

  int _conteo(String tab) {
    final estado = _estadoDeTab(tab);
    if (estado.isEmpty) return _devoluciones.length;
    return _devoluciones
        .where((devolucion) => devolucion['estado'] == estado)
        .length;
  }

  List<Map<String, dynamic>> get _devolucionesFiltradas {
    final estado = _estadoDeTab(_tabs[_tabController.index]);
    if (estado.isEmpty) return _devoluciones;
    return _devoluciones
        .where((devolucion) => devolucion['estado'] == estado)
        .toList();
  }

  @override
  Widget build(BuildContext context) {
    final devoluciones = _devolucionesFiltradas;

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        _encabezado(),
        _kpis(),
        _tabsBar(),
        Expanded(child: _lista(devoluciones)),
      ],
    );
  }

  Widget _encabezado() {
    return const Padding(
      padding: EdgeInsets.fromLTRB(16, 16, 16, 12),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            'Solicitudes de devolución',
            style: TextStyle(
              color: AppColors.textPrimary,
              fontSize: 22,
              fontWeight: FontWeight.w800,
            ),
          ),
          SizedBox(height: 4),
          Text(
            'Gestiona devoluciones, garantías y logística inversa',
            style: TextStyle(color: AppColors.textMuted, fontSize: 12),
          ),
        ],
      ),
    );
  }

  Widget _kpis() {
    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: 16),
      child: Row(
        children: [
          Expanded(
            child: KpiCard(
              title: 'Tasa de devolución',
              value: '3,1%',
              subtitle: 'vs. 4,2% mes ant.',
              icon: Icons.percent,
              iconColor: AppColors.emerald,
            ),
          ),
          const SizedBox(width: 10),
          Expanded(
            child: KpiCard(
              title: 'Tiempo resolución',
              value: '2,4 días',
              subtitle: 'Promedio equipo',
              icon: Icons.timer_outlined,
              iconColor: AppColors.blue,
            ),
          ),
          const SizedBox(width: 10),
          Expanded(
            child: KpiCard(
              title: 'Reintegrado',
              value: '11 und.',
              subtitle: 'Al inventario',
              icon: Icons.inventory_rounded,
              iconColor: AppColors.purple,
            ),
          ),
        ],
      ),
    );
  }

  Widget _tabsBar() {
    return TabBar(
      controller: _tabController,
      isScrollable: true,
      tabAlignment: TabAlignment.start,
      labelColor: AppColors.emerald,
      unselectedLabelColor: AppColors.textMuted,
      indicatorColor: AppColors.emerald,
      dividerColor: AppColors.borderSubtle,
      labelStyle: const TextStyle(fontSize: 12, fontWeight: FontWeight.w700),
      unselectedLabelStyle:
          const TextStyle(fontSize: 12, fontWeight: FontWeight.w500),
      tabs: [
        for (final tab in _tabs) Tab(text: '$tab (${_conteo(tab)})'),
      ],
    );
  }

  Widget _lista(List<Map<String, dynamic>> devoluciones) {
    if (devoluciones.isEmpty) {
      return _estadoVacio('Sin devoluciones en este estado.');
    }
    return ListView(
      padding: const EdgeInsets.all(16),
      children: [
        for (final devolucion in devoluciones) _tarjetaDevolucion(devolucion),
      ],
    );
  }

  Widget _estadoVacio(String mensaje) {
    return Center(
      child: Column(
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          const Icon(Icons.inbox_outlined, size: 40, color: AppColors.textDim),
          const SizedBox(height: 10),
          Text(
            mensaje,
            style: const TextStyle(color: AppColors.textMuted, fontSize: 12),
          ),
        ],
      ),
    );
  }

  Widget _tarjetaDevolucion(Map<String, dynamic> devolucion) {
    return Card(
      margin: const EdgeInsets.only(bottom: 10),
      color: AppColors.bgCard,
      elevation: 0,
      clipBehavior: Clip.antiAlias,
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(14),
        side: const BorderSide(color: AppColors.border),
      ),
      child: InkWell(
        onTap: () => _mostrarGestion(devolucion),
        child: Padding(
          padding: const EdgeInsets.all(12),
          child: Row(
            children: [
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      '${devolucion['idDev']}',
                      style: const TextStyle(
                        color: AppColors.textPrimary,
                        fontSize: 13,
                        fontWeight: FontWeight.w800,
                      ),
                    ),
                    const SizedBox(height: 2),
                    Text(
                      '${devolucion['producto']} · ${devolucion['motivo']}',
                      style: const TextStyle(
                        color: AppColors.textMuted,
                        fontSize: 11,
                      ),
                    ),
                    const SizedBox(height: 2),
                    Text(
                      '${devolucion['cliente']} · Venta ${devolucion['idVenta']}',
                      style: const TextStyle(
                        color: AppColors.textDim,
                        fontSize: 11,
                      ),
                    ),
                  ],
                ),
              ),
              const SizedBox(width: 8),
              StatusBadge(status: devolucion['estado'] as String),
              const SizedBox(width: 4),
              const Icon(Icons.chevron_right,
                  size: 18, color: AppColors.textDim),
            ],
          ),
        ),
      ),
    );
  }

  /// BottomSheet con Información, Evidencia y acciones Aprobar/Rechazar.
  Future<void> _mostrarGestion(Map<String, dynamic> devolucion) async {
    final messenger = ScaffoldMessenger.of(context);
    final accion = await showModalBottomSheet<String>(
      context: context,
      backgroundColor: AppColors.bgCard,
      isScrollControlled: true,
      shape: const RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(top: Radius.circular(20)),
      ),
      builder: (ctx) => _GestionDevolucionSheet(devolucion: devolucion),
    );

    if (accion == null || !mounted) return;
    setState(() => devolucion['estado'] = accion);
    messenger.showSnackBar(
      SnackBar(
        content: Text('Devolución ${devolucion['idDev']} ${_verbo(accion)}'),
      ),
    );
  }

  String _verbo(String estado) {
    switch (estado) {
      case 'Aprobada':
        return 'aprobada';
      case 'Rechazada':
        return 'rechazada';
      default:
        return estado.toLowerCase();
    }
  }
}

/// BottomSheet de gestión con pestañas Información / Evidencia
/// y acciones Aprobar / Rechazar.
class _GestionDevolucionSheet extends StatefulWidget {
  final Map<String, dynamic> devolucion;

  const _GestionDevolucionSheet({required this.devolucion});

  @override
  State<_GestionDevolucionSheet> createState() =>
      _GestionDevolucionSheetState();
}

class _GestionDevolucionSheetState extends State<_GestionDevolucionSheet> {
  bool _verEvidencia = false;

  @override
  Widget build(BuildContext context) {
    final dev = widget.devolucion;

    return SafeArea(
      child: Padding(
        padding: const EdgeInsets.all(18),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              children: [
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        '${dev['idDev']}',
                        style: const TextStyle(
                          color: AppColors.textPrimary,
                          fontSize: 16,
                          fontWeight: FontWeight.w800,
                        ),
                      ),
                      Text(
                        '${dev['producto']} · ${dev['cliente']}',
                        style: const TextStyle(
                          color: AppColors.textMuted,
                          fontSize: 11,
                        ),
                      ),
                    ],
                  ),
                ),
                StatusBadge(status: dev['estado'] as String),
              ],
            ),
            const SizedBox(height: 14),
            Row(
              children: [
                _pill(
                  'Información',
                  !_verEvidencia,
                  () => setState(() => _verEvidencia = false),
                ),
                const SizedBox(width: 8),
                _pill(
                  'Evidencia',
                  _verEvidencia,
                  () => setState(() => _verEvidencia = true),
                ),
              ],
            ),
            const SizedBox(height: 14),
            if (!_verEvidencia) ...[
              _filaInfo('Motivo', '${dev['motivo']}'),
              _filaInfo('Venta asociada', '${dev['idVenta']}'),
              _filaInfo('Cliente', '${dev['cliente']}'),
              _filaInfo('Producto', '${dev['producto']}'),
            ] else ...[
              Row(
                children: [
                  _placeholderEvidencia('evidencia-1.jpg'),
                  const SizedBox(width: 10),
                  _placeholderEvidencia('evidencia-2.jpg'),
                ],
              ),
              const SizedBox(height: 8),
              const Text(
                'El cliente adjuntó 2 fotos del producto como evidencia.',
                style: TextStyle(color: AppColors.textDim, fontSize: 11),
              ),
            ],
            _pieSheet(dev),
          ],
        ),
      ),
    );
  }

  Widget _pieSheet(Map<String, dynamic> dev) {
    return Column(
      children: [
        if (dev['estado'] == 'Aprobada') ...[
          const SizedBox(height: 12),
          Container(
            padding: const EdgeInsets.all(10),
            decoration: BoxDecoration(
              color: AppColors.emeraldSurface,
              borderRadius: BorderRadius.circular(10),
              border: Border.all(
                color: AppColors.emerald.withValues(alpha: 0.35),
              ),
            ),
            child: const Row(
              children: [
                Icon(Icons.check_circle_outline,
                    size: 14, color: AppColors.emerald),
                SizedBox(width: 6),
                Expanded(
                  child: Text(
                    'Producto reintegrado al inventario',
                    style: TextStyle(
                      color: AppColors.emerald,
                      fontSize: 11,
                      fontWeight: FontWeight.w600,
                    ),
                  ),
                ),
              ],
            ),
          ),
        ],
        const SizedBox(height: 18),
        Row(
          children: [
            Expanded(
              child: OutlinedButton.icon(
                onPressed: () => Navigator.pop(context, 'Rechazada'),
                style: OutlinedButton.styleFrom(
                  foregroundColor: AppColors.red,
                  side: BorderSide(
                    color: AppColors.red.withValues(alpha: 0.45),
                  ),
                  padding: const EdgeInsets.symmetric(vertical: 12),
                ),
                icon: const Icon(Icons.close, size: 16),
                label: const Text(
                  'Rechazar',
                  style: TextStyle(fontWeight: FontWeight.w700),
                ),
              ),
            ),
            const SizedBox(width: 10),
            Expanded(
              child: ElevatedButton.icon(
                onPressed: () => Navigator.pop(context, 'Aprobada'),
                style: ElevatedButton.styleFrom(
                  backgroundColor: AppColors.emerald,
                  foregroundColor: Colors.black,
                  padding: const EdgeInsets.symmetric(vertical: 12),
                ),
                icon: const Icon(Icons.check, size: 16),
                label: const Text(
                  'Aprobar',
                  style: TextStyle(fontWeight: FontWeight.w700),
                ),
              ),
            ),
          ],
        ),
      ],
    );
  }

  Widget _pill(String label, bool activo, VoidCallback onTap) {
    return GestureDetector(
      onTap: onTap,
      child: Container(
        padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 8),
        decoration: BoxDecoration(
          color: activo ? AppColors.emeraldSurface : AppColors.bgCardAlt,
          borderRadius: BorderRadius.circular(999),
          border: Border.all(
            color: activo
                ? AppColors.emerald.withValues(alpha: 0.45)
                : AppColors.border,
          ),
        ),
        child: Text(
          label,
          style: TextStyle(
            color: activo ? AppColors.emerald : AppColors.textMuted,
            fontSize: 12,
            fontWeight: FontWeight.w700,
          ),
        ),
      ),
    );
  }

  Widget _filaInfo(String etiqueta, String valor) {
    return Padding(
      padding: const EdgeInsets.only(bottom: 8),
      child: Row(
        children: [
          SizedBox(
            width: 110,
            child: Text(
              etiqueta,
              style: const TextStyle(color: AppColors.textDim, fontSize: 11),
            ),
          ),
          Expanded(
            child: Text(
              valor,
              style: const TextStyle(
                color: AppColors.textSecondary,
                fontSize: 12,
                fontWeight: FontWeight.w600,
              ),
            ),
          ),
        ],
      ),
    );
  }

  Widget _placeholderEvidencia(String nombre) {
    return Expanded(
      child: Container(
        height: 90,
        decoration: BoxDecoration(
          color: AppColors.bgCardAlt,
          borderRadius: BorderRadius.circular(12),
          border: Border.all(color: AppColors.border),
        ),
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            const Icon(Icons.image_outlined,
                color: AppColors.textDim, size: 22),
            const SizedBox(height: 6),
            Text(
              nombre,
              style: const TextStyle(color: AppColors.textDim, fontSize: 10),
            ),
          ],
        ),
      ),
    );
  }
}
