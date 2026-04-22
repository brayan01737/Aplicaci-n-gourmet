class Producto {
  final int id;
  final String nombre;
  final String descripcion;
  final double precio;
  final String categoria;
  final String? imagenUrl;
  final bool disponible;

  Producto({
    required this.id,
    required this.nombre,
    required this.descripcion,
    required this.precio,
    required this.categoria,
    this.imagenUrl,
    required this.disponible,
  });

  factory Producto.fromJson(Map<String, dynamic> json) => Producto(
        id: json['id'],
        nombre: json['nombre'],
        descripcion: json['descripcion'] ?? '',
        precio: (json['precio'] as num).toDouble(),
        categoria: json['categoria'] ?? 'General',
        imagenUrl: json['imagenUrl'],
        disponible: json['disponible'] ?? true,
      );
}
