/// Categoría del catálogo. Relación 1:N con los SKUs:
/// una categoría agrupa muchas variantes vendibles.
class Categoria {
  final int id;
  final String nombre;
  final String descripcion;
  final String estado;

  const Categoria({
    required this.id,
    required this.nombre,
    required this.descripcion,
    required this.estado,
  });

  factory Categoria.fromMap(Map<String, dynamic> map) {
    return Categoria(
      id: map['id'] as int,
      nombre: map['nombre'] as String,
      descripcion: map['descripcion'] as String,
      estado: map['estado'] as String,
    );
  }

  bool get activa => estado.toLowerCase() == 'activo';
}
