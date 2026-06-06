class UsuarioModel {
  final int id;
  final String nombre;
  final String email;
  final String username;
  final String rol;
  bool activo;

  UsuarioModel({
    required this.id,
    required this.nombre,
    required this.email,
    required this.username,
    required this.rol,
    required this.activo,
  });

  factory UsuarioModel.fromJson(Map<String, dynamic> json) {
    return UsuarioModel(
      id: json['id'],
      nombre: json['nombre'],
      email: json['email'],
      username: json['username'],
      rol: json['rol'],
      activo: json['activo'],
    );
  }
}