import 'dart:math' as math;
import 'package:flutter/material.dart';
import '../../../core/theme/app_colors.dart';
import '../../../shared/widgets/kpi_card.dart';

class DashboardPage extends StatefulWidget {
  const DashboardPage({super.key});

  @override
  State<DashboardPage> createState() => _DashboardPageState();
}

class _DashboardPageState extends State<DashboardPage> {
  String _range = 'Hoy';
  String _chartMetric = 'Ingresos';

  @override
  Widget build(BuildContext context) {
    return ListView(
      padding: const EdgeInsets.all(16),
      children: [
        const Text(
          'Dashboard',
          style: TextStyle(
            color: AppColors.textPrimary,
            fontSize: 24,
            fontWeight: FontWeight.w800,
            letterSpacing: -0.5,
          ),
        ),
        const SizedBox(height: 4),
        const Text(
          'Hola, Carlos 👋 · Este es el resumen de hoy, 24 de septiembre de 2026',
          style: TextStyle(color: AppColors.textMuted, fontSize: 12),
        ),
        const SizedBox(height: 14),

        // Date Filter Chip
        Align(
          alignment: Alignment.centerLeft,
          child: Container(
            padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 6),
            decoration: BoxDecoration(
              color: AppColors.bgCard,
              borderRadius: BorderRadius.circular(10),
              border: Border.all(color: AppColors.border),
            ),
            child: DropdownButtonHideUnderline(
              child: DropdownButton<String>(
                value: _range,
                isDense: true,
                dropdownColor: AppColors.bgCard,
                style: const TextStyle(color: Colors.white, fontSize: 12),
                icon: const Icon(Icons.keyboard_arrow_down, size: 16, color: AppColors.textMuted),
                items: const [
                  DropdownMenuItem(value: 'Hoy', child: Text('Hoy')),
                  DropdownMenuItem(value: '7 días', child: Text('Últimos 7 días')),
                  DropdownMenuItem(value: 'Mes', child: Text('Este mes')),
                ],
                onChanged: (v) {
                  if (v != null) setState(() => _range = v);
                },
              ),
            ),
          ),
        ),
        const SizedBox(height: 16),

        // 2x2 KPI Grid (Mockup 02)
        GridView.count(
          crossAxisCount: 2,
          shrinkWrap: true,
          physics: const NeverScrollableScrollPhysics(),
          crossAxisSpacing: 12,
          mainAxisSpacing: 12,
          childAspectRatio: 1.42,
          children: const [
            KpiCard(
              title: 'Ventas del día',
              value: '\$ 8.450.000',
              subtitle: '↗ +12,5% vs. ayer',
              icon: Icons.attach_money_rounded,
              iconColor: AppColors.emerald,
            ),
            KpiCard(
              title: 'Pedidos activos',
              value: '16',
              subtitle: '↗ +8% vs. ayer',
              icon: Icons.shopping_bag_outlined,
              iconColor: AppColors.blue,
            ),
            KpiCard(
              title: 'Clientes nuevos',
              value: '18',
              subtitle: '↗ +20% vs. ayer',
              icon: Icons.people_outline_rounded,
              iconColor: AppColors.purple,
            ),
            KpiCard(
              title: 'Ticket promedio',
              value: '\$ 312.000',
              subtitle: '↗ +5% vs. ayer',
              icon: Icons.bar_chart_rounded,
              iconColor: AppColors.amber,
            ),
          ],
        ),
        const SizedBox(height: 16),

        // 7-Day Sales Curve Card (Mockup 02)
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
              const Text(
                'Ventas · últimos 7 días',
                style: TextStyle(
                  color: AppColors.textPrimary,
                  fontSize: 15,
                  fontWeight: FontWeight.w700,
                ),
              ),
              const SizedBox(height: 10),
              Row(
                children: [
                  _MiniChipDropdown(
                    value: _chartMetric,
                    options: const ['Ingresos', 'Pedidos'],
                    onChanged: (v) => setState(() => _chartMetric = v),
                  ),
                  const SizedBox(width: 8),
                  Container(
                    padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 5),
                    decoration: BoxDecoration(
                      color: AppColors.bgCardAlt,
                      borderRadius: BorderRadius.circular(8),
                      border: Border.all(color: AppColors.borderInput),
                    ),
                    child: const Text(
                      '7 días',
                      style: TextStyle(color: AppColors.textSecondary, fontSize: 11),
                    ),
                  ),
                ],
              ),
              const SizedBox(height: 16),
              SizedBox(
                height: 165,
                width: double.infinity,
                child: CustomPaint(
                  painter: _SalesCurvePainter(),
                ),
              ),
              const SizedBox(height: 8),
              const Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [
                  Text('18 Sep', style: TextStyle(color: AppColors.textDim, fontSize: 10)),
                  Text('19 Sep', style: TextStyle(color: AppColors.textDim, fontSize: 10)),
                  Text('20 Sep', style: TextStyle(color: AppColors.textDim, fontSize: 10)),
                  Text('21 Sep', style: TextStyle(color: AppColors.textDim, fontSize: 10)),
                  Text('22 Sep', style: TextStyle(color: AppColors.textDim, fontSize: 10)),
                  Text('23 Sep', style: TextStyle(color: AppColors.textDim, fontSize: 10)),
                  Text('24 Sep', style: TextStyle(color: AppColors.emerald, fontSize: 10, fontWeight: FontWeight.w700)),
                ],
              ),
            ],
          ),
        ),
        const SizedBox(height: 16),

        // Canales de Venta Donut Card (Mockup 02)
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
              const Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [
                  Text(
                    'Canales de venta',
                    style: TextStyle(
                      color: AppColors.textPrimary,
                      fontSize: 15,
                      fontWeight: FontWeight.w700,
                    ),
                  ),
                  Text(
                    'Pedidos del mes',
                    style: TextStyle(color: AppColors.textDim, fontSize: 11),
                  ),
                ],
              ),
              const SizedBox(height: 18),
              Center(
                child: SizedBox(
                  width: 140,
                  height: 140,
                  child: Stack(
                    alignment: Alignment.center,
                    children: [
                      CustomPaint(
                        size: const Size(140, 140),
                        painter: _ChannelDonutPainter(),
                      ),
                      const Column(
                        mainAxisSize: MainAxisSize.min,
                        children: [
                          Text(
                            'Pedidos',
                            style: TextStyle(color: AppColors.textMuted, fontSize: 11),
                          ),
                          Text(
                            '284',
                            style: TextStyle(
                              color: AppColors.textPrimary,
                              fontSize: 22,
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
              const Row(
                mainAxisAlignment: MainAxisAlignment.spaceEvenly,
                children: [
                  _LegendDot(color: AppColors.emerald, label: 'POS · 46%'),
                  _LegendDot(color: AppColors.blue, label: 'Web · 34%'),
                  _LegendDot(color: Colors.white, label: 'WhatsApp · 20%'),
                ],
              ),
            ],
          ),
        ),
      ],
    );
  }
}

class _MiniChipDropdown extends StatelessWidget {
  final String value;
  final List<String> options;
  final ValueChanged<String> onChanged;

  const _MiniChipDropdown({
    required this.value,
    required this.options,
    required this.onChanged,
  });

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 4),
      decoration: BoxDecoration(
        color: AppColors.bgCardAlt,
        borderRadius: BorderRadius.circular(8),
        border: Border.all(color: AppColors.borderInput),
      ),
      child: DropdownButtonHideUnderline(
        child: DropdownButton<String>(
          value: value,
          isDense: true,
          dropdownColor: AppColors.bgCard,
          style: const TextStyle(color: Colors.white, fontSize: 11),
          icon: const Icon(Icons.keyboard_arrow_down, size: 14, color: AppColors.textMuted),
          items: options
              .map((o) => DropdownMenuItem(value: o, child: Text(o)))
              .toList(),
          onChanged: (v) {
            if (v != null) onChanged(v);
          },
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
        Text(label, style: const TextStyle(color: AppColors.textSecondary, fontSize: 11)),
      ],
    );
  }
}

