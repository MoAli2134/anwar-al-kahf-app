import 'package:flutter/material.dart';
import '../app.dart';
import 'home_screen.dart';

/// Splash: the FULL book cover (uncropped), then the main menu.
/// BoxFit.contain on the green background: every edge of the cover stays
/// visible on any screen size (v1.1.0 fix for the cropped cover).
class SplashScreen extends StatefulWidget {
  final AppState state;
  const SplashScreen({super.key, required this.state});

  @override
  State<SplashScreen> createState() => _SplashScreenState();
}

class _SplashScreenState extends State<SplashScreen> {
  @override
  void initState() {
    super.initState();
    Future.delayed(const Duration(milliseconds: 2500), () {
      if (mounted) {
        Navigator.of(context).pushReplacement(
          MaterialPageRoute(
            builder: (_) => HomeScreen(state: widget.state),
          ),
        );
      }
    });
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: AppColors.green,
      body: Stack(
        fit: StackFit.expand,
        children: [
          Center(
            child: Image.asset(
              'assets/images/cover.png',
              fit: BoxFit.contain,
              errorBuilder: (_, __, ___) => const Center(
                child: Text(
                  'أنوار الكهف',
                  style: TextStyle(
                    fontFamily: 'Amiri',
                    fontSize: 44,
                    fontWeight: FontWeight.bold,
                    color: AppColors.gold,
                  ),
                ),
              ),
            ),
          ),
          const Align(
            alignment: Alignment.bottomCenter,
            child: Padding(
              padding: EdgeInsets.only(bottom: 36),
              child: CircularProgressIndicator(color: AppColors.gold),
            ),
          ),
        ],
      ),
    );
  }
}
