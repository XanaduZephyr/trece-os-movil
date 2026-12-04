import 'package:flutter/material.dart';

import '../../../core/theme/app_colors.dart';
import '../../../shared/data/mock_data.dart';
import '../../../shared/utils/formatters.dart';
import '../../../shared/widgets/status_badge.dart';

/// Pedidos - Deimer (feature/ventas-pedidos).
/// Tabs con contadores, cambio de estado directo en la fila (DropdownButton)
/// y BottomSheet con el historial del cliente.
class OrdersPage extends StatefulWidget {
  const OrdersPage({super.key});

  @override
  State<OrdersPage> createState() => _OrdersPageState();
}

class _OrdersPageState extends State<OrdersPage>
    with SingleTickerProviderStateMixin {
  static const List<String> _tabs = [
    'Todos',
    'Pendientes',
    'Pagados',
    'En envío',
    'Entregados',
  ];
  static const List<String> _estados = [
    'Pendiente',
    'Pagado',
    'En envío',
    'Entregado',
  ];

  late final TabController _tabController =
      TabController(length: _tabs.length, vsync: this);
  late final List<Map<String, dynamic>> _pedidos = MockData.orders
      .map((pedido) => Map<String, dynamic>.from(pedido))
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
      case 'Pagados':
        return 'Pagado';
      case 'En envío':
        return 'En envío';
      case 'Entregados':
        return 'Entregado';
      default:
        return '';
    }
  }

  int _conteo(String tab) {
    final estado = _estadoDeTab(tab);
    if (estado.isEmpty) return _pedidos.length;
    return _pedidos.where((pedido) => pedido['estado'] == estado).length;
  }

  List<Map<String, dynamic>> get _pedidosFiltrados {
    final estado = _estadoDeTab(_tabs[_tabController.index]);
    if (estado.isEmpty) return _pedidos;
    return _pedidos.where((pedido) => pedido['estado'] == estado).toList();
  }

  @override
  Widget build(BuildContext context) {
    final pedidos = _pedidosFiltrados;

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        _encabezado(),
        _tabsBar(),
        Expanded(child: _lista(pedidos)),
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
            'Pedidos',
            style: TextStyle(
              color: AppColors.textPrimary,
              fontSize: 22,
              fontWeight: FontWeight.w800,
            ),
          ),
          SizedBox(height: 4),
          Text(
            'Cambia el estado en la fila y consulta el historial del cliente',
            style: TextStyle(color: AppColors.textMuted, fontSize: 12),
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

  Widget _lista(List<Map<String, dynamic>> pedidos) {
    if (pedidos.isEmpty) {
      return _estadoVacio('Sin pedidos en este estado.');
    }
    return ListView(
      padding: const EdgeInsets.all(16),
      children: [
        for (final pedido in pedidos) _tarjetaPedido(pedido),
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

  Widget _tarjetaPedido(Map<String, dynamic> pedido) {
    return Card(
      margin: const EdgeInsets.only(bottom: 10),
      color: AppColors.bgCard,
      elevation: 0,
      clipBehavior: Clip.antiAlias,
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(14),
        side: const BorderSide(color: AppColors.border),
      ),
      child: Padding(
        padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 6),
        child: Row(
          children: [
            Expanded(
              child: InkWell(
                onTap: () => _mostrarHistorial(pedido),
                borderRadius: BorderRadius.circular(10),
                child: Padding(
                  padding: const EdgeInsets.symmetric(vertical: 10),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        '${pedido['idPedido']}',
                        style: const TextStyle(
                          color: AppColors.textPrimary,
                          fontSize: 13,
                          fontWeight: FontWeight.w800,
                        ),
                      ),
                      const SizedBox(height: 2),
                      Text(
                        '${pedido['cliente']} · ${pedido['items']} items · ${pedido['canal']}',
                        style: const TextStyle(
                          color: AppColors.textMuted,
                          fontSize: 11,
                        ),
                      ),
                      const SizedBox(height: 2),
                      Text(
                        '${pedido['fecha']} · ${formatCurrency(pedido['total'] as int)}',
                        style: const TextStyle(
                          color: AppColors.textDim,
                          fontSize: 11,
                        ),
                      ),
                    ],
                  ),
                ),
              ),
            ),
            const SizedBox(width: 8),
            Column(
              crossAxisAlignment: CrossAxisAlignment.end,
              children: [
                _selectorEstado(pedido),
                Row(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    const Icon(Icons.history, size: 12, color: AppColors.textDim),
                    const SizedBox(width: 4),
                    GestureDetector(
                      onTap: () => _mostrarHistorial(pedido),
                      child: const Text(
                        'Historial',
                        style: TextStyle(
                          color: AppColors.textDim,
                          fontSize: 10,
                          fontWeight: FontWeight.w600,
                        ),
                      ),
                    ),
                  ],
                ),
              ],
            ),
          ],
        ),
      ),
    );
  }

  /// El estado del pedido se cambia directo desde el DropdownButton de la fila.
  Widget _selectorEstado(Map<String, dynamic> pedido) {
    return DropdownButton<String>(
      value: pedido['estado'] as String,
      underline: const SizedBox.shrink(),
      isDense: true,
      dropdownColor: AppColors.bgCardAlt,
      borderRadius: BorderRadius.circular(10),
      padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
      style: const TextStyle(
        color: AppColors.textPrimary,
        fontSize: 12,
        fontWeight: FontWeight.w700,
      ),
      icon: const Icon(Icons.expand_more, size: 16, color: AppColors.emerald),
      items: [
        for (final estado in _estados)
          DropdownMenuItem<String>(
            value: estado,
            child: Text(
              estado,
              style: const TextStyle(
                color: AppColors.textSecondary,
                fontSize: 12,
              ),
            ),
          ),
      ],
      onChanged: (nuevoEstado) {
        if (nuevoEstado == null || nuevoEstado == pedido['estado']) return;
        setState(() => pedido['estado'] = nuevoEstado);
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content:
                Text('Pedido ${pedido['idPedido']} actualizado a $nuevoEstado'),
          ),
        );
      },
    );
  }

  /// BottomSheet con el historial del cliente y botón de WhatsApp.
  void _mostrarHistorial(Map<String, dynamic> pedido) {
    final messenger = ScaffoldMessenger.of(context);
    final cliente = pedido['cliente'].toString();
    final historial = _pedidos.where((p) => p['cliente'] == cliente).toList();
    final totalCliente =
        historial.fold<int>(0, (suma, p) => suma + (p['total'] as int));

    showModalBottomSheet<void>(
      context: context,
      backgroundColor: AppColors.bgCard,
      isScrollControlled: true,
      shape: const RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(top: Radius.circular(20)),
      ),
      builder: (ctx) => SafeArea(
        child: Padding(
          padding: const EdgeInsets.all(18),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Row(
                children: [
                  CircleAvatar(
                    radius: 20,
                    backgroundColor: AppColors.emeraldSurface,
                    child: Text(
                      _iniciales(cliente),
                      style: const TextStyle(
                        color: AppColors.emerald,
                        fontSize: 13,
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
                          cliente,
                          style: const TextStyle(
                            color: AppColors.textPrimary,
                            fontSize: 16,
                            fontWeight: FontWeight.w800,
                          ),
                        ),
                        Text(
                          '${historial.length} pedido(s) · ${formatCurrency(totalCliente)} acumulado',
                          style: const TextStyle(
                            color: AppColors.textMuted,
                            fontSize: 11,
                          ),
                        ),
                      ],
                    ),
                  ),
                  StatusBadge(status: pedido['estado'] as String),
                ],
              ),
              const SizedBox(height: 16),
              const Text(
                'Historial de pedidos',
                style: TextStyle(
                  color: AppColors.emerald,
                  fontSize: 12,
                  fontWeight: FontWeight.w700,
                ),
              ),
              const SizedBox(height: 8),
              ...historial.map(
                (p) => Padding(
                  padding: const EdgeInsets.only(bottom: 8),
                  child: Row(
                    children: [
                      Expanded(
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Text(
                              '${p['idPedido']} · ${p['fecha']}',
                              style: const TextStyle(
                                color: AppColors.textSecondary,
                                fontSize: 12,
                                fontWeight: FontWeight.w600,
                              ),
                            ),
                            Text(
                              '${p['items']} items · ${p['canal']}',
                              style: const TextStyle(
                                color: AppColors.textDim,
                                fontSize: 11,
                              ),
                            ),
                          ],
                        ),
                      ),
                      Text(
                        formatCurrency(p['total'] as int),
                        style: const TextStyle(
                          color: AppColors.textPrimary,
                          fontSize: 12,
                          fontWeight: FontWeight.w700,
                        ),
                      ),
                    ],
                  ),
                ),
              ),
              const SizedBox(height: 14),
              SizedBox(
                width: double.infinity,
                child: ElevatedButton.icon(
                  onPressed: () {
                    Navigator.pop(ctx);
                    messenger.showSnackBar(
                      SnackBar(
                        content: Text('Abriendo WhatsApp con $cliente...'),
                      ),
                    );
                  },
                  style: ElevatedButton.styleFrom(
                    backgroundColor: AppColors.emerald,
                    foregroundColor: Colors.black,
                    padding: const EdgeInsets.symmetric(vertical: 12),
                  ),
                  icon: const Icon(Icons.chat_rounded, size: 18),
                  label: const Text(
                    'Enviar WhatsApp',
                    style: TextStyle(fontWeight: FontWeight.w700),
                  ),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }

  String _iniciales(String nombre) {
    final partes = nombre.trim().split(RegExp(r'\s+'));
    return partes.take(2).map((p) => p[0].toUpperCase()).join();
  }
}
