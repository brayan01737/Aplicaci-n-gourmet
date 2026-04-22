class Pedido {
  final int id;
  final String clienteNombre;
  final List<dynamic> items;
  final double total;
  final String estado;
  final String fechaCreacion;

  Pedido({
    required this.id,
    required this.clienteNombre,
    required this.items,
    required this.total,
    required this.estado,
    required this.fechaCreacion,
  });

  factory Pedido.fromJson(Map<String, dynamic> json) => Pedido(
        id: json['id'],
        clienteNombre: json['clienteNombre'] ?? '',
        items: json['items'] ?? [],
        total: (json['total'] as num).toDouble(),
        estado: json['estado'] ?? 'PENDIENTE',
        fechaCreacion: json['fechaCreacion'] ?? '',
      );

  bool get isPendiente => estado == 'PENDIENTE';
  bool get isEnProceso => estado == 'EN_PROCESO';
  bool get isListo => estado == 'LISTO';
  bool get isEntregado => estado == 'ENTREGADO';
}
