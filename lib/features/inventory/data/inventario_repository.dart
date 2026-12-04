import 'package:flutter/foundation.dart';

import '../../../shared/data/mock_data.dart';
import '../models/categoria.dart';
import '../models/disponibilidad_talla.dart';
import '../models/producto_catalogo.dart';
import '../models/producto_sku.dart';

/// Repositorio en memoria del módulo Inventario & Catálogo.
///
/// Se alimenta de [MockData] y permite ajustar existencias, editar variantes
/// y registrar nuevos SKUs mientras el backend no esté disponible.
/// Al extender [ChangeNotifier], las pantallas de inventario y de productos
/// comparten exactamente el mismo estado.
class InventarioRepository extends ChangeNotifier {
  InventarioRepository._() {
    _skus = MockData.products.map(ProductoSku.fromMap).toList();
    _categorias = MockData.categories.map(Categoria.fromMap).toList();
    _ordenTallas = {
      for (final talla in MockData.sizes) talla['talla'] as String: talla['orden'] as int,
    };
    _descripcionTallas = {
      for (final talla in MockData.sizes)
        talla['talla'] as String: talla['descripcion'] as String,
    };
    _siguienteId = _skus.fold<int>(0, (mayor, sku) => sku.id > mayor ? sku.id : mayor) + 1;
    _hexColores = {
      for (final color in MockData.colors)
        color['nombre'] as String: color['colorInt'] as int,
    };
  }

  static final InventarioRepository instance = InventarioRepository._();

  /// Telas usadas por los chips de filtro del inventario.
  static const List<String> telasFiltro = ['240 GSM', '400 GSM'];

  /// Motivos disponibles al registrar un ajuste manual de existencias.
  static const List<String> motivosAjuste = [
    'Conteo físico',
    'Entrada de taller',
    'Devolución de cliente',
    'Salida por venta',
    'Producto dañado',
    'Otro',
  ];

  late final List<ProductoSku> _skus;
  late final List<Categoria> _categorias;
  late final Map<String, int> _ordenTallas;
  late final Map<String, String> _descripcionTallas;
  late final Map<String, int> _hexColores;
  late int _siguienteId;

  List<ProductoSku> get skus => List<ProductoSku>.unmodifiable(_skus);

  List<Categoria> get categorias => List<Categoria>.unmodifiable(_categorias);

  // ---------------------------------------------------------------- Métricas

  /// Productos distintos (nombre) del catálogo.
  int get totalProductos => _skus.map((sku) => sku.nombre).toSet().length;

  /// Variantes SKU (producto + talla + color).
  int get totalVariantes => _skus.length;

  int get stockTotal => _skus.fold(0, (total, sku) => total + sku.stock);

  /// Variantes por debajo o iguales al mínimo definido.
  int get bajoMinimo => _skus.where((sku) => sku.requiereReposicion).length;

  int get criticos => _skus.where((sku) => sku.estado == EstadoStock.critico).length;

  // ----------------------------------------------------------------- Catálogo

  List<String> get tallasDisponibles {
    final tallas = <String>{..._ordenTallas.keys, ..._skus.map((sku) => sku.talla)};
    final ordenadas = tallas.toList()
      ..sort((a, b) => (_ordenTallas[a] ?? 99).compareTo(_ordenTallas[b] ?? 99));
    return ordenadas;
  }

  List<String> get telasDisponibles {
    final telas = _skus.map((sku) => sku.tela).toSet().toList()..sort();
    return telas;
  }

  List<String> get coloresDisponibles {
    final colores = <String>{
      ..._hexColores.keys,
      ..._skus.map((sku) => sku.color),
    }.toList()..sort();
    return colores;
  }

  List<String> get nombresCategorias =>
      _categorias.map((categoria) => categoria.nombre).toList();

  /// Color hexadecimal (ARGB) asociado al nombre de un color del catálogo.
  int hexDeColor(String color) {
    final hex = _hexColores[color];
    if (hex != null) return hex;
    for (final sku in _skus) {
      if (sku.color == color) return sku.colorHex;
    }
    return 0xFF000000;
  }

  int variantesDeCategoria(String categoria) =>
      _skus.where((sku) => sku.categoria == categoria).length;

  int stockDeCategoria(String categoria) => _skus
      .where((sku) => sku.categoria == categoria)
      .fold(0, (total, sku) => total + sku.stock);

  // ----------------------------------------------------------------- Consultas

  ProductoSku? buscarPorId(int id) {
    for (final sku in _skus) {
      if (sku.id == id) return sku;
    }
    return null;
  }

