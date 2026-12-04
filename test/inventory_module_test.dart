import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:trece_os_movil/features/inventory/data/inventario_repository.dart';
import 'package:trece_os_movil/features/inventory/models/producto_sku.dart';
import 'package:trece_os_movil/features/inventory/pages/inventory_page.dart';
import 'package:trece_os_movil/features/inventory/pages/products_page.dart';

/// Envuelve una página del módulo en un MaterialApp con Scaffold,
/// tal como lo hace [AppShell] en la aplicación real.
Widget _envolver(Widget hijo) {
  return MaterialApp(
    theme: ThemeData.dark(),
    home: Scaffold(body: hijo),
  );
}

void main() {
  group('InventarioRepository', () {
    test('registrarSku genera el código y actualiza las métricas', () {
      final repo = InventarioRepository.instance;
      final antes = repo.totalVariantes;

      final sku = repo.registrarSku(
        nombre: 'Camiseta Oversize',
        categoria: 'Camisetas Oversize',
        tela: '240 GSM',
        talla: 'XL',
        color: 'Negro',
        precio: 130000,
        stock: 10,
        stockMin: 8,
        ubicacion: 'Bodega central · C-01',
      );

      expect(repo.totalVariantes, antes + 1);
      expect(sku.sku, 'TB-CAM-240-NEG-XL');
      expect(sku.estado, EstadoStock.disponible);
      expect(repo.buscarPorId(sku.id)?.sku, sku.sku);
    });

    test('ajustarStock recalcula el estado derivado', () {
      final repo = InventarioRepository.instance;
      final sku = repo.skus.first;

      repo.ajustarStock(sku.id, 0);
      expect(repo.buscarPorId(sku.id)?.estado, EstadoStock.critico);
      expect(repo.criticos, greaterThan(0));

      repo.ajustarStock(sku.id, sku.stock);
      expect(repo.buscarPorId(sku.id)?.stock, sku.stock);
    });

    test('categorías 1:N consolidan variantes y stock', () {
      final repo = InventarioRepository.instance;
      final categoria = repo.categorias.first;

      final variantes = repo.variantesDeCategoria(categoria.nombre);
      final stock = repo.stockDeCategoria(categoria.nombre);

      expect(variantes, greaterThan(0));
      expect(stock, greaterThan(0));
      expect(
        repo.agruparProductos(categoria: categoria.nombre).length,
        lessThanOrEqualTo(repo.totalProductos),
      );
    });

    test('disponibilidad por talla suma el stock del catálogo', () {
      final repo = InventarioRepository.instance;
      final tallas = repo.disponibilidadPorTalla;

      expect(tallas, isNotEmpty);
      final total = tallas.fold<int>(0, (suma, talla) => suma + talla.stock);
      expect(total, repo.stockTotal);
    });
  });

  group('Pantallas del módulo de inventario', () {
    /// Emula la pantalla de un teléfono (390 x 844) para validar el layout real.
    Future<void> configurarMovil(WidgetTester tester) async {
      await tester.binding.setSurfaceSize(const Size(390, 844));
      addTearDown(() => tester.binding.setSurfaceSize(null));
    }

    testWidgets('InventoryPage muestra KPIs y variantes SKU', (tester) async {
      await configurarMovil(tester);
      await tester.pumpWidget(_envolver(const InventoryPage()));
      await tester.pumpAndSettle();

      expect(find.text('Inventario'), findsOneWidget);
      expect(find.text('Stock total'), findsOneWidget);
      expect(find.text('Nuevo SKU'), findsOneWidget);
      expect(find.textContaining('variantes'), findsWidgets);
    });

    testWidgets('ProductsPage cambia entre sus tres pestañas', (tester) async {
      await configurarMovil(tester);
      await tester.pumpWidget(_envolver(const ProductsPage()));
      await tester.pumpAndSettle();

      expect(find.text('Productos'), findsWidgets);
      expect(find.text('Variantes SKU'), findsOneWidget);

      // Pestaña de categorías con la relación 1:N.
      await tester.tap(find.text('Categorías'));
      await tester.pumpAndSettle();
      expect(find.text('Ver SKUs'), findsWidgets);
      expect(find.text('Camisetas Oversize'), findsWidgets);

      // Pestaña de disponibilidad por talla.
      await tester.tap(find.text('Tallas'));
      await tester.pumpAndSettle();
      expect(find.textContaining('und en bodega'), findsWidgets);
    });
  });
}
