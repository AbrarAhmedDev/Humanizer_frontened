import 'dart:math' as math;
import 'package:flutter/material.dart';
import 'main.dart'; // Links to HumanizerScreen

// ─────────────────────────────────────────────
// DESIGN TOKENS
// ─────────────────────────────────────────────
class _C {
  static const bg = Color(0xFF07070F);
  static const surface = Color(0xFF0F0F1A);
  static const violet = Color(0xFF7C3AED);
  static const violetLight = Color(0xFF9F67FF);
  static const cyan = Color(0xFF06B6D4);
  static const textPrimary = Color(0xFFF1F0FF);
  static const textSecondary = Color(0xFF94A3B8);
  static const border = Color(0xFF1E1E30);

  static const gradient = LinearGradient(
    colors: [violet, cyan],
    begin: Alignment.topLeft,
    end: Alignment.bottomRight,
  );
}

// ─────────────────────────────────────────────
// DATA MODEL
// ─────────────────────────────────────────────
class OnboardingModel {
  final String eyebrow;
  final String title;
  final String description;
  final IconData icon;
  final List<Color> iconGradient;

  const OnboardingModel({
    required this.eyebrow,
    required this.title,
    required this.description,
    required this.icon,
    required this.iconGradient,
  });
}

// ─────────────────────────────────────────────
// PARTICLE SYSTEM
// ─────────────────────────────────────────────
class _Particle {
  double x, y, vx, vy, radius, opacity;
  Color color;
  _Particle({
    required this.x,
    required this.y,
    required this.vx,
    required this.vy,
    required this.radius,
    required this.opacity,
    required this.color,
  });
}

class _ParticlePainter extends CustomPainter {
  final List<_Particle> particles;
  _ParticlePainter(this.particles);

  @override
  void paint(Canvas canvas, Size size) {
    for (final p in particles) {
      final paint = Paint()
        ..color = p.color.withOpacity(p.opacity)
        ..maskFilter = const MaskFilter.blur(BlurStyle.normal, 3);
      canvas.drawCircle(
        Offset(p.x * size.width, p.y * size.height),
        p.radius,
        paint,
      );
    }
  }

  @override
  bool shouldRepaint(_ParticlePainter old) => true;
}

// ─────────────────────────────────────────────
// AURORA BACKGROUND PAINTER
// ─────────────────────────────────────────────
class _AuroraPainter extends CustomPainter {
  final double t;
  _AuroraPainter(this.t);

  @override
  void paint(Canvas canvas, Size size) {
    final cx = size.width * 0.5;
    final cy = size.height * 0.4;

    // Violet blob
    final violetPaint = Paint()
      ..shader = RadialGradient(
        colors: [
          _C.violet.withOpacity(0.35),
          _C.violet.withOpacity(0),
        ],
      ).createShader(Rect.fromCircle(
        center: Offset(
          cx + math.sin(t * math.pi * 2) * 50,
          cy + math.cos(t * math.pi * 2) * 35,
        ),
        radius: size.width * 0.55,
      ));
    canvas.drawCircle(
      Offset(
        cx + math.sin(t * math.pi * 2) * 50,
        cy + math.cos(t * math.pi * 2) * 35,
      ),
      size.width * 0.55,
      violetPaint,
    );

    // Cyan blob
    final cyanPaint = Paint()
      ..shader = RadialGradient(
        colors: [
          _C.cyan.withOpacity(0.22),
          _C.cyan.withOpacity(0),
        ],
      ).createShader(Rect.fromCircle(
        center: Offset(
          cx + math.cos(t * math.pi * 2 + 1.3) * 70,
          cy + math.sin(t * math.pi * 2 + 1.3) * 45,
        ),
        radius: size.width * 0.42,
      ));
    canvas.drawCircle(
      Offset(
        cx + math.cos(t * math.pi * 2 + 1.3) * 70,
        cy + math.sin(t * math.pi * 2 + 1.3) * 45,
      ),
      size.width * 0.42,
      cyanPaint,
    );
  }

  @override
  bool shouldRepaint(_AuroraPainter old) => old.t != t;
}

// ─────────────────────────────────────────────
// MAIN ONBOARDING SCREEN
// ─────────────────────────────────────────────
class OnboardingScreen extends StatefulWidget {
  const OnboardingScreen({Key? key}) : super(key: key);

  @override
  State<OnboardingScreen> createState() => _OnboardingScreenState();
}