  /// Filtro combinado usado por la pantalla de inventario:
  /// buscador por SKU/nombre/color/categoría + tela + estado.
  List<ProductoSku> filtrar({
    String busqueda = '',
    String? tela,
    EstadoStock? estado,
    String? categoria,
  }) {
    final termino = busqueda.trim().toLowerCase();
    return _skus.where((sku) {
      if (tela != null && sku.tela != tela) return false;
      if (estado != null && sku.estado != estado) return false;
      if (categoria != null && sku.categoria != categoria) return false;
      if (termino.isEmpty) return true;
      return sku.sku.toLowerCase().contains(termino) ||
          sku.nombre.toLowerCase().contains(termino) ||
          sku.color.toLowerCase().contains(termino) ||
          sku.categoria.toLowerCase().contains(termino);
    }).toList();
  }

  /// Agrupa los SKUs por producto (nombre + categoría) para la pestaña
  /// "Productos", con filtro opcional por categoría.
  List<ProductoCatalogo> agruparProductos({String? categoria}) {
    final grupos = <String, List<ProductoSku>>{};
    for (final sku in _skus) {
      if (categoria != null && sku.categoria != categoria) continue;
      grupos
          .putIfAbsent('${sku.nombre}|${sku.categoria}', () => <ProductoSku>[])
          .add(sku);
    }
    final productos = grupos.values.map(ProductoCatalogo.desdeVariantes).toList()
      ..sort((a, b) => a.nombre.compareTo(b.nombre));
    return productos;
  }

  /// Consolida existencias y alertas por talla (pestaña "Tallas").
  List<DisponibilidadTalla> get disponibilidadPorTalla {
    return tallasDisponibles.map((talla) {
      final variantes = _skus.where((sku) => sku.talla == talla).toList();
      return DisponibilidadTalla(
        talla: talla,
        descripcion: _descripcionTallas[talla] ?? 'Talla $talla',
        orden: _ordenTallas[talla] ?? 99,
        variantes: variantes.length,
        stock: variantes.fold(0, (total, sku) => total + sku.stock),
        alertas: variantes.where((sku) => sku.requiereReposicion).length,
      );
    }).toList();
  }

  // ---------------------------------------------------------------- Mutaciones

  /// Ajusta las existencias de una variante (el estado se recalcula solo).
  void ajustarStock(int skuId, int nuevoStock) {
    final index = _skus.indexWhere((sku) => sku.id == skuId);
    if (index < 0) return;
    final stockFinal = nuevoStock < 0 ? 0 : nuevoStock;
    if (_skus[index].stock == stockFinal) return;
    _skus[index] = _skus[index].copyWith(stock: stockFinal);
    notifyListeners();
  }

  /// Reemplaza una variante existente (edición desde el formulario).
  void editarSku(ProductoSku sku) {
    final index = _skus.indexWhere((item) => item.id == sku.id);
    if (index < 0) return;
    _skus[index] = sku;
    notifyListeners();
  }

  /// Registra una nueva variante y devuelve el SKU creado.
  ProductoSku registrarSku({
    required String nombre,
    required String categoria,
    required String tela,
    required String talla,
    required String color,
    required int precio,
    required int stock,
    required int stockMin,
    required String ubicacion,
  }) {
    final sku = ProductoSku(
      id: _siguienteId,
      sku: _generarCodigoSku(nombre: nombre, tela: tela, color: color, talla: talla),
      nombre: nombre,
      tela: tela,
      talla: talla,
      color: color,
      colorHex: hexDeColor(color),
      stock: stock,
      stockMin: stockMin,
      precio: precio,
      categoria: categoria,
      imagen: _imagenSugerida(nombre),
      ubicacion: ubicacion,
    );
    _siguienteId++;
    _skus.add(sku);
    notifyListeners();
    return sku;
  }

  // ------------------------------------------------------------------ Privados

  String _generarCodigoSku({
    required String nombre,
    required String tela,
    required String color,
    required String talla,
  }) {
    final gsm = tela.replaceAll(RegExp(r'[^0-9]'), '');
    return 'TB-${_abreviatura(nombre, 3)}-${gsm.isEmpty ? '000' : gsm}'
        '-${_abreviatura(color, 3)}-${_abreviatura(talla, 2)}';
  }

  String _abreviatura(String texto, int largo) {
    final limpio =
        texto.replaceAll(RegExp(r'[^A-Za-z0-9ÁÉÍÓÚÑáéíóúñ ]'), '').trim();
    if (limpio.isEmpty) return 'GEN';
    final primera = limpio.split(' ').first;
    final base = primera.length >= largo ? primera.substring(0, largo) : primera;
    return base.toUpperCase();
  }

  String _imagenSugerida(String nombre) {
    final clave = nombre.toLowerCase();
    if (clave.contains('hoodie')) return 'assets/images/hoodie-essential.png';
    if (clave.contains('pantal')) return 'assets/images/pantalon-cargo.png';
    if (clave.contains('gorra')) return 'assets/images/gorra-classic.png';
    if (clave.contains('buzo')) return 'assets/images/buzo-zip.png';
    if (clave.contains('heavy')) return 'assets/images/camiseta-heavy.png';
    return 'assets/images/camiseta-oversize.png';
  }
}
