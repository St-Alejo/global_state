// lib/controllers/auth_controller.dart

import 'package:get/get.dart';

class AuthController extends GetxController {
  // Estado reactivo del usuario autenticado
  final Rx<String?> currentUser = Rx<String?>(null);

  bool get isLoggedIn => currentUser.value != null;

  /// Intenta iniciar sesión con usuario y contraseña.
  /// Credenciales de demo: admin / 1234
  bool login(String username, String password) {
    if (username.trim() == 'admin' && password.trim() == '1234') {
      currentUser.value = username.trim();
      return true;
    }
    return false;
  }

  void logout() {
    currentUser.value = null;
    Get.offAllNamed('/login');
  }
}