class _OnboardingScreenState extends State<OnboardingScreen>
    with TickerProviderStateMixin {
  final PageController _pageController = PageController();
  int _currentIndex = 0;

  // Controllers
  late AnimationController _auroraCtrl;   // slow aurora drift
  late AnimationController _particleCtrl; // particle tick
  late AnimationController _entryCtrl;    // per-slide entry
  late AnimationController _btnCtrl;      // button press feedback

  // Entry animations
  late Animation<double> _fadeAnim;
  late Animation<Offset> _slideAnim;

  // Particles
  final List<_Particle> _particles = [];
  final _rng = math.Random();

  final List<OnboardingModel> _slides = const [
    OnboardingModel(
      eyebrow: 'TRANSFORM',
      title: 'Make AI Text\nFeel Human',
      description:
      'Paste any AI-generated essay or assignment. Our engine rewrites it to match natural human rhythm, cadence, and flow — instantly.',
      icon: Icons.auto_awesome_rounded,
      iconGradient: [Color(0xFF7C3AED), Color(0xFF9F67FF)],
    ),
    OnboardingModel(
      eyebrow: 'UPLOAD',
      title: 'Drop Your\nDocuments',
      description:
      'Upload .docx files of any size. We process them in smart chunks — preserving every heading, style, and paragraph your professor expects.',
      icon: Icons.cloud_upload_rounded,
      iconGradient: [Color(0xFF06B6D4), Color(0xFF7C3AED)],
    ),
    OnboardingModel(
      eyebrow: 'BYPASS',
      title: 'Invisible to\nAI Detectors',
      description:
      'Trained to defeat Turnitin, GPTZero, and Copyleaks. Output reads naturally to every reader — human or machine.',
      icon: Icons.shield_rounded,
      iconGradient: [Color(0xFF9F67FF), Color(0xFF06B6D4)],
    ),
  ];

  @override
  void initState() {
    super.initState();

    // Aurora: very slow 10s loop
    _auroraCtrl = AnimationController(
      vsync: this,
      duration: const Duration(seconds: 10),
    )..repeat();

    // Particles: fast tick for smooth motion
    _initParticles();
    _particleCtrl = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 16),
    )..repeat();
    _particleCtrl.addListener(_tickParticles);

    // Entry: fade + slide-up per slide
    _entryCtrl = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 650),
    );
    _fadeAnim = CurvedAnimation(parent: _entryCtrl, curve: Curves.easeOut);
    _slideAnim =
        Tween<Offset>(begin: const Offset(0, 0.15), end: Offset.zero).animate(
          CurvedAnimation(parent: _entryCtrl, curve: Curves.easeOutCubic),
        );
    _entryCtrl.forward();

    // Button press
    _btnCtrl = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 120),
    );
  }

  void _initParticles() {
    for (int i = 0; i < 42; i++) {
      _particles.add(_Particle(
        x: _rng.nextDouble(),
        y: _rng.nextDouble(),
        vx: (_rng.nextDouble() - 0.5) * 0.00025,
        vy: (_rng.nextDouble() - 0.5) * 0.00025,
        radius: _rng.nextDouble() * 2.2 + 0.5,
        opacity: _rng.nextDouble() * 0.45 + 0.08,
        color: _rng.nextBool() ? _C.violet : _C.cyan,
      ));
    }
  }

  void _tickParticles() {
    setState(() {
      for (final p in _particles) {
        p.x += p.vx;
        p.y += p.vy;
        if (p.x < 0 || p.x > 1) p.vx *= -1;
        if (p.y < 0 || p.y > 1) p.vy *= -1;
      }
    });
  }

  @override
  void dispose() {
    _auroraCtrl.dispose();
    _particleCtrl.dispose();
    _entryCtrl.dispose();
    _btnCtrl.dispose();
    _pageController.dispose();
    super.dispose();
  }

  void _onPageChanged(int index) {
    setState(() => _currentIndex = index);
    _entryCtrl.forward(from: 0);
  }

  void _next() {
    if (_currentIndex == _slides.length - 1) {
      _navigateToMain();
    } else {
      _pageController.nextPage(
        duration: const Duration(milliseconds: 520),
        curve: Curves.easeInOutCubic,
      );
    }
  }

  void _navigateToMain() {
    Navigator.pushReplacement(
      context,
      PageRouteBuilder(
        pageBuilder: (_, a, __) => const HumanizerScreen(),
        transitionsBuilder: (_, a, __, child) =>
            FadeTransition(opacity: a, child: child),
        transitionDuration: const Duration(milliseconds: 500),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final size = MediaQuery.of(context).size;

    return Scaffold(
      backgroundColor: _C.bg,
      body: Stack(
        children: [
          // ── Layer 1: Aurora blobs ──
          AnimatedBuilder(
            animation: _auroraCtrl,
            builder: (_, __) => CustomPaint(
              painter: _AuroraPainter(_auroraCtrl.value),
              size: size,
            ),
          ),

          // ── Layer 2: Particles ──
          CustomPaint(
            painter: _ParticlePainter(_particles),
            size: size,
          ),

          // ── Layer 3: Content ──
          SafeArea(
            child: Column(
              children: [
                _buildTopBar(),
                Expanded(child: _buildPager()),
                _buildBottomNav(),
              ],
            ),
          ),
        ],
      ),
    );
  }

  // ── Top bar: wordmark + skip ──
  Widget _buildTopBar() {
    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: 24, vertical: 14),
      child: Row(
        mainAxisAlignment: MainAxisAlignment.spaceBetween,
        children: [
          // Gradient wordmark
          ShaderMask(
            shaderCallback: (b) => _C.gradient.createShader(b),
            child: const Text(
              'humanize.ai',
              style: TextStyle(
                fontSize: 19,
                fontWeight: FontWeight.w900,
                letterSpacing: -0.6,
                color: Colors.white,
              ),
            ),
          ),
          // Skip pill
          GestureDetector(
            onTap: _navigateToMain,
            child: Container(
              padding:
              const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
              decoration: BoxDecoration(
                color: _C.border.withOpacity(0.8),
                borderRadius: BorderRadius.circular(20),
                border: Border.all(color: _C.border),
              ),
              child: const Text(
                'Skip',
                style: TextStyle(
                  color: _C.textSecondary,
                  fontSize: 13,
                  fontWeight: FontWeight.w600,
                ),
              ),
            ),
          ),
        ],
      ),
    );
  }

  // ── Page view ──
  Widget _buildPager() {
    return PageView.builder(
      controller: _pageController,
      itemCount: _slides.length,
      onPageChanged: _onPageChanged,
      itemBuilder: (_, index) {
        final slide = _slides[index];
        return FadeTransition(
          opacity: _fadeAnim,
          child: SlideTransition(
            position: _slideAnim,
            child: Padding(
              padding: const EdgeInsets.symmetric(horizontal: 36),
              child: Column(
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  // Animated icon orb
                  _IconOrb(
                    icon: slide.icon,
                    gradient: slide.iconGradient,
                  ),
                  const SizedBox(height: 52),

                  // Eyebrow label
                  Text(
                    slide.eyebrow,
                    style: const TextStyle(
                      fontSize: 11,
                      fontWeight: FontWeight.w800,
                      letterSpacing: 3.0,
                      color: _C.cyan,
                    ),
                  ),
                  const SizedBox(height: 14),

                  // Title
                  Text(
                    slide.title,
                    textAlign: TextAlign.center,
                    style: const TextStyle(
                      fontSize: 40,
                      fontWeight: FontWeight.w900,
                      color: _C.textPrimary,
                      height: 1.12,
                      letterSpacing: -1.2,
                    ),
                  ),
                  const SizedBox(height: 22),

                  // Description
                  Text(
                    slide.description,
                    textAlign: TextAlign.center,
                    style: const TextStyle(
                      fontSize: 15,
                      color: _C.textSecondary,
                      height: 1.75,
                    ),
                  ),
                ],
              ),
            ),
          ),
        );
      },
    );
  }

  // ── Bottom nav: dots + button ──
  Widget _buildBottomNav() {
    return Padding(
      padding: const EdgeInsets.fromLTRB(32, 0, 32, 44),
      child: Row(
        mainAxisAlignment: MainAxisAlignment.spaceBetween,
        children: [
          // Animated pill dots
          Row(
            children: List.generate(_slides.length, (i) {
              final active = i == _currentIndex;
              return AnimatedContainer(
                duration: const Duration(milliseconds: 320),
                curve: Curves.easeInOutCubic,
                margin: const EdgeInsets.only(right: 7),
                height: 7,
                width: active ? 30 : 7,
                decoration: BoxDecoration(
                  gradient: active ? _C.gradient : null,
                  color: active ? null : _C.border,
                  borderRadius: BorderRadius.circular(4),
                ),
              );
            }),
          ),

          // CTA button
          _NextButton(
            label: _currentIndex == _slides.length - 1
                ? 'Get Started'
                : 'Continue',
            icon: _currentIndex == _slides.length - 1
                ? Icons.rocket_launch_rounded
                : Icons.arrow_forward_rounded,
            onTap: _next,
          ),
        ],
      ),
    );
  }
}

