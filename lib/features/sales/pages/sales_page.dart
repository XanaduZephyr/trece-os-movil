import 'package:flutter/material.dart';

import '../../../core/theme/app_colors.dart';
import '../../../shared/data/mock_data.dart';
import '../../../shared/utils/formatters.dart';
import '../../../shared/widgets/kpi_card.dart';
import '../../../shared/widgets/status_badge.dart';

/// Ventas - Deimer (feature/ventas-pedidos).
/// Al tocar una fila se expande el detalle de SKUs, subtotal, descuento
/// y registro de pago de la venta.
class SalesPage extends StatefulWidget {
  const SalesPage({super.key});

  @override
  State<SalesPage> createState() => _SalesPageState();
}

class _SalesPageState extends State<SalesPage> {
  static const List<String> _canales = ['POS', 'Web', 'WhatsApp'];
  static const List<String> _estadosPago = ['Pagado', 'Pendiente', 'Parcial'];

  String _search = '';
  String? _canalFiltro;
  String? _estadoPagoFiltro;
  int? _expandedId;

  // ---------------- Datos y KPIs ----------------

  List<Map<String, dynamic>> get _ventasValidas =>
      MockData.sales.where((venta) => venta['estadoPago'] != 'Anulado').toList();

  int get _totalHoy =>
      _ventasValidas.fold<int>(0, (suma, venta) => suma + (venta['total'] as int));

  int get _ticketPromedio =>
      _ventasValidas.isEmpty ? 0 : _totalHoy ~/ _ventasValidas.length;

  int get _pagosPendientes => MockData.sales
      .where((venta) =>
          venta['estadoPago'] == 'Pendiente' ||
          venta['estadoPago'] == 'Parcial')
      .fold<int>(0, (suma, venta) => suma + (venta['total'] as int));

  int get _porDespachar => MockData.sales
      .where((venta) =>
          venta['estadoEnvio'] == 'Preparando' ||
          venta['estadoEnvio'] == 'Por despachar' ||
          venta['estadoEnvio'] == 'En tránsito')
      .length;

  List<Map<String, dynamic>> get _ventasFiltradas {
    final query = _search.trim().toLowerCase();
    return MockData.sales.where((venta) {
      final coincideBusqueda = query.isEmpty ||
          venta['cliente'].toString().toLowerCase().contains(query) ||
          venta['nVenta'].toString().toLowerCase().contains(query) ||
          venta['canal'].toString().toLowerCase().contains(query);
      final coincideCanal =
          _canalFiltro == null || venta['canal'] == _canalFiltro;
      final coincidePago = _estadoPagoFiltro == null ||
          venta['estadoPago'] == _estadoPagoFiltro;
      return coincideBusqueda && coincideCanal && coincidePago;
    }).toList();
  }

  /// SKUs asociados a cada venta, derivados del catálogo compartido.
  List<Map<String, dynamic>> _itemsDeVenta(int ventaId) {
    final productos = MockData.products;
    final indices = [ventaId * 3, ventaId * 3 + 4];
    final cantidades = [(ventaId % 3) + 1, (ventaId % 2) + 1];
    final descuento = ventaId % 4 == 0 ? 0.10 : 0.0;

    final items = <Map<String, dynamic>>[];
    for (var i = 0; i < indices.length; i++) {
      final producto = productos[indices[i] % productos.length];
      final cantidad = cantidades[i];
      final bruto = (producto['precio'] as int) * cantidad;
      items.add({
        'producto': producto,
        'cantidad': cantidad,
        'subtotal': (bruto * (1 - descuento)).round(),
      });
    }
    return items;
  }

  String _metodoPago(Map<String, dynamic> venta) {
    switch (venta['canal']) {
      case 'POS':
        return 'Efectivo en caja';
      case 'Web':
        return 'Pasarela de pagos (Wompi)';
      default:
        return 'Transferencia Nequi';
    }
  }

  // ---------------- UI ----------------

