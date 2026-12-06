import '../models/ruta_model.dart';

// Rutas sugeridas. Solo usan los 11 destinos de la base de datos:
// 1 Huacachina, 2 Cachiche, 3 Tacama, 4 Cañón de los Perdidos,
// 5 Santuario del Señor de Luren, 6 Bosque de Piedras, 7 Palmera de las
// 7 Cabezas, 8 Fiesta de la Vendimia, 9 Procesión del Señor de Luren,
// 10 Museo Adolfo Bermúdez Jenkins, 11 Parque de la Palma.
//
// IMPORTANTE: los horarios y consejos son referenciales. Verifica los
// tiempos de traslado y los horarios de cada lugar antes de entregar.
const List<RutaSugerida> rutasSugeridas = [
  RutaSugerida(
    id: 'clasica',
    titulo: 'Ruta clásica de Ica',
    descripcion: 'Leyendas, vino y el atardecer en el oasis.',
    duracion: '1 día',
    etiquetas: ['Más popular', 'Naturaleza y vino'],
    paradas: [
      ParadaRuta(idDestino: 2, hora: '09:00'),
      ParadaRuta(idDestino: 3, hora: '11:30'),
      ParadaRuta(
        idDestino: 1,
        hora: '16:00',
        nota: 'Atardecer en las dunas',
      ),
    ],
    consejos: [
      'Lleva protector solar, sombrero y agua.',
      'Ve a Huacachina por la tarde: hay menos calor y mejor luz.',
      'Confirma el horario de la bodega antes de salir.',
    ],
  ),
  RutaSugerida(
    id: 'aventura',
    titulo: 'Aventura en el desierto',
    descripcion: 'Rappel, rocas y dunas para un día de acción.',
    duracion: '1 día',
    etiquetas: ['Aventura'],
    paradas: [
      ParadaRuta(idDestino: 4, hora: '08:00'),
      ParadaRuta(idDestino: 6, hora: '13:00'),
      ParadaRuta(idDestino: 1, hora: '16:30'),
    ],
    consejos: [
      'Usa zapatillas cómodas y ropa ligera.',
      'Empieza temprano para evitar las horas de más calor.',
      'Lleva agua suficiente: hay pocos puntos de venta.',
    ],
  ),
  RutaSugerida(
    id: 'cultural',
    titulo: 'Ica cultural y religiosa',
    descripcion: 'Historia, fe y tradiciones de la ciudad.',
    duracion: '1 día',
    etiquetas: ['Cultural', 'Religioso'],
    paradas: [
      ParadaRuta(idDestino: 10, hora: '09:00'),
      ParadaRuta(idDestino: 5, hora: '11:30'),
      ParadaRuta(idDestino: 7, hora: '14:00'),
      ParadaRuta(idDestino: 11, hora: '16:00'),
    ],
    consejos: [
      'Ve con ropa respetuosa para la visita al santuario.',
      'Revisa el horario del museo: cierra por la tarde.',
    ],
  ),
  RutaSugerida(
    id: 'medio_dia',
    titulo: 'Medio día en la ciudad',
    descripcion: 'Un plan corto para conocer lo esencial del centro.',
    duracion: 'Medio día',
    etiquetas: ['Plan corto'],
    paradas: [
      ParadaRuta(idDestino: 10, hora: '09:00'),
      ParadaRuta(idDestino: 5, hora: '11:00'),
      ParadaRuta(idDestino: 11, hora: '12:00'),
    ],
    consejos: [
      'Ideal si tienes pocas horas disponibles.',
      'Lleva efectivo para pequeños gastos.',
    ],
  ),
  RutaSugerida(
    id: 'fin_de_semana',
    titulo: 'Fin de semana en Ica',
    descripcion: 'Dos días: lo clásico primero y la aventura después.',
    duracion: '2 días',
    dias: 2,
    etiquetas: ['Completo'],
    paradas: [
      ParadaRuta(idDestino: 2, dia: 1, hora: '09:00'),
      ParadaRuta(idDestino: 3, dia: 1, hora: '11:30'),
      ParadaRuta(idDestino: 1, dia: 1, hora: '16:00'),
      ParadaRuta(idDestino: 4, dia: 2, hora: '08:00'),
      ParadaRuta(idDestino: 6, dia: 2, hora: '13:00'),
      ParadaRuta(idDestino: 5, dia: 2, hora: '17:00'),
    ],
    consejos: [
      'Reserva alojamiento con anticipación en fines de semana largos.',
      'Deja el segundo día más libre por si cambian los planes.',
    ],
  ),
];
