import 'dart:math' as math;
import 'package:flutter/material.dart';
import '../../../core/theme/app_colors.dart';
import '../../../shared/data/mock_data.dart';
import '../../../shared/utils/formatters.dart';
import '../../../shared/widgets/kpi_card.dart';

class AnalyticsPage extends StatefulWidget {
  const AnalyticsPage({super.key});

  @override
  State<AnalyticsPage> createState() => _AnalyticsPageState();
}

class _AnalyticsPageState extends State<AnalyticsPage> {
  String _dateRange = 'Este mes';
  bool _monthlyComparison = true;

  static const Map<String, Map<String, dynamic>> _rangeMetrics = {
    'Hoy': {
      'ventas': 8450000,
      'ventasDelta': '↗ +12,5% vs. ayer',
      'pedidos': 16,
      'pedidosDelta': '4 por despachar',
      'donaTotal': '\$ 8,5M',
      'curve': [0.58, 0.52, 0.61, 0.44, 0.49, 0.34, 0.24],
      'prevCurve': [0.68, 0.63, 0.66, 0.57, 0.54, 0.48, 0.40],
      'labels': ['08h', '10h', '12h', '14h', '16h', '18h', '20h'],
      'posPct': 0.48,
      'webPct': 0.32,
      'waPct': 0.20,
    },
    'Últimos 7 días': {
      'ventas': 38920000,
      'ventasDelta': '↗ +9,4% vs. semana ant.',
      'pedidos': 16,
      'pedidosDelta': '68 entregados',
      'donaTotal': '\$ 38,9M',
      'curve': [0.64, 0.58, 0.62, 0.48, 0.39, 0.43, 0.22],
      'prevCurve': [0.72, 0.69, 0.65, 0.60, 0.54, 0.51, 0.42],
      'labels': ['18 Sep', '19 Sep', '20 Sep', '21 Sep', '22 Sep', '23 Sep', '24 Sep'],
      'posPct': 0.46,
      'webPct': 0.34,
      'waPct': 0.20,
    },
    'Este mes': {
      'ventas': 140050000,
      'ventasDelta': '↗ +14,8% vs. mes ant.',
      'pedidos': 16,
      'pedidosDelta': '284 totales en el mes',
      'donaTotal': '\$ 140,1M',
      'curve': [0.70, 0.58, 0.63, 0.46, 0.50, 0.33, 0.18],
      'prevCurve': [0.78, 0.71, 0.69, 0.62, 0.59, 0.49, 0.39],
      'labels': ['Sem 1', 'Sem 2', 'Sem 3', 'Sem 4', 'Sem 5', 'Cierre', 'Hoy'],
      'posPct': 0.47,
      'webPct': 0.34,
      'waPct': 0.19,
    },
    'Trimestre': {
      'ventas': 398400000,
      'ventasDelta': '↗ +18,2% vs. trim. ant.',
      'pedidos': 16,
      'pedidosDelta': '812 despachados',
      'donaTotal': '\$ 398,4M',
      'curve': [0.74, 0.66, 0.58, 0.52, 0.40, 0.31, 0.20],
      'prevCurve': [0.82, 0.77, 0.72, 0.67, 0.58, 0.50, 0.43],
      'labels': ['Jul 01', 'Jul 15', 'Ago 01', 'Ago 15', 'Sep 01', 'Sep 15', 'Hoy'],
      'posPct': 0.45,
      'webPct': 0.36,
      'waPct': 0.19,
    },
  };

