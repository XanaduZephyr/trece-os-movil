/// Disponibilidad consolidada de una talla dentro del catálogo
/// (pestaña "Disponibilidad por talla" del módulo de productos).
class DisponibilidadTalla {
  final String talla;
  final String descripcion;
  final int orden;
  final int variantes;
  final int stock;
  final int alertas;

  const DisponibilidadTalla({
    required this.talla,
    required this.descripcion,
    required this.orden,
    required this.variantes,
    required this.stock,
    required this.alertas,
  });

  /// `true` cuando ninguna variante del catálogo usa esta talla.
  bool get sinAsignar => variantes == 0;
}
