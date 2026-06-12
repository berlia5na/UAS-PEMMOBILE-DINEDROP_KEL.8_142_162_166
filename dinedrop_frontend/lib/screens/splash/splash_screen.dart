import 'dart:math';
import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../../core/theme/app_theme.dart';
import '../../providers/auth_provider.dart';
import '../auth/login_screen.dart';
import '../home/home_screen.dart';

class SplashScreen extends StatefulWidget {
  const SplashScreen({super.key});

  @override
  State<SplashScreen> createState() => _SplashScreenState();
}

class _SplashScreenState extends State<SplashScreen>
    with TickerProviderStateMixin {
  // Logo: fade + scale
  late AnimationController _logoCtrl;
  late Animation<double> _logoOpacity;
  late Animation<double> _logoScale;

  // Tagline: slide up + fade
  late AnimationController _tagCtrl;
  late Animation<double> _tagOpacity;
  late Animation<Offset> _tagSlide;

  // Red shimmer glow
  late AnimationController _glowCtrl;
  late Animation<double> _glow;

  // Particles
  late AnimationController _particleCtrl;

  // Fade-out layar
  late AnimationController _exitCtrl;
  late Animation<double> _exitOpacity;

  final List<_Particle> _particles = [];
  final Random _random = Random();
  bool _authChecked = false;

  @override
  void initState() {
    super.initState();
    _initParticles();
    _initAnimations();
    _startSequence();
  }

  void _initParticles() {
    for (int i = 0; i < 18; i++) {
      _particles.add(_Particle(
        x: _random.nextDouble(),
        y: _random.nextDouble(),
        size: _random.nextDouble() * 3 + 1,
        speed: _random.nextDouble() * 0.3 + 0.1,
        opacity: _random.nextDouble() * 0.5 + 0.1,
        angle: _random.nextDouble() * 2 * pi,
      ));
    }
  }

  void _initAnimations() {
    // Logo (0 → 1.2s)
    _logoCtrl = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 1200),
    );
    _logoOpacity = Tween<double>(begin: 0, end: 1).animate(
      CurvedAnimation(parent: _logoCtrl, curve: const Interval(0, 0.6, curve: Curves.easeOut)),
    );
    _logoScale = Tween<double>(begin: 0.6, end: 1.0).animate(
      CurvedAnimation(parent: _logoCtrl, curve: Curves.elasticOut),
    );

    // Tagline (0.8s → 2.2s)
    _tagCtrl = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 800),
    );
    _tagOpacity = Tween<double>(begin: 0, end: 1).animate(
      CurvedAnimation(parent: _tagCtrl, curve: Curves.easeOut),
    );
    _tagSlide = Tween<Offset>(begin: const Offset(0, 0.6), end: Offset.zero).animate(
      CurvedAnimation(parent: _tagCtrl, curve: Curves.easeOutCubic),
    );

    // Glow pulse (loop)
    _glowCtrl = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 2000),
    )..repeat(reverse: true);
    _glow = Tween<double>(begin: 0.3, end: 0.7).animate(
      CurvedAnimation(parent: _glowCtrl, curve: Curves.easeInOut),
    );

    // Particles (loop)
    _particleCtrl = AnimationController(
      vsync: this,
      duration: const Duration(seconds: 4),
    )..repeat();

    // Exit fade-out
    _exitCtrl = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 600),
    );
    _exitOpacity = Tween<double>(begin: 1, end: 0).animate(
      CurvedAnimation(parent: _exitCtrl, curve: Curves.easeInOut),
    );
  }

  void _startSequence() async {
    // Mulai logo animasi
    await Future.delayed(const Duration(milliseconds: 200));
    _logoCtrl.forward();

    // Tunggu logo selesai, lalu slide tagline
    await Future.delayed(const Duration(milliseconds: 900));
    _tagCtrl.forward();

    // Sambil animasi jalan, cek token di background
    await Future.delayed(const Duration(milliseconds: 600));
    if (mounted) {
      await context.read<AuthProvider>().loadUser();
      _authChecked = true;
    }

    // Total splash ~3 detik dari awal
    await Future.delayed(const Duration(milliseconds: 700));
    _navigate();
  }

  void _navigate() async {
    if (!mounted || !_authChecked) return;
    // Fade-out layar
    await _exitCtrl.forward();
    if (!mounted) return;

    final auth = context.read<AuthProvider>();
    Navigator.of(context).pushReplacement(
      PageRouteBuilder(
        pageBuilder: (_, __, ___) =>
            auth.isLoggedIn ? const HomeScreen() : const LoginScreen(),
        transitionsBuilder: (_, animation, __, child) =>
            FadeTransition(opacity: animation, child: child),
        transitionDuration: const Duration(milliseconds: 400),
      ),
    );
  }

  @override
  void dispose() {
    _logoCtrl.dispose();
    _tagCtrl.dispose();
    _glowCtrl.dispose();
    _particleCtrl.dispose();
    _exitCtrl.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return AnimatedBuilder(
      animation: _exitOpacity,
      builder: (_, child) => Opacity(
        opacity: _exitOpacity.value,
        child: child,
      ),
      child: Scaffold(
        backgroundColor: AppTheme.bgDeep,
        body: Stack(
          children: [
            // Background gradient
            Container(
              decoration: const BoxDecoration(
                gradient: RadialGradient(
                  center: Alignment(0, -0.2),
                  radius: 1.2,
                  colors: [Color(0xFF2D0808), AppTheme.bgDeep],
                ),
              ),
            ),

            // Particle layer
            AnimatedBuilder(
              animation: _particleCtrl,
              builder: (_, __) => CustomPaint(
                size: MediaQuery.of(context).size,
                painter: _ParticlePainter(_particles, _particleCtrl.value),
              ),
            ),

            // Glow blob di tengah
            AnimatedBuilder(
              animation: _glow,
              builder: (_, __) => Center(
                child: Container(
                  width: 260,
                  height: 260,
                  decoration: BoxDecoration(
                    shape: BoxShape.circle,
                    gradient: RadialGradient(
                      colors: [
                        AppTheme.maroon.withOpacity(_glow.value * 0.25),
                        Colors.transparent,
                      ],
                    ),
                  ),
                ),
              ),
            ),

            // Content
            Center(
              child: Column(
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  // ── Logo ──────────────────────────────────────────
                  AnimatedBuilder(
                    animation: _logoCtrl,
                    builder: (_, __) => Opacity(
                      opacity: _logoOpacity.value,
                      child: Transform.scale(
                        scale: _logoScale.value,
                        child: Column(
                          children: [
                            // Ikon pisau & garpu dalam lingkaran maroon
                            Container(
                              width: 90,
                              height: 90,
                              decoration: BoxDecoration(
                                shape: BoxShape.circle,
                                gradient: const RadialGradient(
                                  colors: [AppTheme.maroonLight, AppTheme.maroon],
                                ),
                                boxShadow: [
                                  BoxShadow(
                                    color: AppTheme.maroon.withOpacity(0.6),
                                    blurRadius: 24,
                                    spreadRadius: 4,
                                  ),
                                ],
                              ),
                              child: const Icon(
                                Icons.restaurant,
                                color: Colors.white,
                                size: 44,
                              ),
                            ),
                            const SizedBox(height: 22),
                            // Nama app
                            ShaderMask(
                              shaderCallback: (bounds) => const LinearGradient(
                                colors: [Colors.white, Color(0xFFE8CFA0)],
                                begin: Alignment.topLeft,
                                end: Alignment.bottomRight,
                              ).createShader(bounds),
                              child: const Text(
                                'DINEDROP',
                                style: TextStyle(
                                  fontSize: 42,
                                  fontWeight: FontWeight.w900,
                                  color: Colors.white,
                                  letterSpacing: 8,
                                ),
                              ),
                            ),
                          ],
                        ),
                      ),
                    ),
                  ),

                  const SizedBox(height: 16),

                  // ── Tagline ───────────────────────────────────────
                  AnimatedBuilder(
                    animation: _tagCtrl,
                    builder: (_, __) => SlideTransition(
                      position: _tagSlide,
                      child: FadeTransition(
                        opacity: _tagOpacity,
                        child: Column(
                          children: [
                            Text(
                              'Reserve Your Perfect Dining',
                              style: TextStyle(
                                fontSize: 15,
                                color: AppTheme.gold.withOpacity(0.9),
                                letterSpacing: 1.5,
                                fontWeight: FontWeight.w400,
                              ),
                            ),
                            const SizedBox(height: 8),
                            Row(
                              mainAxisAlignment: MainAxisAlignment.center,
                              children: List.generate(3, (i) => _dot(i)),
                            ),
                          ],
                        ),
                      ),
                    ),
                  ),
                ],
              ),
            ),

            // Loading indicator kecil di bawah
            Positioned(
              bottom: 60,
              left: 0, right: 0,
              child: AnimatedBuilder(
                animation: _tagCtrl,
                builder: (_, __) => FadeTransition(
                  opacity: _tagOpacity,
                  child: Center(
                    child: SizedBox(
                      width: 24, height: 24,
                      child: CircularProgressIndicator(
                        strokeWidth: 2,
                        color: AppTheme.maroon.withOpacity(0.7),
                      ),
                    ),
                  ),
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _dot(int index) {
    return AnimatedBuilder(
      animation: _glowCtrl,
      builder: (_, __) {
        final active = (_glowCtrl.value * 3).floor() % 3 == index;
        return Container(
          margin: const EdgeInsets.symmetric(horizontal: 3),
          width: active ? 20 : 6,
          height: 4,
          decoration: BoxDecoration(
            color: active ? AppTheme.maroon : AppTheme.cardElevated,
            borderRadius: BorderRadius.circular(2),
          ),
        );
      },
    );
  }
}

// ── Particle system ────────────────────────────────────────────────────────────

class _Particle {
  double x, y, size, speed, opacity, angle;
  _Particle({
    required this.x, required this.y, required this.size,
    required this.speed, required this.opacity, required this.angle,
  });
}

class _ParticlePainter extends CustomPainter {
  final List<_Particle> particles;
  final double progress;
  _ParticlePainter(this.particles, this.progress);

  @override
  void paint(Canvas canvas, Size size) {
    for (final p in particles) {
      final dx = cos(p.angle) * p.speed * progress * size.width * 0.3;
      final dy = sin(p.angle) * p.speed * progress * size.height * 0.3;
      final px = (p.x * size.width + dx) % size.width;
      final py = (p.y * size.height + dy) % size.height;

      final paint = Paint()
        ..color = AppTheme.maroon.withOpacity(p.opacity * (0.5 + 0.5 * sin(progress * 2 * pi)))
        ..style = PaintingStyle.fill;

      canvas.drawCircle(Offset(px, py), p.size, paint);
    }
  }

  @override
  bool shouldRepaint(_ParticlePainter old) => true;
}
