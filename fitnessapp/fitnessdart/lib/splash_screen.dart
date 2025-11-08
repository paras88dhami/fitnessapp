import 'package:flutter/material.dart';
import 'package:lottie/lottie.dart';

class SplashScreen extends StatefulWidget {
  final Future<Widget> Function() onAnimationComplete;

  const SplashScreen({super.key, required this.onAnimationComplete});

  @override
  State<SplashScreen> createState() => _SplashScreenState();
}

class _SplashScreenState extends State<SplashScreen> {
  @override
  void initState() {
    super.initState();

    // ✅ Wait 3.5 seconds before checking login
    Future.delayed(const Duration(seconds: 3), () async {
      Widget nextScreen = await widget.onAnimationComplete();
      if (!mounted) return;
      Navigator.pushReplacement(
        context,
        MaterialPageRoute(builder: (_) => nextScreen),
      );
    });
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: const Color(0xFF0A1A2F), // dark navy
      body: Center(
        child: Lottie.asset(
          'assets/splash_animation.json',
          width: 200,
          fit: BoxFit.contain,
        ),
      ),
    );
  }
}
