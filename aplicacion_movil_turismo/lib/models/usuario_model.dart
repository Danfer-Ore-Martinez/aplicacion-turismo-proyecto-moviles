
/// Modelo que representa a un usuario de la aplicación.
class Usuario {
  final int idUsuario;
  final String nombre;
  final String correo;

  const Usuario({
    required this.idUsuario,
    required this.nombre,
    required this.correo,
  });

  /// Convierte la respuesta JSON de la API en un objeto Usuario.
  factory Usuario.fromJson(Map<String, dynamic> json) {
    return Usuario(
      idUsuario: json['id_usuario'] as int,
      nombre: json['nombre'] as String,
      correo: json['correo'] as String,
    );
  }

  /// Convierte el objeto Usuario en un mapa JSON.
  Map<String, dynamic> toJson() {
    return {
      'id_usuario': idUsuario,
      'nombre': nombre,
      'correo': correo,
    };
  }
}
