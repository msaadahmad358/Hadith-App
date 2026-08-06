import 'dart:async';
import 'package:flutter/material.dart';

import 'home_screen .dart';
import 'main.dart' show AppColors;

/// ================== Splash Screen ==================
/// Screen 1 of 5:
/// 1. Splash Screen        ✅ (yeh)
/// 2. Home Screen (banner + search + 22 cards)
/// 3. Hadith List / Chapter Screen
/// 4. Hadith Detail Screen (bookmark/copy/share)
/// 5. Search Screen + Bookmark Screen
class SplashScreen extends StatefulWidget {
  const SplashScreen({super.key});

  @override
  State<SplashScreen> createState() => _SplashScreenState();
}

class _SplashScreenState extends State<SplashScreen>
    with SingleTickerProviderStateMixin {
  late final AnimationController _controller;
  late final Animation<double> _fadeAnim;
  late final Animation<double> _scaleAnim;
  Timer? _navTimer;

  // Islamic-themed banner image fetched from the web — koi local asset use nahi kiya
  static const String _bannerImageUrl =
      'https://umrahtransit.com/_next/image?url=%2Fimages%2Fhubs%2Fmadinah_guide_hero.png&w=1920&q=75';

  @override
  void initState() {
    super.initState();

    _controller = AnimationController(
      vsync: this,
      duration: const Duration(seconds: 12),
    );

    _fadeAnim = CurvedAnimation(parent: _controller, curve: Curves.easeIn);
    _scaleAnim = Tween<double>(begin: 0.85, end: 1.0).animate(
      CurvedAnimation(parent: _controller, curve: Curves.easeOutBack),
    );

    // Animation ko pehle frame render hone ke baad start karo —
    // DevicePreview ke overlay ke saath layout-mutation clash se bachne ke liye
    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (mounted) _controller.forward();
    });

    // 18 second baad Home Screen par navigate
    _navTimer = Timer(const Duration(seconds: 18), _goToHome);
  }

  void _goToHome() {
    if (!mounted) return;

    // Navigation ko frame ke end tak defer karo.
    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (!mounted) return;
      // Plain MaterialPageRoute use kar rahe hain — custom
      // PageRouteBuilder + FadeTransition DevicePreview ke internal
      // LayoutBuilder ke saath "_RenderLayoutBuilder was mutated" error
      // deta hai. MaterialPageRoute ka default transition safe hai.
      Navigator.pushReplacement(
        context,
        MaterialPageRoute(builder: (_) => const HomeScreen()),
      );
    });
  }

  @override
  void dispose() {
    _navTimer?.cancel();
    _controller.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final size = MediaQuery.of(context).size;

    return Scaffold(
      body: Container(
        width: double.infinity,
        height: double.infinity,
        decoration: const BoxDecoration(
          gradient: LinearGradient(
            begin: Alignment.topCenter,
            end: Alignment.bottomCenter,
            colors: [AppColors.primaryDark, AppColors.primary],
          ),
        ),
        child: SafeArea(
          child: FadeTransition(
            opacity: _fadeAnim,
            child: ScaleTransition(
              scale: _scaleAnim,
              child: Column(
                children: [
                  const Spacer(flex: 2),

                  // ===== Banner image fetched from URL (network, not asset) =====
                  ClipOval(
                    child: Container(
                      width: size.width * 0.42,
                      height: size.width * 0.42,
                      decoration: BoxDecoration(
                        color: Colors.white.withOpacity(0.08),
                        border: Border.all(
                          color: AppColors.gold.withOpacity(0.7),
                          width: 2.5,
                        ),
                      ),
                      child: Image.network(
                        _bannerImageUrl,
                        fit: BoxFit.cover,
                        loadingBuilder: (context, child, progress) {
                          if (progress == null) return child;
                          return const Center(
                            child: SizedBox(
                              width: 28,
                              height: 28,
                              child: CircularProgressIndicator(
                                strokeWidth: 2,
                                color: AppColors.gold,
                              ),
                            ),
                          );
                        },
                        // URL fail ho to fallback icon dikha do, app crash nahi hoga
                        errorBuilder: (context, error, stackTrace) {
                          return const Icon(
                            Icons.mosque_rounded,
                            size: 60,
                            color: AppColors.gold,
                          );
                        },
                      ),
                    ),
                  ),

                  const SizedBox(height: 28),

                  // ===== App name =====
                  const Text(
                    'Hadith Sharif',
                    style: TextStyle(
                      color: Colors.white,
                      fontSize: 30,
                      fontWeight: FontWeight.bold,
                      letterSpacing: 0.5,
                    ),
                  ),

                  const SizedBox(height: 8),

                  Text(
                    'Sayings of the Prophet ﷺ',
                    style: TextStyle(
                      color: Colors.white.withOpacity(0.85),
                      fontSize: 14,
                      fontStyle: FontStyle.italic,
                    ),
                  ),

                  const Spacer(flex: 3),

                  // ===== Loading indicator =====
                  const SizedBox(
                    width: 22,
                    height: 22,
                    child: CircularProgressIndicator(
                      strokeWidth: 2.2,
                      valueColor: AlwaysStoppedAnimation<Color>(
                        AppColors.gold,
                      ),
                    ),
                  ),

                  const SizedBox(height: 40),
                ],
              ),
            ),
          ),
        ),
      ),
    );
  }
}