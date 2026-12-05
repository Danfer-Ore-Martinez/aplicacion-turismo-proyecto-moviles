
import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../core/app_colors.dart';
import '../core/app_dark_colors.dart';
import '../core/text_styles.dart';
import '../core/theme_provider.dart';
import '../core/session_provider.dart';
import '../models/destination_model.dart';
import '../services/api_service.dart';
import '../components/destination_card.dart';

/// Pantalla de destinos favoritos del usuario.
class FavoritesScreen extends StatefulWidget {
  const FavoritesScreen({super.key});

  @override
  State<FavoritesScreen> createState() => _FavoritesScreenState();
}

class _FavoritesScreenState extends State<FavoritesScreen> {
  List<Destination> _favoritos = [];
  bool _isLoading = true;
  bool _isError = false;
  bool _isDeleting = false;

  @override
  void initState() {
    super.initState();
    _cargarFavoritos();
  }

  /// Carga los destinos favoritos desde la API.
  Future<void> _cargarFavoritos() async {
    final usuario = context.read<SessionProvider>().usuario;

    if (usuario == null) {
      setState(() {
        _isLoading = false;
        _isError = true;
      });
      return;
    }

    setState(() {
      _isLoading = true;
      _isError = false;
    });

    try {
      final favoritos = await ApiService.obtenerFavoritos(
        usuario.idUsuario,
      );

      if (!mounted) return;

      setState(() {
        _favoritos = favoritos;
      });
    } catch (e) {
      if (!mounted) return;

      setState(() {
        _isError = true;
      });
    } finally {
      if (mounted) {
        setState(() {
          _isLoading = false;
        });
      }
    }
  }

  /// Elimina un destino de los favoritos del usuario.
  Future<void> _eliminarFavorito(Destination destino) async {
    final usuario = context.read<SessionProvider>().usuario;

    if (usuario == null || _isDeleting) return;

    setState(() => _isDeleting = true);

    try {
      await ApiService.eliminarFavorito(
        usuario.idUsuario,
        destino.idDestino,
      );

      if (!mounted) return;

      setState(() {
        _favoritos.removeWhere(
          (item) => item.idDestino == destino.idDestino,
        );
      });

      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text('Destino eliminado de favoritos'),
        ),
      );
    } catch (e) {
      if (!mounted) return;

      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text('No se pudo eliminar el favorito'),
        ),
      );
    } finally {
      if (mounted) {
        setState(() => _isDeleting = false);
      }
    }
  }

  @override
  Widget build(BuildContext context) {
    final themeProvider = context.watch<ThemeProvider>();
    final isDark = themeProvider.isDarkMode;

    return Scaffold(
      backgroundColor: isDark
          ? AppDarkColors.background
          : AppColors.background,
      appBar: AppBar(
        backgroundColor: isDark
            ? AppDarkColors.surface
            : AppColors.primary,
        foregroundColor: isDark
            ? AppDarkColors.textPrimary
            : AppColors.surface,
        elevation: 0,
        title: Text(
          'Mis destinos favoritos',
          style: isDark
              ? AppTextStyles.appBarTitle.copyWith(
                  color: AppDarkColors.textPrimary,
                )
              : AppTextStyles.appBarTitle,
        ),
      ),
      body: _buildContent(isDark),
    );
  }

  /// Construye el contenido segun el estado de la consulta.
  Widget _buildContent(bool isDark) {
    final textColor = isDark
        ? AppDarkColors.textPrimary
        : AppColors.textPrimary;

    final secondaryColor = isDark
        ? AppDarkColors.textSecondary
        : AppColors.textPrimary.withValues(alpha: 0.6);

    // Indicador de carga
    if (_isLoading) {
      return const Center(
        child: CircularProgressIndicator(
          color: AppColors.primary,
        ),
      );
    }

    // Error de conexion
    if (_isError) {
      return Center(
        child: Padding(
          padding: const EdgeInsets.all(24),
          child: Column(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              Icon(
                Icons.error_outline,
                size: 64,
                color: secondaryColor,
              ),
              const SizedBox(height: 16),
              Text(
                'No se pudieron cargar los favoritos',
                style: AppTextStyles.titleCard.copyWith(
                  color: textColor,
                ),
                textAlign: TextAlign.center,
              ),
              const SizedBox(height: 16),
              TextButton(
                onPressed: _cargarFavoritos,
                child: const Text('Reintentar'),
              ),
            ],
          ),
        ),
      );
    }

    // Lista de favoritos vacia
    if (_favoritos.isEmpty) {
      return Center(
        child: Padding(
          padding: const EdgeInsets.all(24),
          child: Column(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              Icon(
                Icons.favorite_border,
                size: 80,
                color: isDark
                    ? AppDarkColors.secondary
                    : AppColors.primary,
              ),
              const SizedBox(height: 24),
              Text(
                'No tienes destinos favoritos',
                style: AppTextStyles.titleCard.copyWith(
                  color: textColor,
                ),
                textAlign: TextAlign.center,
              ),
              const SizedBox(height: 8),
              Text(
                'Explora los destinos turísticos de Ica '
                'y guarda tus lugares favoritos.',
                style: AppTextStyles.secondaryText.copyWith(
                  color: secondaryColor,
                ),
                textAlign: TextAlign.center,
              ),
            ],
          ),
        ),
      );
    }

    // Lista de destinos favoritos
    return ListView.builder(
      padding: const EdgeInsets.symmetric(vertical: 16),
      itemCount: _favoritos.length,
      itemBuilder: (context, index) {
        final destino = _favoritos[index];

        return Column(
          children: [
            DestinationCard(destination: destino),
            Padding(
              padding: const EdgeInsets.symmetric(horizontal: 16),
              child: Align(
                alignment: Alignment.centerRight,
                child: TextButton.icon(
                  onPressed: _isDeleting
                      ? null
                      : () => _eliminarFavorito(destino),
                  icon: const Icon(
                    Icons.favorite,
                    color: Colors.red,
                  ),
                  label: const Text(
                    'Quitar de favoritos',
                    style: TextStyle(color: Colors.red),
                  ),
                ),
              ),
            ),
            const SizedBox(height: 8),
          ],
        );
      },
    );
  }
}