  void _openExportModal(Map<String, dynamic> metrics) {
    final totalSales = formatCurrency(metrics['ventas'] as num);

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
            const Text(
              'Exportar reporte ejecutivo',
              style: TextStyle(fontSize: 16, fontWeight: FontWeight.w700),
            ),
            const SizedBox(height: 4),
            Text(
              'Periodo: $_dateRange · Facturación $totalSales',
              style: const TextStyle(color: AppColors.textMuted, fontSize: 12),
            ),
            const SizedBox(height: 14),
            _ExportOptionTile(
              icon: Icons.table_chart_outlined,
              color: AppColors.emerald,
              title: 'Exportar tabla detallada (CSV)',
              subtitle: 'Ventas diarias, canales y alertas de stock',
              onTap: () {
                Navigator.pop(ctx);
                ScaffoldMessenger.of(context).showSnackBar(
                  SnackBar(
                    content: Text(
                      'Reporte CSV generado para $_dateRange ($totalSales)',
                    ),
                  ),
                );
              },
            ),
            const SizedBox(height: 8),
            _ExportOptionTile(
              icon: Icons.picture_as_pdf_outlined,
              color: AppColors.blue,
              title: 'Resumen gerencial (PDF)',
              subtitle: 'KPIs, gráficas y comparación mensual',
              onTap: () {
                Navigator.pop(ctx);
                ScaffoldMessenger.of(context).showSnackBar(
                  SnackBar(
                    content: Text(
                      'Resumen PDF generado para $_dateRange',
                    ),
                  ),
                );
              },
            ),
            const SizedBox(height: 8),
            _ExportOptionTile(
              icon: Icons.point_of_sale_outlined,
              color: AppColors.amber,
              title: 'Arqueo y estado de caja',
              subtitle: 'Conciliación POS, Web y WhatsApp',
              onTap: () {
                Navigator.pop(ctx);
                ScaffoldMessenger.of(context).showSnackBar(
                  const SnackBar(
                    content: Text('Arqueo de caja exportado correctamente'),
                  ),
                );
              },
            ),
          ],
        ),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final metrics = _rangeMetrics[_dateRange] ?? _rangeMetrics['Este mes']!;
    final salesValue = metrics['ventas'] as int;
    final curve = List<double>.from(metrics['curve'] as List);
    final prevCurve = List<double>.from(metrics['prevCurve'] as List);
    final labels = List<String>.from(metrics['labels'] as List);
    final posPct = metrics['posPct'] as double;
    final webPct = metrics['webPct'] as double;
    final waPct = metrics['waPct'] as double;

    final lowStockAlerts = MockData.products
            .where((p) => (p['stock'] as int) <= (p['stockMin'] as int))
            .length +
        3; // Consolida alertas críticas + bajas (8 total según tablero)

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
                    'Analítica Ejecutiva',
                    style: TextStyle(fontSize: 22, fontWeight: FontWeight.w800),
                  ),
                  SizedBox(height: 2),
                  Text(
                    'Métricas consolidadas de facturación, canales y rendimiento',
                    style: TextStyle(color: AppColors.textMuted, fontSize: 12),
                  ),
                ],
              ),
            ),
            ElevatedButton.icon(
              onPressed: () => _openExportModal(metrics),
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
              icon: const Icon(Icons.download_rounded, size: 16),
              label: const Text(
                'Exportar',
                style: TextStyle(fontSize: 12, fontWeight: FontWeight.w700),
              ),
            ),
          ],
        ),
        const SizedBox(height: 14),

        // Filtros: rango de fecha + comparación mensual
        Row(
          children: [
            Expanded(
              child: Container(
                padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 2),
                decoration: BoxDecoration(
                  color: AppColors.bgCard,
                  borderRadius: BorderRadius.circular(10),
                  border: Border.all(color: AppColors.borderInput),
                ),
                child: DropdownButtonHideUnderline(
                  child: DropdownButton<String>(
                    value: _dateRange,
                    isExpanded: true,
                    dropdownColor: AppColors.bgCard,
                    style: const TextStyle(color: Colors.white, fontSize: 12),
                    icon: const Icon(
                      Icons.calendar_today_outlined,
                      size: 14,
                      color: AppColors.emerald,
                    ),
                    items: _rangeMetrics.keys
                        .map(
                          (r) => DropdownMenuItem(value: r, child: Text(r)),
                        )
                        .toList(),
                    onChanged: (v) {
                      if (v != null) setState(() => _dateRange = v);
                    },
                  ),
                ),
              ),
            ),
            const SizedBox(width: 8),
            GestureDetector(
              onTap: () =>
                  setState(() => _monthlyComparison = !_monthlyComparison),
              child: AnimatedContainer(
                duration: const Duration(milliseconds: 180),
                padding: const EdgeInsets.symmetric(
                  horizontal: 12,
                  vertical: 12,
                ),
                decoration: BoxDecoration(
                  color: _monthlyComparison
                      ? AppColors.emeraldSurface
                      : AppColors.bgCard,
                  borderRadius: BorderRadius.circular(10),
                  border: Border.all(
                    color: _monthlyComparison
                        ? AppColors.emerald.withValues(alpha: 0.45)
                        : AppColors.borderInput,
                  ),
                ),
                child: Row(
                  children: [
                    Icon(
                      Icons.compare_arrows_rounded,
                      size: 16,
                      color: _monthlyComparison
                          ? AppColors.emerald
                          : AppColors.textMuted,
                    ),
                    const SizedBox(width: 6),
                    Text(
                      'Comparar mes',
                      style: TextStyle(
                        color: _monthlyComparison
                            ? AppColors.emerald
                            : AppColors.textSecondary,
                        fontSize: 12,
                        fontWeight: FontWeight.w600,
                      ),
                    ),
                  ],
                ),
              ),
            ),
          ],
        ),
        const SizedBox(height: 14),

        // 4 KPIs superiores
        GridView.count(
          crossAxisCount: 2,
          shrinkWrap: true,
          physics: const NeverScrollableScrollPhysics(),
          crossAxisSpacing: 10,
          mainAxisSpacing: 10,
          childAspectRatio: 1.42,
          children: [
            KpiCard(
              title: 'Ventas totales',
              value: formatCurrency(salesValue),
              subtitle: _monthlyComparison
                  ? metrics['ventasDelta'].toString()
                  : 'Periodo: $_dateRange',
              icon: Icons.attach_money_rounded,
              iconColor: AppColors.emerald,
            ),
            KpiCard(
              title: 'Pedidos activos',
              value: '${metrics['pedidos']}',
              subtitle: metrics['pedidosDelta'].toString(),
              icon: Icons.shopping_bag_outlined,
              iconColor: AppColors.blue,
              subtitleColor: AppColors.textMuted,
            ),
            KpiCard(
              title: 'Alertas stock bajo',
              value: '$lowStockAlerts',
              subtitle: 'SKUs por reabastecer',
              icon: Icons.warning_amber_rounded,
              iconColor: AppColors.amber,
              subtitleColor: AppColors.amber,
            ),
            const KpiCard(
              title: 'Estado de caja',
              value: 'Abierta',
              subtitle: '\$ 4.280.000 · Cuadrada',
              icon: Icons.account_balance_wallet_outlined,
              iconColor: AppColors.purple,
              subtitleColor: AppColors.emerald,
            ),
          ],
        ),
        const SizedBox(height: 16),

        // Gráfica de ventas diarias (curva suave)
        Container(
          padding: const EdgeInsets.all(16),
          decoration: BoxDecoration(
            color: AppColors.bgCard,
            borderRadius: BorderRadius.circular(14),
            border: Border.all(color: AppColors.border),
          ),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [
                  const Text(
                    'Ventas diarias',
                    style: TextStyle(
                      color: AppColors.textPrimary,
                      fontSize: 15,
                      fontWeight: FontWeight.w700,
                    ),
                  ),
                  Text(
                    _dateRange,
                    style: const TextStyle(
                      color: AppColors.emerald,
                      fontSize: 11,
                      fontWeight: FontWeight.w600,
                    ),
                  ),
                ],
              ),
              const SizedBox(height: 8),
              Row(
                children: [
                  const _LegendDot(
                    color: AppColors.emerald,
                    label: 'Periodo actual',
                  ),
                  if (_monthlyComparison) ...[
                    const SizedBox(width: 14),
                    const _LegendDot(
                      color: AppColors.textDim,
                      label: 'Mes anterior',
                    ),
                  ],
                ],
              ),
              const SizedBox(height: 16),
              SizedBox(
                height: 165,
                width: double.infinity,
                child: CustomPaint(
                  painter: _AnalyticsCurvePainter(
                    currentCurve: curve,
                    previousCurve: prevCurve,
                    showComparison: _monthlyComparison,
                  ),
                ),
              ),
              const SizedBox(height: 8),
              Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: labels.asMap().entries.map((e) {
                  final isLast = e.key == labels.length - 1;
                  return Text(
                    e.value,
                    style: TextStyle(
                      color: isLast ? AppColors.emerald : AppColors.textDim,
                      fontSize: 10,
                      fontWeight: isLast ? FontWeight.w700 : FontWeight.w400,
                    ),
                  );
                }).toList(),
              ),
            ],
          ),
        ),
        const SizedBox(height: 16),

        // Dona de canales por ingresos
        Container(
          padding: const EdgeInsets.all(16),
          decoration: BoxDecoration(
            color: AppColors.bgCard,
            borderRadius: BorderRadius.circular(14),
            border: Border.all(color: AppColors.border),
          ),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [
                  const Text(
                    'Canales por ingresos',
                    style: TextStyle(
                      color: AppColors.textPrimary,
                      fontSize: 15,
                      fontWeight: FontWeight.w700,
                    ),
                  ),
                  Text(
                    _dateRange,
                    style: const TextStyle(
                      color: AppColors.textDim,
                      fontSize: 11,
                    ),
                  ),
                ],
              ),
              const SizedBox(height: 18),
              Center(
                child: SizedBox(
                  width: 148,
                  height: 148,
                  child: Stack(
                    alignment: Alignment.center,
                    children: [
                      CustomPaint(
                        size: const Size(148, 148),
                        painter: _ChannelRevenueDonutPainter(
                          posPct: posPct,
                          webPct: webPct,
                          waPct: waPct,
                        ),
                      ),
                      Column(
                        mainAxisSize: MainAxisSize.min,
                        children: [
                          const Text(
                            'Ingresos',
                            style: TextStyle(
                              color: AppColors.textMuted,
                              fontSize: 11,
                            ),
                          ),
                          Text(
                            metrics['donaTotal'].toString(),
                            style: const TextStyle(
                              color: AppColors.textPrimary,
                              fontSize: 19,
                              fontWeight: FontWeight.w800,
                            ),
                          ),
                        ],
                      ),
                    ],
                  ),
                ),
              ),
              const SizedBox(height: 16),
              _ChannelRow(
                color: AppColors.emerald,
                name: 'Punto de Venta (POS)',
                percent: '${(posPct * 100).round()}%',
                amount: formatCurrency((salesValue * posPct).round()),
              ),
              const SizedBox(height: 8),
              _ChannelRow(
                color: AppColors.blue,
                name: 'Tienda Web',
                percent: '${(webPct * 100).round()}%',
                amount: formatCurrency((salesValue * webPct).round()),
              ),
              const SizedBox(height: 8),
              _ChannelRow(
                color: Colors.white,
                name: 'WhatsApp Business',
                percent: '${(waPct * 100).round()}%',
                amount: formatCurrency((salesValue * waPct).round()),
              ),
            ],
          ),
        ),
      ],
    );
  }
}

