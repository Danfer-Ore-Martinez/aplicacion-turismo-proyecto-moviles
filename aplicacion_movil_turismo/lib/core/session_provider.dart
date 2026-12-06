
import 'package:flutter/foundation.dart';

import '../models/usuario_model.dart';

/// Gestiona la sesión del usuario dentro de la aplicación.
class SessionProvider extends ChangeNotifier {
  Usuario? _usuario;

  // Datos del usuario actual
  Usuario? get usuario => _usuario;

  // Indica si existe una sesión activa
  bool get isLoggedIn => _usuario != null;

  /// Guarda los datos del usuario al iniciar sesión.
  void iniciarSesion(Usuario usuario) {
    _usuario = usuario;
    notifyListeners();
  }

  /// Elimina los datos del usuario al cerrar sesión.
  void cerrarSesion() {
    _usuario = null;
    notifyListeners();
  }
}
