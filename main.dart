// Pantalla 3: DESTINOS (Hugo) - Ica Tours
// Pega este archivo como lib/main.dart y ejecuta: flutter run
// No necesita paquetes externos.

import 'package:flutter/material.dart';

void main() => runApp(const IcaToursApp());

const Color kPrimary = Color(0xFF0E6B5C); // verde azulado del prototipo
const Color kBackground = Color(0xFFF5F6F5);

class IcaToursApp extends StatelessWidget {
  const IcaToursApp({super.key});

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      title: 'Ica Tours',
      debugShowCheckedModeBanner: false,
      theme: ThemeData(
        useMaterial3: true,
        colorScheme: ColorScheme.fromSeed(seedColor: kPrimary),
        scaffoldBackgroundColor: kBackground,
      ),
      home: const DestinosScreen(),
    );
  }
}

// ---------------------------------------------------------------------------
// MODELO
// ---------------------------------------------------------------------------
class Destino {
  final String nombre;
  final String categoria;
  final String descripcion;
  final String ubicacion;
  final double valoracion;
  final String horario;
  final double precio; // entrada en soles (0 = gratis)
  final IconData icono;
  final Color color;
  final String? imagenUrl; // opcional: si falla, se muestra un fondo de color
  bool favorito;

  Destino({
    required this.nombre,
    required this.categoria,
    required this.descripcion,
    required this.ubicacion,
    required this.valoracion,
    required this.horario,
    required this.precio,
    required this.icono,
    required this.color,
    this.imagenUrl,
    this.favorito = false,
  });
}

// Datos de ejemplo (luego se pueden reemplazar por la API / base de datos)
final List<Destino> kDestinos = [
  Destino(
    nombre: 'Laguna de Huacachina',
    categoria: 'Naturaleza',
    descripcion:
        'Oasis natural rodeado de enormes dunas a pocos minutos de la ciudad de Ica. '
        'Ideal para sandboarding, paseos en buggy y ver el atardecer.',
    ubicacion: 'Huacachina, Ica',
    valoracion: 4.8,
    horario: 'Todo el día',
    precio: 0,
    icono: Icons.water,
    color: Color(0xFF2E8B7A),
  ),
  Destino(
    nombre: 'Bosque de Piedras',
    categoria: 'Aventura',
    descripcion:
        'Formaciones rocosas en pleno desierto, perfectas para la caminata, '
        'la fotografía y la exploración.',
    ubicacion: 'Ica, Perú',
    valoracion: 4.5,
    horario: '08:00 - 17:00',
    precio: 10,
    icono: Icons.terrain,
    color: Color(0xFF8D6E4A),
  ),
  Destino(
    nombre: 'Bodega Tacama',
    categoria: 'Gastronomía',
    descripcion:
        'La bodega más antigua de América. Recorrido por los viñedos con '
        'degustación de vinos y piscos.',
    ubicacion: 'Valle de Ica',
    valoracion: 4.7,
    horario: '09:00 - 17:00',
    precio: 35,
    icono: Icons.wine_bar,
    color: Color(0xFF8E3B5A),
  ),
  Destino(
    nombre: 'Museo Regional de Ica',
    categoria: 'Cultura',
    descripcion:
        'Exhibe momias, textiles y cerámica de las culturas Paracas y Nasca, '
        'además de cráneos con deformación craneal.',
    ubicacion: 'Centro de Ica',
    valoracion: 4.3,
    horario: '08:30 - 18:00',
    precio: 10,
    icono: Icons.museum,
    color: Color(0xFF5B6C8F),
  ),
  Destino(
    nombre: 'Reserva de Paracas',
    categoria: 'Naturaleza',
    descripcion:
        'Desierto que se une con el mar. Playa Roja, La Catedral y una gran '
        'variedad de aves y lobos marinos.',
    ubicacion: 'Paracas, Ica',
    valoracion: 4.9,
    horario: '08:00 - 16:30',
    precio: 11,
    icono: Icons.landscape,
    color: Color(0xFFB5543C),
  ),
  Destino(
    nombre: 'Islas Ballestas',
    categoria: 'Naturaleza',
    descripcion:
        'Paseo en lancha para ver lobos marinos, pingüinos de Humboldt y '
        'aves guaneras. Se ve también el Candelabro.',
    ubicacion: 'Paracas, Ica',
    valoracion: 4.8,
    horario: '08:00 - 12:00',
    precio: 45,
    icono: Icons.directions_boat,
    color: Color(0xFF2F6F9F),
  ),
  Destino(
    nombre: 'Plaza de Armas de Ica',
    categoria: 'Cultura',
    descripcion:
        'Corazón histórico de la ciudad, con la Catedral y la Casa de la '
        'Cultura. Buen punto de partida para caminar.',
    ubicacion: 'Centro de Ica',
    valoracion: 4.1,
    horario: 'Todo el día',
    precio: 0,
    icono: Icons.account_balance,
    color: Color(0xFF6D7F3F),
  ),
  Destino(
    nombre: 'Dunas de Ocucaje',
    categoria: 'Aventura',
    descripcion:
        'Desierto de Ocucaje con paisajes lunares y yacimientos fósiles. '
        'Recomendado hacer tour guiado.',
    ubicacion: 'Ocucaje, Ica',
    valoracion: 4.4,
    horario: '08:00 - 17:00',
    precio: 20,
    icono: Icons.wb_sunny,
    color: Color(0xFFC08A2E),
  ),
];