class _ExportOptionTile extends StatelessWidget {
  final IconData icon;
  final Color color;
  final String title;
  final String subtitle;
  final VoidCallback onTap;

  const _ExportOptionTile({
    required this.icon,
    required this.color,
    required this.title,
    required this.subtitle,
    required this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    return Container(
      decoration: BoxDecoration(
        color: AppColors.bgCardAlt,
        borderRadius: BorderRadius.circular(12),
        border: Border.all(color: AppColors.border),
      ),
      child: ListTile(
        onTap: onTap,
        leading: Container(
          width: 36,
          height: 36,
          decoration: BoxDecoration(
            color: color.withValues(alpha: 0.14),
            borderRadius: BorderRadius.circular(10),
          ),
          child: Icon(icon, color: color, size: 18),
        ),
        title: Text(
          title,
          style: const TextStyle(fontWeight: FontWeight.w700, fontSize: 13),
        ),
        subtitle: Text(
          subtitle,
          style: const TextStyle(color: AppColors.textMuted, fontSize: 11),
        ),
        trailing: const Icon(
          Icons.chevron_right_rounded,
          color: AppColors.textDim,
        ),
      ),
    );
  }
}

class _LegendDot extends StatelessWidget {
  final Color color;
  final String label;

  const _LegendDot({required this.color, required this.label});

