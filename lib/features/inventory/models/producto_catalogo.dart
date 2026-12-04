import 'producto_sku.dart';

/// Producto del catálogo agrupado por nombre + categoría.
/// Reúne sus variantes (talla/color) para la pestaña "Productos".
class ProductoCatalogo {
  final String nombre;
  final String categoria;
  final String tela;
  final String imagen;
  final List<ProductoSku> variantes;

  const ProductoCatalogo({
    required this.nombre,
    required this.categoria,
    required this.tela,
    required this.imagen,
    required this.variantes,
  });

  factory ProductoCatalogo.desdeVariantes(List<ProductoSku> variantes) {
    final ordenadas = List<ProductoSku>.of(variantes)
      ..sort((a, b) => a.talla.compareTo(b.talla));
    final primera = ordenadas.first;
    return ProductoCatalogo(
      nombre: primera.nombre,
      categoria: primera.categoria,
      tela: primera.tela,
      imagen: primera.imagen,
      variantes: ordenadas,
    );
  }

  int get variantesTotal => variantes.length;

  int get stockTotal => variantes.fold(0, (total, sku) => total + sku.stock);

  int get precioDesde => variantes
      .map((sku) => sku.precio)
      .reduce((a, b) => a < b ? a : b);

  int get precioHasta => variantes
      .map((sku) => sku.precio)
      .reduce((a, b) => a > b ? a : b);

  /// El estado más crítico entre todas las variantes del producto.
  EstadoStock get estadoConsolidado => variantes
      .map((sku) => sku.estado)
      .reduce((a, b) => a.index >= b.index ? a : b);
}
