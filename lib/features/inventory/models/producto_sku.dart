/// Estado de existencias calculado para cada variante SKU del catálogo.
enum EstadoStock {
  disponible('Disponible'),
  bajo('Bajo'),
  critico('Crítico');

  const EstadoStock(this.etiqueta);

  /// Etiqueta oficial usada en los mockups y en las insignias de estado.
  final String etiqueta;

  /// Regla de negocio TRECE OS: se compara la existencia actual contra el
  /// stock mínimo definido para la variante.
  /// - Menos del 35 % del mínimo  -> Crítico
  /// - Entre el 35 % y el mínimo  -> Bajo
  /// - Igual o superior al mínimo -> Disponible
  static EstadoStock calcular(int stock, int stockMin) {
    if (stock <= 0) return EstadoStock.critico;
    if (stockMin <= 0) return EstadoStock.disponible;
    final ratio = stock / stockMin;
    if (ratio < 0.35) return EstadoStock.critico;
    if (ratio < 1) return EstadoStock.bajo;
    return EstadoStock.disponible;
  }

  /// Devuelve el estado correspondiente a una etiqueta ('Disponible', ...).
  static EstadoStock? desdeEtiqueta(String etiqueta) {
    for (final estado in EstadoStock.values) {
      if (estado.etiqueta == etiqueta) return estado;
    }
    return null;
  }
}

/// Variante vendible del catálogo: producto + talla + color (1 SKU = 1 fila).
class ProductoSku {
  final int id;
  final String sku;
  final String nombre;
  final String tela;
  final String talla;
  final String color;
  final int colorHex;
  final int stock;
  final int stockMin;
  final int precio;
  final String categoria;
  final String imagen;
  final String ubicacion;

  const ProductoSku({
    required this.id,
    required this.sku,
    required this.nombre,
    required this.tela,
    required this.talla,
    required this.color,
    required this.colorHex,
    required this.stock,
    required this.stockMin,
    required this.precio,
    required this.categoria,
    required this.imagen,
    required this.ubicacion,
  });

  factory ProductoSku.fromMap(Map<String, dynamic> map) {
    return ProductoSku(
      id: map['id'] as int,
      sku: map['sku'] as String,
      nombre: map['name'] as String,
      tela: map['tela'] as String,
      talla: map['talla'] as String,
      color: map['color'] as String,
      colorHex: map['colorHex'] as int,
      stock: map['stock'] as int,
      stockMin: map['stockMin'] as int,
      precio: map['precio'] as int,
      categoria: map['categoria'] as String,
      imagen: map['imagen'] as String,
      ubicacion: map['ubicacion'] as String,
    );
  }

  /// Estado derivado del stock actual (siempre consistente tras un ajuste).
  EstadoStock get estado => EstadoStock.calcular(stock, stockMin);

  /// `true` cuando el SKU está por debajo del mínimo y exige reposición.
  bool get requiereReposicion => estado != EstadoStock.disponible;

  /// Proporción 0..1 del stock frente al mínimo, usada en barras de progreso.
  double get cobertura {
    if (stockMin <= 0) return 1;
    return (stock / stockMin).clamp(0.0, 1.0);
  }

  ProductoSku copyWith({
    String? sku,
    String? nombre,
    String? tela,
    String? talla,
    String? color,
    int? colorHex,
    int? stock,
    int? stockMin,
    int? precio,
    String? categoria,
    String? imagen,
    String? ubicacion,
  }) {
    return ProductoSku(
      id: id,
      sku: sku ?? this.sku,
      nombre: nombre ?? this.nombre,
      tela: tela ?? this.tela,
      talla: talla ?? this.talla,
      color: color ?? this.color,
      colorHex: colorHex ?? this.colorHex,
      stock: stock ?? this.stock,
      stockMin: stockMin ?? this.stockMin,
      precio: precio ?? this.precio,
      categoria: categoria ?? this.categoria,
      imagen: imagen ?? this.imagen,
      ubicacion: ubicacion ?? this.ubicacion,
    );
  }
}