  @override
  Widget build(BuildContext context) {
    final ventas = _ventasFiltradas;

    return ListView(
      padding: const EdgeInsets.all(16),
      children: [
        const Text(
          'Ventas',
          style: TextStyle(
            color: AppColors.textPrimary,
            fontSize: 22,
            fontWeight: FontWeight.w800,
          ),
        ),
        const SizedBox(height: 4),
        const Text(
          'Consulta el detalle de cada venta en la tabla, cobra y despacha',
          style: TextStyle(color: AppColors.textMuted, fontSize: 12),
        ),
        const SizedBox(height: 16),
        GridView.count(
          crossAxisCount: 2,
          shrinkWrap: true,
          physics: const NeverScrollableScrollPhysics(),
          childAspectRatio: 1.15,
          mainAxisSpacing: 12,
          crossAxisSpacing: 12,
          clipBehavior: Clip.none,
          padding: EdgeInsets.zero,
          children: [
            KpiCard(
              title: 'Ventas de hoy',
              value: formatCurrency(_totalHoy),
              subtitle: '+12% vs. ayer',
              icon: Icons.point_of_sale,
              iconColor: AppColors.emerald,
            ),
            KpiCard(
              title: 'Ticket promedio',
              value: formatCurrency(_ticketPromedio),
              subtitle: '${_ventasValidas.length} registradas',
              icon: Icons.receipt_long,
              iconColor: AppColors.blue,
            ),
            KpiCard(
              title: 'Pagos pendientes',
              value: formatCurrency(_pagosPendientes),
              subtitle: 'Por cobrar',
              icon: Icons.schedule,
              iconColor: AppColors.amber,
              subtitleColor: AppColors.amber,
            ),
            KpiCard(
              title: 'Por despachar',
              value: '$_porDespachar ventas',
              subtitle: 'En preparación',
              icon: Icons.local_shipping_outlined,
              iconColor: AppColors.purple,
            ),
          ],
        ),
        const SizedBox(height: 16),
        TextField(
          onChanged: (value) => setState(() => _search = value),
          style: const TextStyle(color: AppColors.textPrimary, fontSize: 13),
          decoration: const InputDecoration(
            hintText: 'Buscar por cliente, N° venta o canal',
            hintStyle: TextStyle(color: AppColors.textDim, fontSize: 13),
            prefixIcon: Icon(Icons.search, color: AppColors.textDim),
            filled: true,
            fillColor: AppColors.bgInput,
            contentPadding: EdgeInsets.zero,
            border: InputBorder.none,
          ),
        ),
        const SizedBox(height: 12),
        SizedBox(
          height: 36,
          child: ListView(
            scrollDirection: Axis.horizontal,
            physics: const BouncingScrollPhysics(),
            children: [
              _chipCanal('Todas', null),
              for (final canal in _canales) _chipCanal(canal, canal),
            ],
          ),
        ),
        const SizedBox(height: 8),
        SizedBox(
          height: 36,
          child: ListView(
            scrollDirection: Axis.horizontal,
            physics: const BouncingScrollPhysics(),
            children: [
              _chipEstadoPago('Todos los pagos', null),
              for (final estado in _estadosPago)
                _chipEstadoPago(estado, estado),
            ],
          ),
        ),
        const SizedBox(height: 12),
        Text(
          'Ventas (${ventas.length})',
          style: const TextStyle(
            color: AppColors.textPrimary,
            fontSize: 13,
            fontWeight: FontWeight.w700,
          ),
        ),
        const SizedBox(height: 10),
        if (ventas.isEmpty)
          Container(
            padding: const EdgeInsets.all(24),
            decoration: BoxDecoration(
              color: AppColors.bgCard,
              borderRadius: BorderRadius.circular(14),
              border: Border.all(color: AppColors.border),
            ),
            child: Column(
              children: [
                const Icon(Icons.search_off,
                    size: 36, color: AppColors.textDim),
                const SizedBox(height: 10),
                Text(
                  'Sin resultados para "$_search"',
                  style: const TextStyle(
                      color: AppColors.textMuted, fontSize: 12),
                ),
              ],
            ),
          )
        else
          ...ventas.map(_tarjetaVenta),
      ],
    );
  }

  Widget _chipCanal(String label, String? canal) {
    final seleccionado =
        canal == null ? _canalFiltro == null : _canalFiltro == canal;
    return Padding(
      padding: const EdgeInsets.only(right: 8),
      child: ChoiceChip(
        label: Text(label),
        selected: seleccionado,
        showCheckmark: false,
        labelStyle: TextStyle(
          color: seleccionado ? Colors.black : AppColors.textMuted,
          fontSize: 12,
          fontWeight: FontWeight.w600,
        ),
        selectedColor: AppColors.emerald,
        backgroundColor: AppColors.bgCardAlt,
        side: BorderSide(
          color: seleccionado ? AppColors.emerald : AppColors.border,
        ),
        onSelected: (_) => setState(() => _canalFiltro = canal),
      ),
    );
  }

  Widget _chipEstadoPago(String label, String? estado) {
    final seleccionado = estado == null
        ? _estadoPagoFiltro == null
        : _estadoPagoFiltro == estado;
    return Padding(
      padding: const EdgeInsets.only(right: 8),
      child: ChoiceChip(
        label: Text(label),
        selected: seleccionado,
        showCheckmark: false,
        labelStyle: TextStyle(
          color: seleccionado ? Colors.black : AppColors.textMuted,
          fontSize: 12,
          fontWeight: FontWeight.w600,
        ),
        selectedColor: AppColors.blue,
        backgroundColor: AppColors.bgCardAlt,
        side: BorderSide(
          color: seleccionado ? AppColors.blue : AppColors.border,
        ),
        onSelected: (_) => setState(() => _estadoPagoFiltro = estado),
      ),
    );
  }

