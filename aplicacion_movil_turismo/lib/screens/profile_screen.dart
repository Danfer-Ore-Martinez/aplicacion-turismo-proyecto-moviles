
import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../core/app_colors.dart';
import '../core/app_dark_colors.dart';
import '../core/text_styles.dart';
import '../core/theme_provider.dart';
import '../core/session_provider.dart';
import 'login_screen.dart';
import 'favorites_screen.dart';

/// Pantalla de perfil del usuario.
/// Muestra los datos de la cuenta y las opciones disponibles.
class ProfileScreen extends StatelessWidget {
  const ProfileScreen({super.key});

  /// Cierra la sesión y regresa a la pantalla de login.
  void _cerrarSesion(BuildContext context) {
    context.read<SessionProvider>().cerrarSesion();

    Navigator.of(context).pushAndRemoveUntil(
      MaterialPageRoute(
        builder: (_) => const LoginScreen(),
      ),
      (route) => false,
    );
  }

  /// Construye las opciones del perfil.
  Widget _buildOption({
    required String title,
    required IconData icon,
    required Color color,
    required bool isDark,
    required VoidCallback onTap,
    bool showArrow = true,
  }) {
    return Card(
      color: isDark
          ? AppDarkColors.surfaceVariant
          : AppColors.surface,
      elevation: 2,
      margin: EdgeInsets.zero,
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(16),
      ),
      child: ListTile(
        contentPadding: const EdgeInsets.symmetric(
          horizontal: 20,
          vertical: 8,
        ),
        leading: Icon(
          icon,
          color: color,
          size: 26,
        ),
        title: Text(
          title,
          style: AppTextStyles.bodyText.copyWith(
            color: color,
            fontWeight: FontWeight.w600,
          ),
        ),
        trailing: showArrow
            ? Icon(
                Icons.chevron_right,
                color: color,
              )
            : null,
        onTap: onTap,
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(16),
        ),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final themeProvider = context.watch<ThemeProvider>();
    final sessionProvider = context.watch<SessionProvider>();
    final isDark = themeProvider.isDarkMode;
    final usuario = sessionProvider.usuario;

    final textColor = isDark
        ? AppDarkColors.textPrimary
        : AppColors.textPrimary;

    final primaryColor = isDark
        ? AppDarkColors.secondary
        : AppColors.primary;

    if (usuario == null) {
      return const Center(
        child: Text('No hay una sesión activa'),
      );
    }

    return SingleChildScrollView(
      padding: const EdgeInsets.all(24),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          // Titulo de la pantalla
          Text(
            'Mi perfil',
            style: AppTextStyles.titleMain.copyWith(
              color: textColor,
              fontSize: 26,
            ),
          ),
          const SizedBox(height: 24),

          // Tarjeta de informacion del usuario
          Container(
            width: double.infinity,
            padding: const EdgeInsets.all(24),
            decoration: BoxDecoration(
              color: isDark
                  ? AppDarkColors.surfaceVariant
                  : AppColors.surface,
              borderRadius: BorderRadius.circular(16),
              boxShadow: [
                BoxShadow(
                  color: Colors.black.withValues(alpha: 0.06),
                  blurRadius: 8,
                  offset: const Offset(0, 2),
                ),
              ],
            ),
            child: Column(
              children: [
                // Icono del usuario
                CircleAvatar(
                  radius: 42,
                  backgroundColor: AppColors.secondary,
                  child: const Icon(
                    Icons.person,
                    color: AppColors.surface,
                    size: 48,
                  ),
                ),
                const SizedBox(height: 16),

                // Nombre del usuario
                Text(
                  usuario.nombre,
                  style: AppTextStyles.titleCard.copyWith(
                    color: textColor,
                    fontSize: 20,
                  ),
                  textAlign: TextAlign.center,
                ),
                const SizedBox(height: 8),

                // Correo electronico
                Text(
                  usuario.correo,
                  style: AppTextStyles.secondaryText.copyWith(
                    color: isDark
                        ? AppDarkColors.textSecondary
                        : AppColors.textPrimary.withValues(alpha: 0.6),
                  ),
                  textAlign: TextAlign.center,
                ),
              ],
            ),
          ),
          const SizedBox(height: 24),

          // Opcion de destinos favoritos
          _buildOption(
            title: 'Mis destinos favoritos',
            icon: Icons.favorite_border,
            color: primaryColor,
            isDark: isDark,
            onTap: () {
              Navigator.of(context).push(
                MaterialPageRoute(
                  builder: (_) => const FavoritesScreen(),
                ),
              );
            },
          ),
          const SizedBox(height: 16),

          // Opcion de cerrar sesion
          _buildOption(
            title: 'Cerrar sesión',
            icon: Icons.logout,
            color: Colors.red,
            isDark: isDark,
            showArrow: false,
            onTap: () => _cerrarSesion(context),
          ),
        ],
      ),
    );
  }
}
