import 'package:flutter/foundation.dart';
import 'package:flutter/material.dart';
import 'package:device_preview/device_preview.dart';
import 'splash_screen.dart';
import 'package:google_fonts/google_fonts.dart';
void main() {
  GoogleFonts.config.allowRuntimeFetching = false;
  runApp(
    DevicePreview(
      enabled: true,
      // release build mein off ho jayega
      builder: (context) => const HadithApp(),
    ),
  );
}

/// ================== App Theme Colors ==================
/// Ek jaga pe sara color scheme — baad ki screens isi ko use karengi
class AppColors {
  static const Color primary = Color(0xFF0F6A5C);   // deep teal/green
  static const Color primaryDark = Color(0xFF0A4B41);
  static const Color gold = Color(0xFFC9A24B);       // Islamic gold accent
  static const Color background = Color(0xFFF7F5F0); // warm off-white
  static const Color card = Colors.white;
  static const Color textDark = Color(0xFF1E2B29);
  static const Color textLight = Color(0xFF6E7C79);
}

class HadithApp extends StatelessWidget {
  const HadithApp({super.key});

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      title: 'Hadith Sharif',
      debugShowCheckedModeBanner: false,
      useInheritedMediaQuery: true,       // DevicePreview ke liye zaroori
      locale: DevicePreview.locale(context),   // DevicePreview ke liye zaroori
      builder: DevicePreview.appBuilder,       // DevicePreview ke liye zaroori
      theme: ThemeData(
        primaryColor: AppColors.primary,
        scaffoldBackgroundColor: AppColors.background,
        fontFamily: 'Poppins', // agar font add na ki ho to yeh line hata dena
        colorScheme: ColorScheme.fromSeed(
          seedColor: AppColors.primary,
          primary: AppColors.primary,
          secondary: AppColors.gold,
        ),
      ),
      home: const SplashScreen(),
    );
  }
}