  Widget _tarjetaVenta(Map<String, dynamic> venta) {
    final expandida = _expandedId == venta['id'];
    return Card(
      margin: const EdgeInsets.only(bottom: 10),
      color: AppColors.bgCard,
      elevation: 0,
      clipBehavior: Clip.antiAlias,
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(14),
        side: BorderSide(
          color: expandida
              ? AppColors.emerald.withValues(alpha: 0.45)
              : AppColors.border,
        ),
      ),
      child: InkWell(
        onTap: () => setState(
          () => _expandedId = expandida ? null : venta['id'] as int,
        ),
        child: Padding(
          padding: const EdgeInsets.all(12),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Row(
                children: [
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          '${venta['nVenta']}',
                          style: const TextStyle(
                            color: AppColors.textPrimary,
                            fontSize: 13,
                            fontWeight: FontWeight.w800,
                          ),
                        ),
                        const SizedBox(height: 2),
                        Text(
                          '${venta['cliente']} · ${venta['canal']} · ${venta['fecha']}',
                          style: const TextStyle(
                            color: AppColors.textMuted,
                            fontSize: 11,
                          ),
                        ),
                      ],
                    ),
                  ),
                  const SizedBox(width: 8),
                  StatusBadge(status: venta['estadoPago'] as String),
                  const SizedBox(width: 4),
                  Icon(
                    expandida ? Icons.expand_less : Icons.expand_more,
                    color: AppColors.textDim,
                    size: 20,
                  ),
                ],
              ),
              if (expandida) ..._detalleVenta(venta),
            ],
          ),
        ),
      ),
    );
  }

  List<Widget> _detalleVenta(Map<String, dynamic> venta) {
    final items = _itemsDeVenta(venta['id'] as int);
    final subtotalBruto = items.fold<int>(
      0,
      (suma, item) =>
          suma +
          ((item['producto'] as Map<String, dynamic>)['precio'] as int) *
              (item['cantidad'] as int),
    );
    final descuentoTotal = subtotalBruto -
        items.fold<int>(0, (suma, item) => suma + (item['subtotal'] as int));
    final totalNeto = subtotalBruto - descuentoTotal;

    return [
      const Divider(height: 20, color: AppColors.borderSubtle),
      const Text(
        'Detalle de venta:',
        style: TextStyle(
          color: AppColors.emerald,
          fontSize: 12,
          fontWeight: FontWeight.w700,
        ),
      ),
      const SizedBox(height: 6),
      ...items.map((item) {
        final producto = item['producto'] as Map<String, dynamic>;
        return Padding(
          padding: const EdgeInsets.only(bottom: 4),
          child: Row(
            children: [
              Expanded(
                child: Text(
                  '${producto['name']} · ${producto['talla']} · ${producto['color']} ×${item['cantidad']}',
                  style: const TextStyle(
                    color: AppColors.textSecondary,
                    fontSize: 11,
                  ),
                ),
              ),
              Text(
                formatCurrency(item['subtotal'] as int),
                style: const TextStyle(
                  color: AppColors.textSecondary,
                  fontSize: 11,
                  fontWeight: FontWeight.w600,
                ),
              ),
            ],
          ),
        );
      }),
      const SizedBox(height: 6),
      _filaResumen('Subtotal', formatCurrency(subtotalBruto)),
      _filaResumen(
        'Descuento',
        '- ${formatCurrency(descuentoTotal)}',
        color: AppColors.amber,
      ),
      _filaResumen('Total', formatCurrency(totalNeto), destacado: true),
      const Divider(height: 20, color: AppColors.borderSubtle),
      Row(
        children: [
          const Icon(Icons.payments_outlined,
              size: 14, color: AppColors.textDim),
          const SizedBox(width: 6),
          Expanded(
            child: Text(
              'Pago: ${_metodoPago(venta)} · Ref. PG-00${venta['id']}',
              style: const TextStyle(color: AppColors.textDim, fontSize: 11),
            ),
          ),
          StatusBadge(status: venta['estadoPago'] as String),
        ],
      ),
    ];
  }

  Widget _filaResumen(
    String etiqueta,
    String valor, {
    Color? color,
    bool destacado = false,
  }) {
    return Padding(
      padding: const EdgeInsets.only(top: 4),
      child: Row(
        children: [
          Expanded(
            child: Text(
              etiqueta,
              style: TextStyle(
                color: AppColors.textMuted,
                fontSize: destacado ? 12 : 11,
                fontWeight: destacado ? FontWeight.w700 : FontWeight.w400,
              ),
            ),
          ),
          Text(
            valor,
            style: TextStyle(
              color: color ?? AppColors.textPrimary,
              fontSize: destacado ? 13 : 11,
              fontWeight: destacado ? FontWeight.w800 : FontWeight.w600,
            ),
          ),
        ],
      ),
    );
  }
}
