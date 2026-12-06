import 'package:flutter/material.dart';

import '../core/app_colors.dart';
import '../core/app_dark_colors.dart';
import '../core/text_styles.dart';
import '../data/rutas_data.dart';
import '../models/destination_model.dart';
import '../models/itinerario_model.dart';
import '../models/ruta_model.dart';
import '../services/api_service.dart';
import '../services/itinerario_local_service.dart';

/// Módulo Viajes: rutas sugeridas que el usuario puede copiar a Mi viaje.
class ViajesScreen extends StatefulWidget {
  const ViajesScreen({super.key});

  @override
  State<ViajesScreen> createState() => _ViajesScreenState();
}

class _ViajesScreenState extends State<ViajesScreen> {
  final ItinerarioLocalService _service = ItinerarioLocalService();
  Map<int, Destination> _destinos = {};
  bool _isLoading = true;

  @override
  void initState() {
    super.initState();
    _cargarDestinos();
  }

  // Los precios y nombres salen de la API (o del respaldo de ApiService),
  // igual que en Destinos y Mi viaje.
  Future<void> _cargarDestinos() async {
    final lista = await ApiService.getDestinos();
    if (!mounted) return;
    setState(() {
      _destinos = {for (final d in lista) d.idDestino: d};
      _isLoading = false;
    });
  }

  List<ParadaRuta> _paradas(RutaSugerida ruta) =>
      ruta.paradas.where((p) => _destinos.containsKey(p.idDestino)).toList();

  double _costo(RutaSugerida ruta) => _paradas(ruta).fold<double>(
    0,
    (total, p) => total + _destinos[p.idDestino]!.precioEntrada,
  );

  void _aviso(String mensaje) {
    ScaffoldMessenger.of(
      context,
    ).showSnackBar(SnackBar(content: Text(mensaje)));
  }

  // ---------- Copiar ruta a Mi viaje ----------

  Future<void> _usarRuta(RutaSugerida ruta) async {
    final paradas = _paradas(ruta);
    if (paradas.isEmpty) {
      _aviso('Los destinos de esta ruta no están disponibles');
      return;
    }

    final hoy = DateTime.now();
    final elegida = await showDatePicker(
      context: context,
      initialDate: DateTime(hoy.year, hoy.month, hoy.day),
      firstDate: DateTime(2020),
      lastDate: DateTime(2100),
      helpText: 'Fecha de inicio del viaje',
    );
    if (elegida == null || !mounted) return;

    final inicio = DateTime(elegida.year, elegida.month, elegida.day);
    final base = DateTime.now().microsecondsSinceEpoch;

    final detalles = <DetalleViaje>[];
    for (var i = 0; i < paradas.length; i++) {
      final p = paradas[i];
      final destino = _destinos[p.idDestino]!;
      detalles.add(
        DetalleViaje(
          id: '${base}_$i',
          idDestino: destino.idDestino,
          nombreDestino: destino.nombre,
          actividad: p.nota ?? destino.actividad,
          precioEntrada: destino.precioEntrada,
          fechaVisita: DateTime(
            inicio.year,
            inicio.month,
            inicio.day + p.dia - 1,
          ),
          horaVisita: p.hora,
        ),
      );
    }

    final itinerario = Itinerario(
      id: base.toString(),
      nombre: ruta.titulo,
      fechaInicio: inicio,
      fechaFin: DateTime(inicio.year, inicio.month, inicio.day + ruta.dias - 1),
      detalles: detalles,
    );

    try {
      final actuales = await _service.cargar();
      await _service.guardar([...actuales, itinerario]);
    } catch (e) {
      if (mounted) _aviso('No se pudo guardar la ruta en Mi viaje');
      return;
    }
    if (!mounted) return;

    Navigator.of(context).pop(); // cierra el detalle de la ruta
    _aviso('Ruta agregada a Mi viaje. Puedes ajustar fechas y presupuesto.');
  }

  // ---------- Build ----------