  @override
  Widget build(BuildContext context) {
    return Row(
      children: [
        Container(
          width: 8,
          height: 8,
          decoration: BoxDecoration(color: color, shape: BoxShape.circle),
        ),
        const SizedBox(width: 6),
        Text(
          label,
          style: const TextStyle(color: AppColors.textSecondary, fontSize: 11),
        ),
      ],
    );
  }
}

class _ChannelRow extends StatelessWidget {
  final Color color;
  final String name;
  final String percent;
  final String amount;

  const _ChannelRow({
    required this.color,
    required this.name,
    required this.percent,
    required this.amount,
  });

  @override
  Widget build(BuildContext context) {
    return Row(
      children: [
        Container(
          width: 9,
          height: 9,
          decoration: BoxDecoration(color: color, shape: BoxShape.circle),
        ),
        const SizedBox(width: 8),
        Expanded(
          child: Text(
            name,
            style: const TextStyle(
              color: AppColors.textSecondary,
              fontSize: 12,
            ),
          ),
        ),
        Text(
          percent,
          style: const TextStyle(
            color: AppColors.textMuted,
            fontSize: 12,
            fontWeight: FontWeight.w600,
          ),
        ),
        const SizedBox(width: 10),
        Text(
          amount,
          style: const TextStyle(
            color: AppColors.textPrimary,
            fontSize: 12,
            fontWeight: FontWeight.w700,
          ),
        ),
      ],
    );
  }
}

class _AnalyticsCurvePainter extends CustomPainter {
  final List<double> currentCurve;
  final List<double> previousCurve;
  final bool showComparison;