const List<String> kCategorias = [
  'Todos',
  'Naturaleza',
  'Aventura',
  'Cultura',
  'Gastronomía',
  'Favoritos',
];

// ---------------------------------------------------------------------------
// PANTALLA DESTINOS
// ---------------------------------------------------------------------------
class DestinosScreen extends StatefulWidget {
  const DestinosScreen({super.key});

  @override
  State<DestinosScreen> createState() => _DestinosScreenState();
}

class _DestinosScreenState extends State<DestinosScreen> {
  String _categoria = 'Todos';
  String _busqueda = '';
  int _tabActual = 1; // 1 = Destinos

  List<Destino> get _filtrados {
    return kDestinos.where((d) {
      final okCategoria = _categoria == 'Todos' ||
          (_categoria == 'Favoritos' ? d.favorito : d.categoria == _categoria);
      final q = _busqueda.toLowerCase().trim();
      final okBusqueda = q.isEmpty ||
          d.nombre.toLowerCase().contains(q) ||
          d.ubicacion.toLowerCase().contains(q);
      return okCategoria && okBusqueda;
    }).toList();
  }

  @override
  Widget build(BuildContext context) {
    final lista = _filtrados;

    return Scaffold(
      appBar: AppBar(
        backgroundColor: kPrimary,
        foregroundColor: Colors.white,
        title: const Text('Ica Tours',
            style: TextStyle(fontWeight: FontWeight.w600)),
      ),
      body: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          const Padding(
            padding: EdgeInsets.fromLTRB(16, 16, 16, 4),
            child: Text('Destinos',
                style: TextStyle(fontSize: 22, fontWeight: FontWeight.bold)),
          ),
          const Padding(
            padding: EdgeInsets.symmetric(horizontal: 16),
            child: Text('Descubre qué visitar en Ica',
                style: TextStyle(color: Colors.black54)),
          ),
          // Buscador
          Padding(
            padding: const EdgeInsets.fromLTRB(16, 12, 16, 8),
            child: TextField(
              onChanged: (v) => setState(() => _busqueda = v),
              decoration: InputDecoration(
                hintText: 'Buscar destino...',
                prefixIcon: const Icon(Icons.search),
                filled: true,
                fillColor: Colors.white,
                contentPadding: const EdgeInsets.symmetric(vertical: 0),
                border: OutlineInputBorder(
                  borderRadius: BorderRadius.circular(12),
                  borderSide: const BorderSide(color: Color(0xFFDDDDDD)),
                ),
                enabledBorder: OutlineInputBorder(
                  borderRadius: BorderRadius.circular(12),
                  borderSide: const BorderSide(color: Color(0xFFDDDDDD)),
                ),
                focusedBorder: OutlineInputBorder(
                  borderRadius: BorderRadius.circular(12),
                  borderSide: const BorderSide(color: kPrimary, width: 1.5),
                ),
              ),
            ),
          ),
          // Categorías
          SizedBox(
            height: 40,
            child: ListView.separated(
              scrollDirection: Axis.horizontal,
              padding: const EdgeInsets.symmetric(horizontal: 16),
              itemCount: kCategorias.length,
              separatorBuilder: (_, __) => const SizedBox(width: 8),
              itemBuilder: (_, i) {
                final c = kCategorias[i];
                final activo = c == _categoria;
                return ChoiceChip(
                  label: Text(c),
                  selected: activo,
                  showCheckmark: false,
                  selectedColor: kPrimary,
                  backgroundColor: Colors.white,
                  labelStyle: TextStyle(
                    color: activo ? Colors.white : Colors.black87,
                    fontWeight: FontWeight.w500,
                  ),
                  onSelected: (_) => setState(() => _categoria = c),
                );
              },
            ),
          ),
          const SizedBox(height: 8),
          // Lista
          Expanded(
            child: lista.isEmpty
                ? const Center(
                    child: Text('No se encontraron destinos',
                        style: TextStyle(color: Colors.black54)))
                : ListView.builder(
                    padding: const EdgeInsets.fromLTRB(16, 4, 16, 16),
                    itemCount: lista.length,
                    itemBuilder: (_, i) {
                      final d = lista[i];
                      return _DestinoCard(
                        destino: d,
                        onFavorito: () =>
                            setState(() => d.favorito = !d.favorito),
                        onTap: () async {
                          await Navigator.push(
                            context,
                            MaterialPageRoute(
                                builder: (_) => DetalleDestinoScreen(destino: d)),
                          );
                          setState(() {}); // refresca el corazón al volver
                        },
                      );
                    },
                  ),
          ),
        ],
      ),
      bottomNavigationBar: NavigationBar(
        selectedIndex: _tabActual,
        backgroundColor: Colors.white,
        indicatorColor: const Color(0x220E6B5C),
        onDestinationSelected: (i) {
          // Las demás pantallas las hacen mis compañeros; aquí solo se marca la pestaña.
          if (i != 1) {
            ScaffoldMessenger.of(context).showSnackBar(
              const SnackBar(
                  content: Text('Esta pantalla la desarrolla otro integrante'),
                  duration: Duration(seconds: 1)),
            );
          }
        },
        destinations: const [
          NavigationDestination(
              icon: Icon(Icons.home_outlined),
              selectedIcon: Icon(Icons.home, color: kPrimary),
              label: 'Inicio'),
          NavigationDestination(
              icon: Icon(Icons.place_outlined),
              selectedIcon: Icon(Icons.place, color: kPrimary),
              label: 'Destinos'),
          NavigationDestination(
              icon: Icon(Icons.luggage_outlined),
              selectedIcon: Icon(Icons.luggage, color: kPrimary),
              label: 'Mi viaje'),
          NavigationDestination(
              icon: Icon(Icons.map_outlined),
              selectedIcon: Icon(Icons.map, color: kPrimary),
              label: 'Viajes'),
          NavigationDestination(
              icon: Icon(Icons.person_outline),
              selectedIcon: Icon(Icons.person, color: kPrimary),
              label: 'Perfil'),
        ],
      ),
    );
  }
}