// ─────────────────────────────────────────────
// ICON ORB — pulsing rings + glow
// ─────────────────────────────────────────────
class _IconOrb extends StatefulWidget {
  final IconData icon;
  final List<Color> gradient;
  const _IconOrb({required this.icon, required this.gradient});

  @override
  State<_IconOrb> createState() => _IconOrbState();
}

class _IconOrbState extends State<_IconOrb> with SingleTickerProviderStateMixin {
  late AnimationController _pulse;
  late Animation<double> _scaleAnim;
  late Animation<double> _glowAnim;

  @override
  void initState() {
    super.initState();
    _pulse = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 2000),
    )..repeat(reverse: true);

    _scaleAnim = Tween<double>(begin: 1.0, end: 1.07).animate(
      CurvedAnimation(parent: _pulse, curve: Curves.easeInOut),
    );
    _glowAnim = Tween<double>(begin: 0.4, end: 0.7).animate(
      CurvedAnimation(parent: _pulse, curve: Curves.easeInOut),
    );
  }

  @override
  void dispose() {
    _pulse.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return AnimatedBuilder(
      animation: _pulse,
      builder: (_, __) {
        return Transform.scale(
          scale: _scaleAnim.value,
          child: Stack(
            alignment: Alignment.center,
            children: [
              // Outer glow ring (slowest fade)
              Container(
                width: 172,
                height: 172,
                decoration: BoxDecoration(
                  shape: BoxShape.circle,
                  gradient: RadialGradient(
                    colors: [
                      widget.gradient.first
                          .withOpacity(_glowAnim.value * 0.28),
                      Colors.transparent,
                    ],
                  ),
                ),
              ),
              // Dashed ring 1
              Container(
                width: 140,
                height: 140,
                decoration: BoxDecoration(
                  shape: BoxShape.circle,
                  border: Border.all(
                    color: widget.gradient.first
                        .withOpacity(_glowAnim.value * 0.35),
                    width: 1,
                  ),
                ),
              ),
              // Dashed ring 2
              Container(
                width: 116,
                height: 116,
                decoration: BoxDecoration(
                  shape: BoxShape.circle,
                  border: Border.all(
                    color: widget.gradient.last
                        .withOpacity(_glowAnim.value * 0.25),
                    width: 1,
                  ),
                ),
              ),
              // Core orb
              Container(
                width: 96,
                height: 96,
                decoration: BoxDecoration(
                  shape: BoxShape.circle,
                  gradient: LinearGradient(
                    colors: widget.gradient,
                    begin: Alignment.topLeft,
                    end: Alignment.bottomRight,
                  ),
                  boxShadow: [
                    BoxShadow(
                      color: widget.gradient.first
                          .withOpacity(_glowAnim.value * 0.8),
                      blurRadius: 36,
                      spreadRadius: 2,
                    ),
                    BoxShadow(
                      color: widget.gradient.last
                          .withOpacity(_glowAnim.value * 0.4),
                      blurRadius: 60,
                      spreadRadius: 8,
                    ),
                  ],
                ),
                child: Icon(widget.icon, size: 44, color: Colors.white),
              ),
            ],
          ),
        );
      },
    );
  }
}