  const _AnalyticsCurvePainter({
    required this.currentCurve,
    required this.previousCurve,
    required this.showComparison,
  });

  Path _buildSmoothPath(List<double> ratios, Size size) {
    final points = List.generate(ratios.length, (i) {
      final x = ratios.length == 1
          ? 0.0
          : size.width * (i / (ratios.length - 1));
      final y = size.height * ratios[i];
      return Offset(x, y);
    });

    final path = Path()..moveTo(points.first.dx, points.first.dy);
    for (var i = 0; i < points.length - 1; i++) {
      final p0 = points[i];
      final p1 = points[i + 1];
      final ctrlX = (p0.dx + p1.dx) / 2;
      path.cubicTo(ctrlX, p0.dy, ctrlX, p1.dy, p1.dx, p1.dy);
    }
    return path;
  }

  @override
  void paint(Canvas canvas, Size size) {
    final gridPaint = Paint()
      ..color = AppColors.borderSubtle
      ..strokeWidth = 1;

    for (var i = 0; i <= 4; i++) {
      final y = size.height * (i / 4);
      canvas.drawLine(Offset(0, y), Offset(size.width, y), gridPaint);
    }

    if (showComparison && previousCurve.isNotEmpty) {
      final prevPath = _buildSmoothPath(previousCurve, size);
      final prevPaint = Paint()
        ..color = AppColors.textDim
        ..strokeWidth = 1.6
        ..style = PaintingStyle.stroke;
      canvas.drawPath(prevPath, prevPaint);
    }

    final linePath = _buildSmoothPath(currentCurve, size);
    final fillPath = Path.from(linePath)
      ..lineTo(size.width, size.height)
      ..lineTo(0, size.height)
      ..close();

    final fillPaint = Paint()
      ..shader = LinearGradient(
        begin: Alignment.topCenter,
        end: Alignment.bottomCenter,
        colors: [
          AppColors.emerald.withValues(alpha: 0.24),
          Colors.transparent,
        ],
      ).createShader(Rect.fromLTWH(0, 0, size.width, size.height));

    canvas.drawPath(fillPath, fillPaint);

    final linePaint = Paint()
      ..color = AppColors.emerald
      ..strokeWidth = 2.4
      ..style = PaintingStyle.stroke;
    canvas.drawPath(linePath, linePaint);

    final lastPoint = Offset(size.width, size.height * currentCurve.last);
    canvas.drawCircle(lastPoint, 5, Paint()..color = AppColors.emerald);
    canvas.drawCircle(lastPoint, 2.5, Paint()..color = Colors.white);
  }

  @override
  bool shouldRepaint(covariant _AnalyticsCurvePainter oldDelegate) =>
      oldDelegate.currentCurve != currentCurve ||
      oldDelegate.previousCurve != previousCurve ||
      oldDelegate.showComparison != showComparison;
}

class _ChannelRevenueDonutPainter extends CustomPainter {
  final double posPct;
  final double webPct;
  final double waPct;

  const _ChannelRevenueDonutPainter({
    required this.posPct,
    required this.webPct,
    required this.waPct,
  });

  @override
  void paint(Canvas canvas, Size size) {
    final rect = Offset.zero & size;
    const stroke = 16.0;
    final paint = Paint()
      ..style = PaintingStyle.stroke
      ..strokeWidth = stroke
      ..strokeCap = StrokeCap.butt;

    final padded = rect.deflate(stroke / 2);
    const start = -math.pi / 2;

    paint.color = AppColors.emerald;
    canvas.drawArc(padded, start, math.pi * 2 * posPct, false, paint);

    paint.color = Colors.white;
    canvas.drawArc(
      padded,
      start + math.pi * 2 * posPct,
      math.pi * 2 * waPct,
      false,
      paint,
    );

    paint.color = AppColors.blue;
    canvas.drawArc(
      padded,
      start + math.pi * 2 * (posPct + waPct),
      math.pi * 2 * webPct,
      false,
      paint,
    );
  }

  @override
  bool shouldRepaint(covariant _ChannelRevenueDonutPainter oldDelegate) =>
      oldDelegate.posPct != posPct ||
      oldDelegate.webPct != webPct ||
      oldDelegate.waPct != waPct;
}
