
import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../core/app_colors.dart';
import '../core/app_dark_colors.dart';
import '../core/text_styles.dart';
import '../core/theme_provider.dart';
import '../core/session_provider.dart';
import '../services/api_service.dart';
import 'home_screen.dart';
import 'register_screen.dart';

/// Pantalla de inicio de sesión.
class LoginScreen extends StatefulWidget {
  const LoginScreen({super.key});

  @override
  State<LoginScreen> createState() => _LoginScreenState();
}

class _LoginScreenState extends State<LoginScreen> {
  final _formKey = GlobalKey<FormState>();
  final TextEditingController _correoController = TextEditingController();
  final TextEditingController _contrasenaController = TextEditingController();

  bool _ocultarContrasena = true;
  bool _isLoading = false;

  @override
  void dispose() {
    _correoController.dispose();
    _contrasenaController.dispose();
    super.dispose();
  }

  /// Valida las credenciales e inicia la sesión.
  Future<void> _onLogin() async {
    if (_isLoading || !_formKey.currentState!.validate()) return;

    setState(() => _isLoading = true);

    try {
      final usuario = await ApiService.iniciarSesion(
        correo: _correoController.text.trim(),
        contrasena: _contrasenaController.text,
      );

      if (!mounted) return;

      context.read<SessionProvider>().iniciarSesion(usuario);

      Navigator.of(context).pushReplacement(
        MaterialPageRoute(
          builder: (_) => HomeScreen(userName: usuario.nombre),
        ),
      );
    } catch (e) {
      if (!mounted) return;

      final mensaje = e is Exception &&
              e.toString().startsWith('Exception: ')
          ? e.toString().replaceFirst('Exception: ', '')
          : 'No se pudo conectar con el servidor';

      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text(mensaje)),
      );
    } finally {
      if (mounted) {
        setState(() => _isLoading = false);
      }
    }
  }

  /// Construye los campos del formulario.
  Widget _buildField({
    required String label,
    required String hint,
    required IconData icon,
    required TextEditingController controller,
    required bool isDark,
    required String? Function(String?) validator,
    bool isPassword = false,
  }) {
    final textColor = isDark
        ? AppDarkColors.textPrimary
        : AppColors.textPrimary;

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          label,
          style: AppTextStyles.bodyText.copyWith(
            color: textColor,
            fontWeight: FontWeight.w600,
          ),
        ),
        const SizedBox(height: 8),
        TextFormField(
          controller: controller,
          validator: validator,
          obscureText: isPassword && _ocultarContrasena,
          keyboardType: isPassword
              ? TextInputType.visiblePassword
              : TextInputType.emailAddress,
          autocorrect: false,
          enableSuggestions: !isPassword,
          style: AppTextStyles.bodyText.copyWith(
            color: textColor,
          ),
          decoration: InputDecoration(
            hintText: hint,
            hintStyle: AppTextStyles.secondaryText.copyWith(
              color: isDark
                  ? AppDarkColors.textSecondary
                  : AppColors.textPrimary.withValues(alpha: 0.4),
            ),
            prefixIcon: Icon(
              icon,
              color: isDark
                  ? AppDarkColors.secondary
                  : AppColors.primary,
            ),
            suffixIcon: isPassword
                ? IconButton(
                    icon: Icon(
                      _ocultarContrasena
                          ? Icons.visibility_off_outlined
                          : Icons.visibility_outlined,
                    ),
                    onPressed: () {
                      setState(() {
                        _ocultarContrasena = !_ocultarContrasena;
                      });
                    },
                  )
                : null,
            filled: true,
            fillColor: isDark
                ? AppDarkColors.surfaceVariant
                : AppColors.surface,
            contentPadding: const EdgeInsets.symmetric(
              horizontal: 16,
              vertical: 16,
            ),
            border: OutlineInputBorder(
              borderRadius: BorderRadius.circular(12),
            ),
            enabledBorder: OutlineInputBorder(
              borderRadius: BorderRadius.circular(12),
              borderSide: BorderSide(
                color: isDark
                    ? AppDarkColors.border
                    : AppColors.secondary.withValues(alpha: 0.3),
              ),
            ),
            focusedBorder: OutlineInputBorder(
              borderRadius: BorderRadius.circular(12),
              borderSide: const BorderSide(
                color: AppColors.primary,
                width: 2,
              ),
            ),
          ),
          onFieldSubmitted: isPassword ? (_) => _onLogin() : null,
        ),
      ],
    );
  }

  @override
  Widget build(BuildContext context) {
    final themeProvider = context.watch<ThemeProvider>();
    final isDark = themeProvider.isDarkMode;

    return Scaffold(
      backgroundColor: isDark
          ? AppDarkColors.background
          : AppColors.background,
      body: SafeArea(
        child: Center(
          child: ConstrainedBox(
            constraints: const BoxConstraints(maxWidth: 480),
            child: Form(
              key: _formKey,
              child: CustomScrollView(
                slivers: [
                  // Contenido del formulario
                  SliverToBoxAdapter(
                    child: Padding(
                      padding: const EdgeInsets.symmetric(
                        horizontal: 24,
                      ),
                      child: Column(
                        children: [
                          const SizedBox(height: 40),

                          // Logo principal
                          const Icon(
                            Icons.location_on,
                            color: AppColors.primary,
                            size: 80,
                          ),
                          const SizedBox(height: 16),

                          // Título de la aplicación
                          Text(
                            'Aplicación Turística de Ica',
                            style: AppTextStyles.titleMain.copyWith(
                              fontSize: 26,
                              color: isDark
                                  ? AppDarkColors.textPrimary
                                  : AppColors.textPrimary,
                            ),
                            textAlign: TextAlign.center,
                          ),
                          const SizedBox(height: 8),
                          Text(
                            'Bienvenido, inicia sesión para continuar',
                            style: AppTextStyles.secondaryText.copyWith(
                              color: isDark
                                  ? AppDarkColors.textSecondary
                                  : AppColors.textPrimary
                                      .withValues(alpha: 0.6),
                            ),
                            textAlign: TextAlign.center,
                          ),
                          const SizedBox(height: 36),

                          // Campo de correo electrónico
                          _buildField(
                            label: 'Correo electrónico',
                            hint: 'Ingresa tu correo',
                            icon: Icons.email_outlined,
                            controller: _correoController,
                            isDark: isDark,
                            validator: (value) {
                              if (value == null ||
                                  value.trim().isEmpty) {
                                return 'Ingresa tu correo electrónico';
                              }

                              if (!RegExp(r'^[^@\s]+@[^@\s]+\.[^@\s]+$')
                                  .hasMatch(value.trim())) {
                                return 'Ingresa un correo válido';
                              }

                              return null;
                            },
                          ),
                          const SizedBox(height: 20),

                          // Campo de contraseña
                          _buildField(
                            label: 'Contraseña',
                            hint: 'Ingresa tu contraseña',
                            icon: Icons.lock_outline,
                            controller: _contrasenaController,
                            isDark: isDark,
                            isPassword: true,
                            validator: (value) {
                              if (value == null || value.isEmpty) {
                                return 'Ingresa tu contraseña';
                              }

                              return null;
                            },
                          ),
                          const SizedBox(height: 28),

                          // Botón de inicio de sesión
                          SizedBox(
                            width: double.infinity,
                            height: 50,
                            child: ElevatedButton(
                              onPressed: _isLoading ? null : _onLogin,
                              style: ElevatedButton.styleFrom(
                                backgroundColor: AppColors.primary,
                                foregroundColor: AppColors.surface,
                                elevation: 4,
                                shape: RoundedRectangleBorder(
                                  borderRadius: BorderRadius.circular(12),
                                ),
                              ),
                              child: _isLoading
                                  ? const SizedBox(
                                      width: 24,
                                      height: 24,
                                      child: CircularProgressIndicator(
                                        strokeWidth: 2,
                                        color: AppColors.surface,
                                      ),
                                    )
                                  : Text(
                                      'Iniciar sesión',
                                      style: AppTextStyles.titleCard.copyWith(
                                        color: AppColors.surface,
                                        fontSize: 16,
                                      ),
                                    ),
                            ),
                          ),
                          const SizedBox(height: 16),

                          // Enlace de registro
                          Wrap(
                            alignment: WrapAlignment.center,
                            crossAxisAlignment: WrapCrossAlignment.center,
                            children: [
                              Text(
                                '¿No tienes una cuenta?',
                                style: AppTextStyles.secondaryText.copyWith(
                                  color: isDark
                                      ? AppDarkColors.textSecondary
                                      : AppColors.textPrimary,
                                ),
                              ),
                              TextButton(
                                onPressed: () {
                                  Navigator.of(context).push(
                                    MaterialPageRoute(
                                      builder: (_) =>
                                          const RegisterScreen(),
                                    ),
                                  );
                                },
                                child: const Text(
                                  'Regístrate',
                                  style: TextStyle(
                                    color: AppColors.primary,
                                    fontWeight: FontWeight.bold,
                                  ),
                                ),
                              ),
                            ],
                          ),
                          const SizedBox(height: 24),
                        ],
                      ),
                    ),
                  ),

                  // Imagen inferior que ocupa el espacio disponible
                  SliverFillRemaining(
                    hasScrollBody: false,
                    child: SizedBox(
                      width: double.infinity,
                      height: 180,
                      child: Image.asset(
                        'assets/images/huacachina_login.jpg',
                        fit: BoxFit.cover,
                      ),
                    ),
                  ),
                ],
              ),
            ),
          ),
        ),
      ),
    );
  }
}
