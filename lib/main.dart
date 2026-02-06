import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:get_storage/get_storage.dart';
import 'app/controllers/settings_controller.dart';
import 'app/controllers/chat_controller.dart';
import 'app/ui/pages/chat_page.dart';
import 'app/ui/pages/settings_page.dart';
import 'app/theme/app_colors.dart';

void main() async {
  WidgetsFlutterBinding.ensureInitialized();
  await GetStorage.init();
  runApp(const AnvixApp());
}

class AnvixApp extends StatelessWidget {
  const AnvixApp({super.key});

  @override
  Widget build(BuildContext context) {
    final settings = Get.put(SettingsController());
    Get.put(ChatController());

    return Obx(() {
      final mode = settings.themeMode.value;
      return GetMaterialApp(
        title: 'Anvix App',
        debugShowCheckedModeBanner: false,
        themeMode: mode == 'light'
            ? ThemeMode.light
            : mode == 'dark'
                ? ThemeMode.dark
                : ThemeMode.system,
        theme: ThemeData(
          brightness: Brightness.light,
          scaffoldBackgroundColor: AppColors.lightBackground,
          colorScheme: ColorScheme.fromSeed(seedColor: AppColors.lightAccent),
          useMaterial3: true,
          appBarTheme: const AppBarTheme(
            backgroundColor: AppColors.lightAppBar,
            elevation: 0,
            foregroundColor: AppColors.lightText,
          ),
        ),
        darkTheme: ThemeData(
          brightness: Brightness.dark,
          scaffoldBackgroundColor: AppColors.darkBackground,
          colorScheme: ColorScheme.fromSeed(seedColor: AppColors.darkAccent, brightness: Brightness.dark),
          useMaterial3: true,
          appBarTheme: const AppBarTheme(
            backgroundColor: AppColors.darkAppBar,
            elevation: 0,
            foregroundColor: AppColors.darkText,
          ),
        ),
        getPages: [
          GetPage(name: '/', page: () => const ChatPage()),
          GetPage(name: '/settings', page: () => const SettingsPage()),
        ],
        initialRoute: '/',
      );
    });
  }
}
