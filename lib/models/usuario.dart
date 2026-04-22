class Usuario {
  final String token;
  final String nombre;
  final String email;
  final String role;

  Usuario({
    required this.token,
    required this.nombre,
    required this.email,
    required this.role,
  });

  factory Usuario.fromJson(Map<String, dynamic> json) => Usuario(
        token: json['token'],
        nombre: json['nombre'],
        email: json['email'],
        role: json['role'],
      );

  bool get isAdmin => role == 'ADMIN';
  bool get isChef => role == 'CHEF';
  bool get isCliente => role == 'CLIENTE';
}
