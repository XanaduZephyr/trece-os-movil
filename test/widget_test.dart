import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:trece_os_movil/features/orders/pages/orders_page.dart';
import 'package:trece_os_movil/features/returns/pages/returns_page.dart';
import 'package:trece_os_movil/features/sales/pages/sales_page.dart';

Widget _envolver(Widget child) => MaterialApp(home: Scaffold(body: child));

void main() {
  group('SalesPage (Ventas)', () {
    testWidgets('muestra KPIs, buscador y expande el detalle de la venta',
        (tester) async {
      tester.view.physicalSize = const Size(400, 1400);
      tester.view.devicePixelRatio = 1.0;
      addTearDown(tester.view.reset);

      await tester.pumpWidget(_envolver(const SalesPage()));

      // 4 tarjetas KPI superiores
      expect(find.text('Ventas de hoy'), findsOneWidget);
      expect(find.text('Ticket promedio'), findsOneWidget);
      expect(find.text('Pagos pendientes'), findsOneWidget);
      expect(find.text('Por despachar'), findsOneWidget);
      expect(find.text('VT-2026-0148'), findsOneWidget);

      // Expandir la fila: se muestra el detalle de SKUs y registro de pago
      await tester.tap(find.text('VT-2026-0148'));
      await tester.pumpAndSettle();
      expect(find.text('Detalle de venta:'), findsOneWidget);
      expect(find.textContaining('Subtotal'), findsOneWidget);
      expect(find.textContaining('Pago:'), findsOneWidget);

      // Buscador
      await tester.enterText(find.byType(TextField), 'Valentina');
      await tester.pumpAndSettle();
      expect(find.text('VT-2026-0147'), findsOneWidget);
      expect(find.text('VT-2026-0148'), findsNothing);

      // Filtro por canal WhatsApp
      final chipWhatsApp = find
          .ancestor(of: find.text('WhatsApp'), matching: find.byType(ChoiceChip))
          .first;
      await tester.enterText(find.byType(TextField), '');
      await tester.pumpAndSettle();
      await tester.tap(chipWhatsApp);
      await tester.pumpAndSettle();
      expect(find.text('VT-2026-0146'), findsOneWidget);
      expect(find.text('VT-2026-0148'), findsNothing);
    });
  });

  group('OrdersPage (Pedidos)', () {
    testWidgets('tabs con contadores, cambio de estado e historial del cliente',
        (tester) async {
      tester.view.physicalSize = const Size(400, 1400);
      tester.view.devicePixelRatio = 1.0;
      addTearDown(tester.view.reset);

      await tester.pumpWidget(_envolver(const OrdersPage()));

      // Tabs con contadores dinámicos
      expect(find.text('Todos (5)'), findsOneWidget);
      expect(find.text('Pendientes (1)'), findsOneWidget);
      expect(find.text('Pagados (2)'), findsOneWidget);

      // Filtrar pendientes
      await tester.tap(find.text('Pendientes (1)'));
      await tester.pumpAndSettle();
      expect(find.text('#TRC-00124'), findsOneWidget);
      expect(find.text('#TRC-00123'), findsNothing);

      // Cambiar el estado directo desde el DropdownButton de la fila
      await tester.tap(find.text('Pendiente'));
      await tester.pumpAndSettle();
      await tester.tap(find.text('Pagado').last);
      await tester.pumpAndSettle();
      expect(find.text('Pendientes (0)'), findsOneWidget);
      expect(find.text('Pagados (3)'), findsOneWidget);
      expect(find.text('#TRC-00124'), findsNothing);

      // Esperar a que expire el SnackBar anterior para que el nuevo
      // (el de WhatsApp) no quede encolado.
      await tester.pump(const Duration(seconds: 5));

      // Historial del cliente en BottomSheet
      await tester.tap(find.text('Todos (5)'));
      await tester.pumpAndSettle();
      await tester.tap(find.text('#TRC-00124'));
      await tester.pumpAndSettle();
      expect(find.text('Juan Pérez'), findsOneWidget);
      expect(find.text('Historial de pedidos'), findsOneWidget);
      expect(find.text('Enviar WhatsApp'), findsOneWidget);

      await tester.tap(find.text('Enviar WhatsApp'));
      await tester.pumpAndSettle();
      expect(find.text('Abriendo WhatsApp con Juan Pérez...'), findsOneWidget);
    });
  });

  group('ReturnsPage (Devoluciones)', () {
    testWidgets('KPIs, tabs y acciones Aprobar/Rechazar en BottomSheet',
        (tester) async {
      tester.view.physicalSize = const Size(400, 1400);
      tester.view.devicePixelRatio = 1.0;
      addTearDown(tester.view.reset);

      await tester.pumpWidget(_envolver(const ReturnsPage()));

      // 3 KPIs arriba
      expect(find.text('Tasa de devolución'), findsOneWidget);
      expect(find.text('Tiempo resolución'), findsOneWidget);
      expect(find.text('Reintegrado'), findsOneWidget);
      expect(find.text('Pendientes (1)'), findsOneWidget);

      // Abrir la gestión de una devolución
      await tester.tap(find.text('#DEV-0018'));
      await tester.pumpAndSettle();
      expect(find.text('Información'), findsOneWidget);
      expect(find.text('Evidencia'), findsOneWidget);
      expect(find.text('Talla incorrecta'), findsOneWidget);

      // Ver la evidencia
      await tester.tap(find.text('Evidencia'));
      await tester.pumpAndSettle();
      expect(find.text('evidencia-1.jpg'), findsOneWidget);

      // Aprobar desde el BottomSheet
      await tester.tap(find.text('Aprobar'));
      await tester.pumpAndSettle();
      expect(find.text('Devolución #DEV-0018 aprobada'), findsOneWidget);
      expect(find.text('Aprobadas (2)'), findsOneWidget);
      expect(find.text('En revisión (0)'), findsOneWidget);
    });
  });
}
