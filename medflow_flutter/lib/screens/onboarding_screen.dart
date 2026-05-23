import 'package:flutter/material.dart';
import '../widgets/painters.dart';
import 'home_screen.dart';

class OnboardingScreen extends StatefulWidget {
  const OnboardingScreen({super.key});
  @override
  State<OnboardingScreen> createState() => _OnboardingScreenState();
}

class _OnboardingScreenState extends State<OnboardingScreen>
    with TickerProviderStateMixin {
  final PageController _pc = PageController();
  int _page = 0;
  late AnimationController _bgCtrl;

  static const _pages = [
    _OBPage(
      icon: Icons.shield_rounded,
      title: 'Kişiselleştirilmiş\nİlaç Güvenliği',
      sub: 'Yapay zekâ destekli yan etki analizi ile güvenli tedavi planlaması.',
      c1: Color(0xFF00F5B0),
      c2: Color(0xFF00C4E8),
    ),
    _OBPage(
      icon: Icons.psychology_rounded,
      title: 'Klinik\nAkıl Yürütme',
      sub: 'Llama 3.2 LoRA modeli ile saniyeler içinde ilaç etkileşim analizi.',
      c1: Color(0xFF8B5CF6),
      c2: Color(0xFF00C4E8),
    ),
    _OBPage(
      icon: Icons.lock_rounded,
      title: 'Hibrit\nGizlilik Mimarisi',
      sub: 'Verileriniz cihazınızdan çıkmaz. API\'ye sadece anonim RxCUI kodları gönderilir.',
      c1: Color(0xFF00F5B0),
      c2: Color(0xFF8B5CF6),
    ),
  ];

  @override
  void initState() {
    super.initState();
    _bgCtrl = AnimationController(vsync: this, duration: const Duration(seconds: 14))..repeat();
  }

  @override
  void dispose() {
    _bgCtrl.dispose();
    _pc.dispose();
    super.dispose();
  }

  void _goHome() {
    Navigator.of(context).pushReplacement(
      PageRouteBuilder(
        pageBuilder: (_, __, ___) => const HomeScreen(),
        transitionsBuilder: (_, a, __, c) => FadeTransition(opacity: a, child: c),
        transitionDuration: const Duration(milliseconds: 500),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final pg = _pages[_page];
    return Scaffold(
      body: Stack(
        children: [
          Container(
            decoration: const BoxDecoration(
              gradient: RadialGradient(
                center: Alignment(0.3, -0.5),
                radius: 1.4,
                colors: [Color(0xFF0F1B35), Color(0xFF060B18)],
              ),
            ),
          ),
          AnimatedBuilder(
            animation: _bgCtrl,
            builder: (ctx, _) {
              final painters = [
                DNAHelixPainter(_bgCtrl.value),
                NeuralNetPainter(_bgCtrl.value),
                ECGWaveformPainter(_bgCtrl.value),
              ];
              return CustomPaint(
                size: MediaQuery.of(ctx).size,
                painter: painters[_page],
              );
            },
          ),
          SafeArea(
            child: Column(
              children: [
                Align(
                  alignment: Alignment.topRight,
                  child: TextButton(
                    onPressed: _goHome,
                    child: Text('Atla',
                        style: TextStyle(color: Colors.white.withOpacity(0.3), fontSize: 13)),
                  ),
                ),
                Expanded(
                  child: PageView.builder(
                    controller: _pc,
                    itemCount: _pages.length,
                    onPageChanged: (i) => setState(() => _page = i),
                    itemBuilder: (_, i) {
                      final p = _pages[i];
                      return Padding(
                        padding: const EdgeInsets.symmetric(horizontal: 36),
                        child: Column(
                          mainAxisAlignment: MainAxisAlignment.center,
                          children: [
                            Container(
                              width: 88,
                              height: 88,
                              decoration: BoxDecoration(
                                shape: BoxShape.circle,
                                gradient: LinearGradient(
                                    colors: [p.c1.withOpacity(0.12), p.c2.withOpacity(0.12)]),
                                border: Border.all(color: p.c1.withOpacity(0.25)),
                              ),
                              child: Icon(p.icon, size: 40, color: p.c1),
                            ),
                            const SizedBox(height: 40),
                            ShaderMask(
                              shaderCallback: (b) =>
                                  LinearGradient(colors: [p.c1, p.c2]).createShader(b),
                              child: Text(p.title,
                                  textAlign: TextAlign.center,
                                  style: const TextStyle(
                                      fontSize: 28,
                                      fontWeight: FontWeight.w800,
                                      color: Colors.white,
                                      height: 1.2)),
                            ),
                            const SizedBox(height: 16),
                            Text(p.sub,
                                textAlign: TextAlign.center,
                                style:
                                    TextStyle(fontSize: 14, color: Colors.white.withOpacity(0.45), height: 1.5)),
                          ],
                        ),
                      );
                    },
                  ),
                ),
                Padding(
                  padding: const EdgeInsets.fromLTRB(28, 0, 28, 36),
                  child: Row(
                    children: [
                      ...List.generate(
                        _pages.length,
                        (i) => AnimatedContainer(
                          duration: const Duration(milliseconds: 300),
                          margin: const EdgeInsets.only(right: 8),
                          width: _page == i ? 26 : 8,
                          height: 8,
                          decoration: BoxDecoration(
                            borderRadius: BorderRadius.circular(4),
                            gradient: _page == i
                                ? LinearGradient(colors: [_pages[i].c1, _pages[i].c2])
                                : null,
                            color: _page == i ? null : Colors.white.withOpacity(0.1),
                          ),
                        ),
                      ),
                      const Spacer(),
                      GestureDetector(
                        onTap: () {
                          if (_page < _pages.length - 1) {
                            _pc.nextPage(
                                duration: const Duration(milliseconds: 400),
                                curve: Curves.easeInOutCubic);
                          } else {
                            _goHome();
                          }
                        },
                        child: Container(
                          width: 56,
                          height: 56,
                          decoration: BoxDecoration(
                            shape: BoxShape.circle,
                            gradient: LinearGradient(colors: [pg.c1, pg.c2]),
                            boxShadow: [
                              BoxShadow(color: pg.c1.withOpacity(0.3), blurRadius: 18, spreadRadius: 1),
                            ],
                          ),
                          child: Icon(
                            _page == _pages.length - 1
                                ? Icons.check_rounded
                                : Icons.arrow_forward_rounded,
                            color: const Color(0xFF060B18),
                            size: 26,
                          ),
                        ),
                      ),
                    ],
                  ),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}

class _OBPage {
  final IconData icon;
  final String title, sub;
  final Color c1, c2;
  const _OBPage({required this.icon, required this.title, required this.sub, required this.c1, required this.c2});
}
