/// Parada de una ruta sugerida: qué destino visitar, en qué día y a qué hora.
class ParadaRuta {
  final int idDestino; // debe existir en la tabla DESTINO
  final int dia; // 1 = primer día de la ruta
  final String hora; // formato HH:mm
  final String? nota;

  const ParadaRuta({
    required this.idDestino,
    this.dia = 1,
    required this.hora,
    this.nota,
  });
}

/// Combinación recomendada de destinos.
class RutaSugerida {
  final String id;
  final String titulo;
  final String descripcion;
  final String duracion; // texto para mostrar, ej. "1 día"
  final int dias;
  final List<String> etiquetas;
  final List<ParadaRuta> paradas;
  final List<String> consejos;

  const RutaSugerida({
    required this.id,
    required this.titulo,
    required this.descripcion,
    required this.duracion,
    this.dias = 1,
    this.etiquetas = const [],
    required this.paradas,
    this.consejos = const [],
  });
}