// ---------------------------------------------------------------------------
// TARJETA DE DESTINO
// ---------------------------------------------------------------------------
class _DestinoCard extends StatelessWidget {
  final Destino destino;
  final VoidCallback onTap;
  final VoidCallback onFavorito;

  const _DestinoCard({
    required this.destino,
    required this.onTap,
    required this.onFavorito,
  });

  @override
  Widget build(BuildContext context) {
    return Card(
      margin: const EdgeInsets.only(bottom: 14),
      elevation: 0,
      color: Colors.white,
      clipBehavior: Clip.antiAlias,
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
      child: InkWell(
        onTap: onTap,
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Stack(
              children: [
                _ImagenDestino(destino: destino, alto: 150),
                Positioned(
                  top: 8,
                  right: 8,
                  child: CircleAvatar(
                    backgroundColor: Colors.white,
                    radius: 18,
                    child: IconButton(
                      padding: EdgeInsets.zero,
                      onPressed: onFavorito,
                      icon: Icon(
                        destino.favorito
                            ? Icons.favorite
                            : Icons.favorite_border,
                        color: destino.favorito ? Colors.red : Colors.black54,
                        size: 20,
                      ),
                    ),
                  ),
                ),
                Positioned(
                  left: 10,
                  bottom: 10,
                  child: Container(
                    padding:
                        const EdgeInsets.symmetric(horizontal: 10, vertical: 4),
                    decoration: BoxDecoration(
                      color: kPrimary,
                      borderRadius: BorderRadius.circular(20),
                    ),
                    child: Text(destino.categoria,
                        style: const TextStyle(
                            color: Colors.white,
                            fontSize: 12,
                            fontWeight: FontWeight.w500)),
                  ),
                ),
              ],
            ),
            Padding(
              padding: const EdgeInsets.all(12),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Row(
                    children: [
                      Expanded(
                        child: Text(destino.nombre,
                            style: const TextStyle(
                                fontSize: 16, fontWeight: FontWeight.bold)),
                      ),
                      const Icon(Icons.star, color: Color(0xFFF5A623), size: 18),
                      const SizedBox(width: 2),
                      Text(destino.valoracion.toStringAsFixed(1),
                          style: const TextStyle(fontWeight: FontWeight.w600)),
                    ],
                  ),
                  const SizedBox(height: 4),
                  Row(
                    children: [
                      const Icon(Icons.place, size: 15, color: kPrimary),
                      const SizedBox(width: 4),
                      Text(destino.ubicacion,
                          style: const TextStyle(color: Colors.black54)),
                    ],
                  ),
                  const SizedBox(height: 6),
                  Text(destino.descripcion,
                      maxLines: 2,
                      overflow: TextOverflow.ellipsis,
                      style: const TextStyle(color: Colors.black87)),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }
}

// Imagen del destino: usa la URL si existe; si no, un fondo de color con icono.
class _ImagenDestino extends StatelessWidget {
  final Destino destino;
  final double alto;
  const _ImagenDestino({required this.destino, required this.alto});

  @override
  Widget build(BuildContext context) {
    final fondo = Container(
      height: alto,
      width: double.infinity,
      decoration: BoxDecoration(
        gradient: LinearGradient(
          colors: [destino.color, const Color(0xFF0E3B33)],
          begin: Alignment.topLeft,
          end: Alignment.bottomRight,
        ),
      ),
      child: Icon(destino.icono, size: 56, color: Colors.white70),
    );
    if (destino.imagenUrl == null) return fondo;
    return Image.network(
      destino.imagenUrl!,
      height: alto,
      width: double.infinity,
      fit: BoxFit.cover,
      errorBuilder: (_, __, ___) => fondo,
    );
  }
}

// ---------------------------------------------------------------------------
// DETALLE DEL DESTINO (dentro del lugar elegido)
// ---------------------------------------------------------------------------
class DetalleDestinoScreen extends StatefulWidget {
  final Destino destino;
  const DetalleDestinoScreen({super.key, required this.destino});

  @override
  State<DetalleDestinoScreen> createState() => _DetalleDestinoScreenState();
}

class _DetalleDestinoScreenState extends State<DetalleDestinoScreen> {
  @override
  Widget build(BuildContext context) {
    final d = widget.destino;
    return Scaffold(
      body: CustomScrollView(
        slivers: [
          SliverAppBar(
            pinned: true,
            expandedHeight: 240,
            backgroundColor: kPrimary,
            foregroundColor: Colors.white,
            actions: [
              IconButton(
                onPressed: () => setState(() => d.favorito = !d.favorito),
                icon: Icon(
                    d.favorito ? Icons.favorite : Icons.favorite_border,
                    color: d.favorito ? Colors.redAccent : Colors.white),
              ),
            ],
            flexibleSpace: FlexibleSpaceBar(
              title: Text(d.nombre, style: const TextStyle(fontSize: 16)),
              background: _ImagenDestino(destino: d, alto: 240),
            ),
          ),
          SliverToBoxAdapter(
            child: Padding(
              padding: const EdgeInsets.all(16),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Row(
                    children: [
                      Chip(
                        label: Text(d.categoria,
                            style: const TextStyle(color: Colors.white)),
                        backgroundColor: kPrimary,
                        side: BorderSide.none,
                      ),
                      const Spacer(),
                      const Icon(Icons.star, color: Color(0xFFF5A623)),
                      const SizedBox(width: 4),
                      Text(d.valoracion.toStringAsFixed(1),
                          style: const TextStyle(
                              fontSize: 16, fontWeight: FontWeight.bold)),
                    ],
                  ),
                  const SizedBox(height: 12),
                  const Text('Descripción',
                      style:
                          TextStyle(fontSize: 18, fontWeight: FontWeight.bold)),
                  const SizedBox(height: 6),
                  Text(d.descripcion, style: const TextStyle(height: 1.4)),
                  const SizedBox(height: 18),
                  _InfoFila(
                      icono: Icons.place, titulo: 'Ubicación', valor: d.ubicacion),
                  _InfoFila(
                      icono: Icons.access_time,
                      titulo: 'Horario',
                      valor: d.horario),
                  _InfoFila(
                      icono: Icons.payments_outlined,
                      titulo: 'Entrada',
                      valor: d.precio == 0
                          ? 'Gratis'
                          : 'S/ ${d.precio.toStringAsFixed(2)}'),
                  const SizedBox(height: 16),
                  // Espacio para el mapa (Google Maps lo integran después)
                  Container(
                    height: 140,
                    width: double.infinity,
                    decoration: BoxDecoration(
                      color: const Color(0xFFE3EEEB),
                      borderRadius: BorderRadius.circular(14),
                    ),
                    child: const Column(
                      mainAxisAlignment: MainAxisAlignment.center,
                      children: [
                        Icon(Icons.map, size: 36, color: kPrimary),
                        SizedBox(height: 6),
                        Text('Mapa del lugar (Google Maps)',
                            style: TextStyle(color: Colors.black54)),
                      ],
                    ),
                  ),
                  const SizedBox(height: 24),
                  SizedBox(
                    width: double.infinity,
                    height: 50,
                    child: FilledButton.icon(
                      style: FilledButton.styleFrom(
                        backgroundColor: kPrimary,
                        shape: RoundedRectangleBorder(
                            borderRadius: BorderRadius.circular(12)),
                      ),
                      onPressed: () {
                        ScaffoldMessenger.of(context).showSnackBar(
                          SnackBar(
                              content:
                                  Text('${d.nombre} agregado a Mi viaje')),
                        );
                      },
                      icon: const Icon(Icons.add_location_alt_outlined),
                      label: const Text('Agregar a Mi viaje'),
                    ),
                  ),
                ],
              ),
            ),
          ),
        ],
      ),
    );
  }
}

class _InfoFila extends StatelessWidget {
  final IconData icono;
  final String titulo;
  final String valor;
  const _InfoFila(
      {required this.icono, required this.titulo, required this.valor});

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.only(bottom: 10),
      child: Row(
        children: [
          Icon(icono, color: kPrimary),
          const SizedBox(width: 12),
          Text('$titulo: ',
              style: const TextStyle(fontWeight: FontWeight.w600)),
          Expanded(child: Text(valor)),
        ],
      ),
    );
  }
}