class _SalesCurvePainter extends CustomPainter {
  @override
  void paint(Canvas canvas, Size size) {
    final gridPaint = Paint()
      ..color = AppColors.borderSubtle
      ..strokeWidth = 1;

    for (var i = 0; i <= 4; i++) {
      final y = size.height * (i / 4);
      canvas.drawLine(Offset(0, y), Offset(size.width, y), gridPaint);
    }

    final points = [
      Offset(0, size.height * 0.62),
      Offset(size.width * 0.17, size.height * 0.58),
      Offset(size.width * 0.34, size.height * 0.64),
      Offset(size.width * 0.50, size.height * 0.52),
      Offset(size.width * 0.67, size.height * 0.36),
      Offset(size.width * 0.84, size.height * 0.45),
      Offset(size.width, size.height * 0.22),
    ];

    final linePath = Path()..moveTo(points.first.dx, points.first.dy);
    for (var i = 0; i < points.length - 1; i++) {
      final p0 = points[i];
      final p1 = points[i + 1];
      final ctrlX = (p0.dx + p1.dx) / 2;
      linePath.cubicTo(ctrlX, p0.dy, ctrlX, p1.dy, p1.dx, p1.dy);
    }

    final fillPath = Path.from(linePath)
      ..lineTo(size.width, size.height)
      ..lineTo(0, size.height)
      ..close();

    final fillPaint = Paint()
      ..shader = LinearGradient(
        begin: Alignment.topCenter,
        end: Alignment.bottomCenter,
        colors: [
          Colors.white.withValues(alpha: 0.16),
          Colors.transparent,
        ],
      ).createShader(Rect.fromLTWH(0, 0, size.width, size.height));

    canvas.drawPath(fillPath, fillPaint);

    final linePaint = Paint()
      ..color = Colors.white
      ..strokeWidth = 2.2
      ..style = PaintingStyle.stroke;
    canvas.drawPath(linePath, linePaint);

    // Highlight last point
    final last = points.last;
    canvas.drawCircle(last, 5, Paint()..color = AppColors.emerald);
    canvas.drawCircle(last, 2.5, Paint()..color = Colors.white);
  }

  @override
  bool shouldRepaint(covariant CustomPainter oldDelegate) => false;
}

class _ChannelDonutPainter extends CustomPainter {
  @override
  void paint(Canvas canvas, Size size) {
    final rect = Offset.zero & size;
    const stroke = 16.0;
    final paint = Paint()
      ..style = PaintingStyle.stroke
      ..strokeWidth = stroke
      ..strokeCap = StrokeCap.butt;

    final padded = rect.deflate(stroke / 2);

    // POS (46%)
    paint.color = AppColors.emerald;
    canvas.drawArc(padded, -math.pi / 2, math.pi * 2 * 0.46, false, paint);

    // WhatsApp (20%)
    paint.color = Colors.white;
    canvas.drawArc(padded, -math.pi / 2 + math.pi * 2 * 0.46, math.pi * 2 * 0.20, false, paint);

    // Web (34%)
    paint.color = AppColors.blue;
    canvas.drawArc(padded, -math.pi / 2 + math.pi * 2 * 0.66, math.pi * 2 * 0.34, false, paint);
  }

  @override
  bool shouldRepaint(covariant CustomPainter oldDelegate) => false;
}
