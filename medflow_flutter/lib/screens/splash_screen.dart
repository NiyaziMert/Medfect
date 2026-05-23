import 'package:flutter/material.dart';
import '../widgets/painters.dart';
import 'onboarding_screen.dart';

class SplashScreen extends StatefulWidget {
  const SplashScreen({super.key});
  @override
  State<SplashScreen> createState() => _SplashScreenState();
}

class _SplashScreenState extends State<SplashScreen>
    with TickerProviderStateMixin {
  late AnimationController _bgCtrl;
  late AnimationController _fadeCtrl;
  late Animation<double> _fadeAnim;
  late Animation<double> _scaleAnim;

  @override
  void initState() {
    super.initState();
    _bgCtrl = AnimationController(vsync: this, duration: const Duration(seconds: 10))..repeat();
    _fadeCtrl = AnimationController(vsync: this, duration: const Duration(milliseconds: 1800));
    _fadeAnim = CurvedAnimation(parent: _fadeCtrl, curve: Curves.easeOut);
    _scaleAnim = Tween<double>(begin: 0.6, end: 1.0)
        .animate(CurvedAnimation(parent: _fadeCtrl, curve: Curves.elasticOut));
    _fadeCtrl.forward();

    Future.delayed(const Duration(seconds: 3), () {
      if (mounted) {
        Navigator.of(context).pushReplacement(
          PageRouteBuilder(
            pageBuilder: (_, __, ___) => const OnboardingScreen(),
            transitionsBuilder: (_, a, __, c) => FadeTransition(opacity: a, child: c),
            transitionDuration: const Duration(milliseconds: 700),
          ),
        );
      }
    });
  }

  @override
  void dispose() {
    _bgCtrl.dispose();
    _fadeCtrl.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: Stack(
        children: [
          Container(
            decoration: const BoxDecoration(
              gradient: RadialGradient(
                center: Alignment(0, -0.3),
                radius: 1.2,
                colors: [Color(0xFF0F1B35), Color(0xFF060B18)],
              ),
            ),
          ),
          AnimatedBuilder(
            animation: _bgCtrl,
            builder: (ctx, _) => CustomPaint(
              size: MediaQuery.of(ctx).size,
              painter: PulseRingPainter(_bgCtrl.value),
            ),
          ),
          Center(
            child: FadeTransition(
              opacity: _fadeAnim,
              child: ScaleTransition(
                scale: _scaleAnim,
                child: Column(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    Container(
                      width: 90,
                      height: 90,
                      decoration: BoxDecoration(
                        shape: BoxShape.circle,
                        gradient: const LinearGradient(
                          colors: [Color(0xFF00F5B0), Color(0xFF00C4E8)],
                        ),
                        boxShadow: [
                          BoxShadow(
                            color: const Color(0xFF00F5B0).withOpacity(0.35),
                            blurRadius: 40,
                            spreadRadius: 4,
                          ),
                        ],
                      ),
                      child: const Icon(Icons.local_pharmacy_rounded,
                          size: 42, color: Color(0xFF060B18)),
                    ),
                    const SizedBox(height: 24),
                    ShaderMask(
                      shaderCallback: (b) => const LinearGradient(
                        colors: [Color(0xFF00F5B0), Color(0xFF00C4E8)],
                      ).createShader(b),
                      child: const Text('MEDFECT',
                          style: TextStyle(
                              fontSize: 34,
                              fontWeight: FontWeight.w900,
                              letterSpacing: 8,
                              color: Colors.white)),
                    ),
                    const SizedBox(height: 6),
                    Text('Yapay Zekâ Destekli İlaç Güvenliği',
                        style: TextStyle(
                            fontSize: 12,
                            color: Colors.white.withOpacity(0.35),
                            letterSpacing: 3)),
                    const SizedBox(height: 36),
                    SizedBox(
                      width: 22,
                      height: 22,
                      child: CircularProgressIndicator(
                        strokeWidth: 2,
                        valueColor: AlwaysStoppedAnimation(
                            const Color(0xFF00F5B0).withOpacity(0.5)),
                      ),
                    ),
                  ],
                ),
              ),
            ),
          ),
          Positioned(
            bottom: 40,
            left: 0,
            right: 0,
            child: FadeTransition(
              opacity: _fadeAnim,
              child: Text('KVKK & GDPR Uyumlu • MDR Sınıf IIa',
                  textAlign: TextAlign.center,
                  style: TextStyle(
                      fontSize: 10,
                      color: Colors.white.withOpacity(0.18),
                      letterSpacing: 1.5)),
            ),
          ),
        ],
      ),
    );
  }
}
