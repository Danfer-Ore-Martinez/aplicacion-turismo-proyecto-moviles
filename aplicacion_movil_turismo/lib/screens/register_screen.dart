
import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../core/app_colors.dart';
import '../core/app_dark_colors.dart';
import '../core/text_styles.dart';
import '../core/theme_provider.dart';
import '../services/api_service.dart';

/// Pantalla de registro de usuarios.
class RegisterScreen extends StatefulWidget {
  const RegisterScreen({super.key});

  @override
  State<RegisterScreen> createState() => _RegisterScreenState();
}

class _RegisterScreenState extends State<RegisterScreen> {
  final _formKey = GlobalKey<FormState>();
  final TextEditingController _nombreController = TextEditingController();
  final TextEditingController _correoController = TextEditingController();
  final TextEditingController _contrasenaController = TextEditingController();

  bool _ocultarContrasena = true;
  bool _isLoading = false;

  @override
  void dispose() {
    _nombreController.dispose();
    _correoController.dispose();
    _contrasenaController.dispose();
    super.dispose();
  }

  /// Registra al usuario mediante la API.
  Future<void> _onRegister() async {
    if (_isLoading || !_formKey.currentState!.validate()) return;

    setState(() => _isLoading = true);

    try {
      await ApiService.registrarUsuario(
        nombre: _nombreController.text.trim(),
        correo: _correoController.text.trim(),
        contrasena: _contrasenaController.text,
      );

      if (!mounted) return;

      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text('Cuenta registrada correctamente'),
        ),
      );

      Navigator.of(context).pop();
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
    TextInputType keyboardType = TextInputType.text,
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
          keyboardType: keyboardType,
          obscureText: isPassword && _ocultarContrasena,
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
        child: SingleChildScrollView(
          child: Center(
            child: ConstrainedBox(
              constraints: const BoxConstraints(maxWidth: 480),
              child: Padding(
                padding: const EdgeInsets.symmetric(horizontal: 24),
                child: Form(
                  key: _formKey,
                  child: Column(
                    children: [
                      const SizedBox(height: 40),

                      // Icono principal
                      const Icon(
                        Icons.person_add_alt_1,
                        color: AppColors.primary,
                        size: 80,
                      ),
                      const SizedBox(height: 16),

                      // Titulo de la pantalla
                      Text(
                        'Crear cuenta',
                        style: AppTextStyles.titleMain.copyWith(
                          fontSize: 26,
                          color: isDark
                              ? AppDarkColors.textPrimary
                              : AppColors.textPrimary,
                        ),
                      ),
                      const SizedBox(height: 8),
                      Text(
                        'Regístrate para comenzar a explorar Ica',
                        style: AppTextStyles.secondaryText.copyWith(
                          color: isDark
                              ? AppDarkColors.textSecondary
                              : AppColors.textPrimary
                                  .withValues(alpha: 0.6),
                        ),
                        textAlign: TextAlign.center,
                      ),
                      const SizedBox(height: 36),

                      // Campo de nombre
                      _buildField(
                        label: 'Nombre completo',
                        hint: 'Ingresa tu nombre',
                        icon: Icons.person_outline,
                        controller: _nombreController,
                        isDark: isDark,
                        validator: (value) {
                          if (value == null || value.trim().isEmpty) {
                            return 'Ingresa tu nombre';
                          }

                          if (value.trim().length > 100) {
                            return 'El nombre es demasiado largo';
                          }

                          return null;
                        },
                      ),
                      const SizedBox(height: 20),

                      // Campo de correo electronico
                      _buildField(
                        label: 'Correo electrónico',
                        hint: 'Ingresa tu correo',
                        icon: Icons.email_outlined,
                        controller: _correoController,
                        isDark: isDark,
                        keyboardType: TextInputType.emailAddress,
                        validator: (value) {
                          if (value == null || value.trim().isEmpty) {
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

                      // Campo de contrasena
                      _buildField(
                        label: 'Contraseña',
                        hint: 'Mínimo 6 caracteres',
                        icon: Icons.lock_outline,
                        controller: _contrasenaController,
                        isDark: isDark,
                        isPassword: true,
                        keyboardType: TextInputType.visiblePassword,
                        validator: (value) {
                          if (value == null || value.isEmpty) {
                            return 'Ingresa una contraseña';
                          }

                          if (value.length < 6) {
                            return 'Ingresa al menos 6 caracteres';
                          }

                          if (value.length > 72) {
                            return 'La contraseña es demasiado larga';
                          }

                          return null;
                        },
                      ),
                      const SizedBox(height: 28),

                      // Boton de registro
                      SizedBox(
                        width: double.infinity,
                        height: 50,
                        child: ElevatedButton(
                          onPressed: _isLoading ? null : _onRegister,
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
                                  'Registrarse',
                                  style: AppTextStyles.titleCard.copyWith(
                                    color: AppColors.surface,
                                    fontSize: 16,
                                  ),
                                ),
                        ),
                      ),
                      const SizedBox(height: 16),

                      // Regresar al inicio de sesion
                      Wrap(
                        alignment: WrapAlignment.center,
                        crossAxisAlignment: WrapCrossAlignment.center,
                        children: [
                          Text(
                            '¿Ya tienes una cuenta?',
                            style: AppTextStyles.secondaryText.copyWith(
                              color: isDark
                                  ? AppDarkColors.textSecondary
                                  : AppColors.textPrimary,
                            ),
                          ),
                          TextButton(
                            onPressed: _isLoading
                                ? null
                                : () => Navigator.of(context).pop(),
                            child: const Text(
                              'Inicia sesión',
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
            ),
          ),
        ),
      ),
    );
  }
}