// ─────────────────────────────────────────────
// NEXT / GET STARTED BUTTON
// ─────────────────────────────────────────────
class _NextButton extends StatefulWidget {
  final String label;
  final IconData icon;
  final VoidCallback onTap;
  const _NextButton(
      {required this.label, required this.icon, required this.onTap});

  @override
  State<_NextButton> createState() => _NextButtonState();
}

class _NextButtonState extends State<_NextButton>
    with SingleTickerProviderStateMixin {
  late AnimationController _press;

  @override
  void initState() {
    super.initState();
    _press = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 120),
    );
  }

  @override
  void dispose() {
    _press.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return GestureDetector(
      onTapDown: (_) => _press.forward(),
      onTapUp: (_) {
        _press.reverse();
        widget.onTap();
      },
      onTapCancel: () => _press.reverse(),
      child: AnimatedBuilder(
        animation: _press,
        builder: (_, child) => Transform.scale(
          scale: 1.0 - _press.value * 0.04,
          child: child,
        ),
        child: Container(
          padding:
          const EdgeInsets.symmetric(horizontal: 26, vertical: 15),
          decoration: BoxDecoration(
            gradient: _C.gradient,
            borderRadius: BorderRadius.circular(14),
            boxShadow: [
              BoxShadow(
                color: _C.violet.withOpacity(0.5),
                blurRadius: 22,
                offset: const Offset(0, 6),
              ),
              BoxShadow(
                color: _C.cyan.withOpacity(0.2),
                blurRadius: 40,
                offset: const Offset(0, 10),
              ),
            ],
          ),
          child: Row(
            mainAxisSize: MainAxisSize.min,
            children: [
              Text(
                widget.label,
                style: const TextStyle(
                  color: Colors.white,
                  fontWeight: FontWeight.w700,
                  fontSize: 15,
                  letterSpacing: -0.3,
                ),
              ),
              const SizedBox(width: 8),
              Icon(widget.icon, size: 16, color: Colors.white),
            ],
          ),
        ),
      ),
    );
  }
}