  @override
  Widget build(BuildContext context) {
    final isDark = Theme.of(context).brightness == Brightness.dark;
    final textPrimary = isDark
        ? AppDarkColors.textPrimary
        : AppColors.textPrimary;
    final secundario = isDark
        ? AppDarkColors.textSecondary
        : textPrimary.withValues(alpha: 0.6);

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Padding(
          padding: const EdgeInsets.fromLTRB(16, 16, 16, 4),
          child: Text(
            'Viajes',
            style: AppTextStyles.titleSection.copyWith(color: textPrimary),
          ),
        ),
        Padding(
          padding: const EdgeInsets.fromLTRB(16, 0, 16, 8),
          child: Text(
            'Rutas sugeridas para recorrer Ica. Costos y horarios referenciales.',
            style: AppTextStyles.secondaryText.copyWith(color: secundario),
          ),
        ),
        Expanded(
          child: _isLoading
              ? const Center(
                  child: CircularProgressIndicator(color: AppColors.primary),
                )
              : ListView.builder(
                  padding: const EdgeInsets.only(top: 4, bottom: 16),
                  itemCount: rutasSugeridas.length,
                  itemBuilder: (context, index) => _buildRutaCard(
                    rutasSugeridas[index],
                    isDark: isDark,
                    textPrimary: textPrimary,
                    secundario: secundario,
                  ),
                ),
        ),
      ],
    );
  }

  Widget _chip(String texto, {bool destacado = false}) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 4),
      decoration: BoxDecoration(
        color: AppColors.primary.withValues(alpha: destacado ? 0.18 : 0.1),
        borderRadius: BorderRadius.circular(20),
      ),
      child: Text(
        texto,
        style: AppTextStyles.secondaryText.copyWith(
          color: AppColors.primary,
          fontSize: 12,
          fontWeight: FontWeight.w600,
        ),
      ),
    );
  }

  String? _textoCosto(RutaSugerida ruta) {
    final costo = _costo(ruta);
    if (costo <= 0) return null;
    return 'Entradas aprox.: S/ ${costo.toStringAsFixed(2)} por persona';
  }

  Widget _buildRutaCard(
    RutaSugerida ruta, {
    required bool isDark,
    required Color textPrimary,
    required Color secundario,
  }) {
    final surface = isDark ? AppDarkColors.surface : AppColors.surface;
    final lugares = _paradas(ruta)
        .map((p) => _destinos[p.idDestino]!.nombre)
        .toSet()
        .join(' + ');

    return Container(
      margin: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
      decoration: BoxDecoration(
        color: surface,
        borderRadius: BorderRadius.circular(16),
        boxShadow: [
          BoxShadow(
            color: (isDark ? AppDarkColors.shadow : Colors.black).withValues(
              alpha: 0.08,
            ),
            blurRadius: 8,
            offset: const Offset(0, 3),
          ),
        ],
      ),
      child: Material(
        color: Colors.transparent,
        borderRadius: BorderRadius.circular(16),
        child: InkWell(
          borderRadius: BorderRadius.circular(16),
          onTap: () => _abrirDetalle(ruta),
          child: Padding(
            padding: const EdgeInsets.all(16),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  ruta.titulo,
                  style: AppTextStyles.titleCard.copyWith(color: textPrimary),
                ),
                const SizedBox(height: 4),
                Text(
                  lugares,
                  style: AppTextStyles.secondaryText.copyWith(
                    color: secundario,
                  ),
                ),
                const SizedBox(height: 10),
                Wrap(
                  spacing: 8,
                  runSpacing: 6,
                  children: [
                    _chip(ruta.duracion, destacado: true),
                    for (final e in ruta.etiquetas) _chip(e),
                  ],
                ),
                const SizedBox(height: 10),
                Row(
                  children: [
                    if (_textoCosto(ruta) != null) ...[
                      const Icon(
                        Icons.payments_outlined,
                        size: 18,
                        color: AppColors.primary,
                      ),
                      const SizedBox(width: 6),
                    ],
                    Expanded(
                      child: Text(
                        _textoCosto(ruta) ?? '',
                        style: AppTextStyles.bodyText.copyWith(
                          color: textPrimary,
                          fontWeight: FontWeight.w600,
                        ),
                      ),
                    ),
                    Icon(Icons.chevron_right, color: secundario),
                  ],
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }

  // ---------- Detalle de la ruta ----------

  void _abrirDetalle(RutaSugerida ruta) {
    final isDark = Theme.of(context).brightness == Brightness.dark;
    showModalBottomSheet<void>(
      context: context,
      isScrollControlled: true,
      backgroundColor: isDark ? AppDarkColors.surface : AppColors.surface,
      shape: const RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(top: Radius.circular(20)),
      ),
      builder: (_) => FractionallySizedBox(
        heightFactor: 0.85,
        child: _buildDetalle(ruta, isDark),
      ),
    );
  }

  Widget _buildDetalle(RutaSugerida ruta, bool isDark) {
    final textPrimary = isDark
        ? AppDarkColors.textPrimary
        : AppColors.textPrimary;
    final secundario = isDark
        ? AppDarkColors.textSecondary
        : textPrimary.withValues(alpha: 0.6);

    final paradas = _paradas(ruta);
    final secciones = <Widget>[];
    for (var dia = 1; dia <= ruta.dias; dia++) {
      final delDia = paradas.where((p) => p.dia == dia).toList()
        ..sort((a, b) => a.hora.compareTo(b.hora));
      if (delDia.isEmpty) continue;

      if (ruta.dias > 1) {
        secciones.add(
          Padding(
            padding: const EdgeInsets.only(top: 12, bottom: 4),
            child: Text(
              'Día $dia',
              style: AppTextStyles.titleCard.copyWith(
                color: AppColors.primary,
                fontSize: 15,
              ),
            ),
          ),
        );
      }
      for (final p in delDia) {
        final destino = _destinos[p.idDestino]!;
        secciones.add(
          Padding(
            padding: const EdgeInsets.symmetric(vertical: 6),
            child: Row(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                SizedBox(
                  width: 52,
                  child: Text(
                    p.hora,
                    style: AppTextStyles.bodyText.copyWith(
                      color: AppColors.primary,
                      fontWeight: FontWeight.w700,
                    ),
                  ),
                ),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        destino.nombre,
                        style: AppTextStyles.bodyText.copyWith(
                          color: textPrimary,
                        ),
                      ),
                      if ((p.nota ?? destino.actividad ?? '').isNotEmpty)
                        Text(
                          p.nota ?? destino.actividad!,
                          style: AppTextStyles.secondaryText.copyWith(
                            color: secundario,
                          ),
                        ),
                      if (destino.precioEntrada > 0)
                        Text(
                          'Entrada: S/ ${destino.precioEntrada.toStringAsFixed(2)}',
                          style: AppTextStyles.secondaryText.copyWith(
                            color: secundario,
                          ),
                        ),
                    ],
                  ),
                ),
              ],
            ),
          ),
        );
      }
    }

    return Column(
      children: [
        Expanded(
          child: ListView(
            padding: const EdgeInsets.fromLTRB(20, 20, 20, 8),
            children: [
              Text(
                ruta.titulo,
                style: AppTextStyles.titleSection.copyWith(color: textPrimary),
              ),
              const SizedBox(height: 4),
              Text(
                ruta.descripcion,
                style: AppTextStyles.secondaryText.copyWith(color: secundario),
              ),
              const SizedBox(height: 10),
              Wrap(
                spacing: 8,
                runSpacing: 6,
                children: [
                  _chip(ruta.duracion, destacado: true),
                  for (final e in ruta.etiquetas) _chip(e),
                ],
              ),
              if (_textoCosto(ruta) != null) ...[
                const SizedBox(height: 12),
                Text(
                  _textoCosto(ruta)!,
                  style: AppTextStyles.bodyText.copyWith(
                    color: textPrimary,
                    fontWeight: FontWeight.w600,
                  ),
                ),
              ],
              const SizedBox(height: 16),
              Text(
                'Orden sugerido del recorrido',
                style: AppTextStyles.titleCard.copyWith(color: textPrimary),
              ),
              ...secciones,
              if (ruta.consejos.isNotEmpty) ...[
                const SizedBox(height: 16),
                Text(
                  'Consejos',
                  style: AppTextStyles.titleCard.copyWith(color: textPrimary),
                ),
                const SizedBox(height: 4),
                for (final c in ruta.consejos)
                  Padding(
                    padding: const EdgeInsets.symmetric(vertical: 3),
                    child: Row(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        const Icon(
                          Icons.tips_and_updates_outlined,
                          size: 16,
                          color: AppColors.primary,
                        ),
                        const SizedBox(width: 8),
                        Expanded(
                          child: Text(
                            c,
                            style: AppTextStyles.secondaryText.copyWith(
                              color: secundario,
                            ),
                          ),
                        ),
                      ],
                    ),
                  ),
              ],
            ],
          ),
        ),
        SafeArea(
          top: false,
          child: Padding(
            padding: const EdgeInsets.fromLTRB(20, 8, 20, 12),
            child: SizedBox(
              width: double.infinity,
              height: 48,
              child: ElevatedButton.icon(
                onPressed: () => _usarRuta(ruta),
                icon: const Icon(Icons.add_road, size: 20),
                label: Text(
                  'Usar esta ruta en Mi viaje',
                  style: AppTextStyles.titleCard.copyWith(
                    color: AppColors.surface,
                  ),
                ),
                style: ElevatedButton.styleFrom(
                  backgroundColor: AppColors.primary,
                  foregroundColor: AppColors.surface,
                  elevation: 2,
                  shape: RoundedRectangleBorder(
                    borderRadius: BorderRadius.circular(12),
                  ),
                ),
              ),
            ),
          ),
        ),
      ],
    );
  }
}
