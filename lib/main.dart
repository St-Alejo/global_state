import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'controller/auth_controller.dart';
import 'controller/product_controller.dart';
import 'controller/settings_controller.dart';
import 'i18n/translations.dart';
import 'views/login_page.dart';
import 'views/sales_page.dart';
import 'views/inventory_page.dart';

void main() {
  runApp(const FarmaPosApp());
}

class FarmaPosApp extends StatelessWidget {
  const FarmaPosApp({super.key});

  @override
  Widget build(BuildContext context) {
    final settings = Get.put(SettingsController());

    return Obx(() => GetMaterialApp(
      title: 'FarmaPos',
      debugShowCheckedModeBanner: false,

      translations: AppTranslations(),
      locale: Locale(
        settings.locale.value.split('_')[0],
        settings.locale.value.split('_')[1],
      ),
      fallbackLocale: const Locale('es', 'CO'),

      themeMode: settings.themeMode.value,
      theme: _lightTheme(),
      darkTheme: _darkTheme(),

      initialBinding: BindingsBuilder(() {
        Get.put(AuthController());
        Get.put(ProductController());
      }),

      initialRoute: '/login',
      getPages: [
        GetPage(name: '/login',     page: () => LoginPage()),
        GetPage(name: '/sales',     page: () => const SalesPage()),
        GetPage(name: '/inventory', page: () => const InventoryPage()),
      ],
    ));
  }

  ThemeData _lightTheme() => ThemeData(
    brightness: Brightness.light,
    colorScheme: ColorScheme.fromSeed(
      seedColor: const Color(0xFF1A237E),
      brightness: Brightness.light,
    ),
    useMaterial3: true,
    scaffoldBackgroundColor: const Color(0xFFF3F4F8),
    cardColor: Colors.white,
    appBarTheme: const AppBarTheme(
      backgroundColor: Color(0xFF1A237E),
      foregroundColor: Colors.white,
      elevation: 0,
    ),
  );

  ThemeData _darkTheme() => ThemeData(
    brightness: Brightness.dark,
    colorScheme: ColorScheme.fromSeed(
      seedColor: const Color(0xFF7986CB),
      brightness: Brightness.dark,
    ),
    useMaterial3: true,
    scaffoldBackgroundColor: const Color(0xFF0F1117),
    cardColor: const Color(0xFF1E2130),
    appBarTheme: const AppBarTheme(
      backgroundColor: Color(0xFF151929),
      foregroundColor: Colors.white,
      elevation: 0,
    ),
  );
}
