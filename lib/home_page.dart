// ═══════════════════════════════════════════════════════════════════
// HumanizerPlus — Full Landing Page
// Single-file version: paste into lib/homepage.dart
//
// Usage in main.dart:
//   import 'homepage.dart';
//   home: const HomePage()
//
// Wire up to your real OnboardingScreen:
//   Replace the placeholder OnboardingScreen class at the bottom
//   with: import 'onboarding_screen.dart';
// ═══════════════════════════════════════════════════════════════════

import 'dart:math' as math;
import 'package:flutter/material.dart';
import 'onboarding_screen.dart';


// ━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━
// SOURCE: theme.dart
// ━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━

// ─────────────────────────────────────────────────────────────
// DESIGN TOKENS — HumanizerPlus Landing Page
// ─────────────────────────────────────────────────────────────

class HP {
  // ── Palette ──
  static const bgDark = Color(0xFF080812);
  static const bgLight = Color(0xFFFAFAFF);
  static const bgCard = Color(0xFFFFFFFF);
  static const bgCardDark = Color(0xFF0F0F1C);
  static const bgSection = Color(0xFFF4F3FF); // soft violet tint

  static const violet = Color(0xFF7C3AED);
  static const violetLight = Color(0xFF9F67FF);
  static const violetXLight = Color(0xFFEDE9FE);
  static const cyan = Color(0xFF06B6D4);
  static const cyanLight = Color(0xFFCFFAFE);

  static const textDark = Color(0xFF0F0A1E);
  static const textMid = Color(0xFF4B5563);
  static const textLight = Color(0xFF94A3B8);
  static const textWhite = Color(0xFFF8F7FF);
  static const textOnDark = Color(0xFFCBD5E1);

  static const border = Color(0xFFE5E7EB);
  static const borderDark = Color(0xFF1E1E35);
  static const success = Color(0xFF10B981);

  // ── Gradients ──
  static const gradHero = LinearGradient(
    begin: Alignment.topLeft,
    end: Alignment.bottomRight,
    colors: [Color(0xFF0D0B1F), Color(0xFF130F2E), Color(0xFF0A1628)],
  );

  static const gradPrimary = LinearGradient(
    colors: [violet, cyan],
    begin: Alignment.topLeft,
    end: Alignment.bottomRight,
  );

  static const gradCard = LinearGradient(
    colors: [Color(0xFF7C3AED), Color(0xFF06B6D4)],
    begin: Alignment.topLeft,
    end: Alignment.bottomRight,
  );

  // ── Spacing ──
  static const double sectionV = 96.0;   // vertical section padding
  static const double sectionH = 80.0;   // horizontal max content padding
  static const double maxWidth = 1200.0; // content max width

  // ── Radius ──
  static const double r8 = 8;
  static const double r12 = 12;
  static const double r16 = 16;
  static const double r24 = 24;
  static const double r32 = 32;

  // ── Shadows ──
  static List<BoxShadow> cardShadow = [
    BoxShadow(
      color: Colors.black.withOpacity(0.06),
      blurRadius: 24,
      offset: const Offset(0, 8),
    ),
  ];

  static List<BoxShadow> violetGlow = [
    BoxShadow(
      color: violet.withOpacity(0.35),
      blurRadius: 32,
      offset: const Offset(0, 8),
    ),
  ];
}

// ─────────────────────────────────────────────────────────────
// TYPOGRAPHY HELPERS
// ─────────────────────────────────────────────────────────────
class HPText {
  static TextStyle display({Color color = HP.textDark, double size = 56}) =>
      TextStyle(
        fontSize: size,
        fontWeight: FontWeight.w900,
        color: color,
        height: 1.1,
        letterSpacing: -1.5,
      );

  static TextStyle h2({Color color = HP.textDark, double size = 40}) =>
      TextStyle(
        fontSize: size,
        fontWeight: FontWeight.w800,
        color: color,
        height: 1.15,
        letterSpacing: -1.0,
      );

  static TextStyle h3({Color color = HP.textDark, double size = 24}) =>
      TextStyle(
        fontSize: size,
        fontWeight: FontWeight.w700,
        color: color,
        height: 1.3,
        letterSpacing: -0.4,
      );

  static TextStyle body({Color color = HP.textMid, double size = 16}) =>
      TextStyle(
        fontSize: size,
        fontWeight: FontWeight.w400,
        color: color,
        height: 1.75,
      );

  static TextStyle label({Color color = HP.violet, double size = 12}) =>
      TextStyle(
        fontSize: size,
        fontWeight: FontWeight.w700,
        color: color,
        letterSpacing: 2.0,
      );
}

// ─────────────────────────────────────────────────────────────
// RESPONSIVE BREAKPOINTS
// ─────────────────────────────────────────────────────────────
class Responsive {
  static bool isMobile(BuildContext ctx) =>
      MediaQuery.of(ctx).size.width < 768;
  static bool isTablet(BuildContext ctx) =>
      MediaQuery.of(ctx).size.width >= 768 &&
          MediaQuery.of(ctx).size.width < 1100;
  static bool isDesktop(BuildContext ctx) =>
      MediaQuery.of(ctx).size.width >= 1100;

  static double hPad(BuildContext ctx) {
    final w = MediaQuery.of(ctx).size.width;
    if (w < 768) return 24;
    if (w < 1100) return 48;
    return 80;
  }
}


// ━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━
// SOURCE: widgets.dart
// ━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━

// ─────────────────────────────────────────────────────────────
// GRADIENT TEXT
// ─────────────────────────────────────────────────────────────
class GradientText extends StatelessWidget {
  final String text;
  final TextStyle style;
  final Gradient gradient;

  const GradientText(
      this.text, {
        Key? key,
        required this.style,
        this.gradient = HP.gradPrimary,
      }) : super(key: key);

  @override
  Widget build(BuildContext context) {
    return ShaderMask(
      shaderCallback: (bounds) => gradient.createShader(bounds),
      child: Text(text, style: style.copyWith(color: Colors.white)),
    );
  }
}

// ─────────────────────────────────────────────────────────────
// SECTION WRAPPER — centers content, applies max width + padding
// ─────────────────────────────────────────────────────────────
class SectionWrapper extends StatelessWidget {
  final Widget child;
  final Color? color;
  final EdgeInsetsGeometry? padding;

  const SectionWrapper({
    Key? key,
    required this.child,
    this.color,
    this.padding,
  }) : super(key: key);

  @override
  Widget build(BuildContext context) {
    final hPad = Responsive.hPad(context);
    return Container(
      color: color,
      width: double.infinity,
      padding: padding ??
          EdgeInsets.symmetric(horizontal: hPad, vertical: HP.sectionV),
      child: Center(
        child: ConstrainedBox(
          constraints: const BoxConstraints(maxWidth: HP.maxWidth),
          child: child,
        ),
      ),
    );
  }
}

// ─────────────────────────────────────────────────────────────
// SECTION EYEBROW LABEL
// ─────────────────────────────────────────────────────────────
class SectionEyebrow extends StatelessWidget {
  final String text;
  final Color? color;

  const SectionEyebrow(this.text, {Key? key, this.color}) : super(key: key);

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 6),
      decoration: BoxDecoration(
        color: (color ?? HP.violet).withOpacity(0.1),
        borderRadius: BorderRadius.circular(20),
        border: Border.all(
          color: (color ?? HP.violet).withOpacity(0.3),
          width: 1,
        ),
      ),
      child: Text(
        text.toUpperCase(),
        style: HPText.label(color: color ?? HP.violet, size: 11),
      ),
    );
  }
}

// ─────────────────────────────────────────────────────────────
// PRIMARY GRADIENT BUTTON
// ─────────────────────────────────────────────────────────────
class PrimaryButton extends StatefulWidget {
  final String label;
  final VoidCallback onTap;
  final IconData? icon;
  final double fontSize;

  const PrimaryButton({
    Key? key,
    required this.label,
    required this.onTap,
    this.icon,
    this.fontSize = 15,
  }) : super(key: key);

  @override
  State<PrimaryButton> createState() => _PrimaryButtonState();
}

class _PrimaryButtonState extends State<PrimaryButton>
    with SingleTickerProviderStateMixin {
  late AnimationController _c;
  bool _hovered = false;

  @override
  void initState() {
    super.initState();
    _c = AnimationController(
        vsync: this, duration: const Duration(milliseconds: 120));
  }

  @override
  void dispose() {
    _c.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return MouseRegion(
      onEnter: (_) => setState(() => _hovered = true),
      onExit: (_) => setState(() => _hovered = false),
      cursor: SystemMouseCursors.click,
      child: GestureDetector(
        onTapDown: (_) => _c.forward(),
        onTapUp: (_) {
          _c.reverse();
          widget.onTap();
        },
        onTapCancel: () => _c.reverse(),
        child: AnimatedBuilder(
          animation: _c,
          builder: (_, child) =>
              Transform.scale(scale: 1.0 - _c.value * 0.02, child: child),
          child: AnimatedContainer(
            duration: const Duration(milliseconds: 200),
            padding: EdgeInsets.symmetric(
              horizontal: widget.fontSize > 15 ? 40 : 28,
              vertical: widget.fontSize > 15 ? 20 : 15,
            ),
            decoration: BoxDecoration(
              gradient: HP.gradPrimary,
              borderRadius: BorderRadius.circular(HP.r16),
              boxShadow: _hovered
                  ? [
                BoxShadow(
                  color: HP.violet.withOpacity(0.55),
                  blurRadius: 32,
                  offset: const Offset(0, 8),
                ),
              ]
                  : HP.violetGlow,
            ),
            child: Row(
              mainAxisSize: MainAxisSize.min,
              children: [
                if (widget.icon != null) ...[
                  Icon(widget.icon, color: Colors.white,
                      size: widget.fontSize + 2),
                  const SizedBox(width: 8),
                ],
                Text(
                  widget.label,
                  style: TextStyle(
                    color: Colors.white,
                    fontWeight: FontWeight.w700,
                    fontSize: widget.fontSize,
                    letterSpacing: -0.2,
                  ),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}

// ─────────────────────────────────────────────────────────────
// OUTLINE BUTTON
// ─────────────────────────────────────────────────────────────
class OutlineButton extends StatefulWidget {
  final String label;
  final VoidCallback onTap;
  final bool dark; // dark=true → white outline (for dark bg)

  const OutlineButton({
    Key? key,
    required this.label,
    required this.onTap,
    this.dark = false,
  }) : super(key: key);

  @override
  State<OutlineButton> createState() => _OutlineButtonState();
}

class _OutlineButtonState extends State<OutlineButton> {
  bool _hovered = false;

  @override
  Widget build(BuildContext context) {
    final borderColor =
    widget.dark ? Colors.white.withOpacity(0.35) : HP.border;
    final textColor = widget.dark ? Colors.white : HP.textDark;

    return MouseRegion(
      onEnter: (_) => setState(() => _hovered = true),
      onExit: (_) => setState(() => _hovered = false),
      cursor: SystemMouseCursors.click,
      child: GestureDetector(
        onTap: widget.onTap,
        child: AnimatedContainer(
          duration: const Duration(milliseconds: 200),
          padding:
          const EdgeInsets.symmetric(horizontal: 28, vertical: 15),
          decoration: BoxDecoration(
            color: _hovered
                ? (widget.dark
                ? Colors.white.withOpacity(0.08)
                : HP.bgSection)
                : Colors.transparent,
            borderRadius: BorderRadius.circular(HP.r16),
            border: Border.all(color: borderColor, width: 1.5),
          ),
          child: Text(
            widget.label,
            style: TextStyle(
              color: textColor,
              fontWeight: FontWeight.w600,
              fontSize: 15,
            ),
          ),
        ),
      ),
    );
  }
}

// ─────────────────────────────────────────────────────────────
// HOVER CARD — lifts on hover
// ─────────────────────────────────────────────────────────────
class HoverCard extends StatefulWidget {
  final Widget child;
  final Color? color;
  final double radius;

  const HoverCard({
    Key? key,
    required this.child,
    this.color,
    this.radius = HP.r24,
  }) : super(key: key);

  @override
  State<HoverCard> createState() => _HoverCardState();
}

class _HoverCardState extends State<HoverCard> {
  bool _hovered = false;

  @override
  Widget build(BuildContext context) {
    return MouseRegion(
      onEnter: (_) => setState(() => _hovered = true),
      onExit: (_) => setState(() => _hovered = false),
      child: AnimatedContainer(
        duration: const Duration(milliseconds: 220),
        curve: Curves.easeOut,
        transform: Matrix4.translationValues(0, _hovered ? -6 : 0, 0),
        decoration: BoxDecoration(
          color: widget.color ?? HP.bgCard,
          borderRadius: BorderRadius.circular(widget.radius),
          border: Border.all(
            color: _hovered ? HP.violet.withOpacity(0.3) : HP.border,
            width: 1,
          ),
          boxShadow: _hovered
              ? [
            BoxShadow(
              color: HP.violet.withOpacity(0.12),
              blurRadius: 36,
              offset: const Offset(0, 12),
            ),
          ]
              : HP.cardShadow,
        ),
        child: widget.child,
      ),
    );
  }
}

// ─────────────────────────────────────────────────────────────
// ANIMATED GRADIENT ORB (hero decoration)
// ─────────────────────────────────────────────────────────────
class GradientOrb extends StatefulWidget {
  final double size;
  const GradientOrb({Key? key, this.size = 420}) : super(key: key);

  @override
  State<GradientOrb> createState() => _GradientOrbState();
}

class _GradientOrbState extends State<GradientOrb>
    with SingleTickerProviderStateMixin {
  late AnimationController _c;

  @override
  void initState() {
    super.initState();
    _c = AnimationController(
      vsync: this,
      duration: const Duration(seconds: 5),
    )..repeat(reverse: true);
  }

  @override
  void dispose() {
    _c.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return AnimatedBuilder(
      animation: _c,
      builder: (_, __) {
        return Container(
          width: widget.size,
          height: widget.size,
          decoration: BoxDecoration(
            shape: BoxShape.circle,
            gradient: RadialGradient(
              colors: [
                Color.lerp(HP.violet, HP.cyan, _c.value)!
                    .withOpacity(0.18),
                HP.violet.withOpacity(0.10),
                Colors.transparent,
              ],
              stops: const [0.0, 0.5, 1.0],
            ),
          ),
          child: Stack(
            alignment: Alignment.center,
            children: [
              // Inner glowing orb
              Container(
                width: widget.size * 0.55,
                height: widget.size * 0.55,
                decoration: BoxDecoration(
                  shape: BoxShape.circle,
                  gradient: LinearGradient(
                    colors: [
                      Color.lerp(HP.violet, HP.cyan, _c.value)!
                          .withOpacity(0.22),
                      HP.cyan.withOpacity(0.10),
                    ],
                    begin: Alignment.topLeft,
                    end: Alignment.bottomRight,
                  ),
                  boxShadow: [
                    BoxShadow(
                      color: Color.lerp(HP.violet, HP.cyan, _c.value)!
                          .withOpacity(0.4),
                      blurRadius: 60,
                      spreadRadius: 10,
                    ),
                  ],
                ),
              ),
              // Text demo card on top of orb
              _DemoCard(),
            ],
          ),
        );
      },
    );
  }
}

/// Floating "before/after" demo card inside the hero orb
class _DemoCard extends StatefulWidget {
  @override
  State<_DemoCard> createState() => _DemoCardState();
}

class _DemoCardState extends State<_DemoCard>
    with SingleTickerProviderStateMixin {
  late AnimationController _c;
  bool _showHuman = false;

  static const _ai =
      '"The utilization of artificial intelligence facilitates the optimization of workflow efficiency."';
  static const _human =
      '"Using AI helps teams work smarter and get more done — effortlessly."';

  @override
  void initState() {
    super.initState();
    _c = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 600),
    );
    _startCycle();
  }

  void _startCycle() async {
    while (mounted) {
      await Future.delayed(const Duration(seconds: 3));
      if (!mounted) break;
      _c.forward();
      await Future.delayed(const Duration(milliseconds: 600));
      if (!mounted) break;
      setState(() => _showHuman = !_showHuman);
      _c.reset();
    }
  }

  @override
  void dispose() {
    _c.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Container(
      width: 300,
      padding: const EdgeInsets.all(20),
      decoration: BoxDecoration(
        color: Colors.white.withOpacity(0.07),
        borderRadius: BorderRadius.circular(HP.r16),
        border: Border.all(color: Colors.white.withOpacity(0.15), width: 1),
        boxShadow: [
          BoxShadow(
            color: Colors.black.withOpacity(0.3),
            blurRadius: 40,
          ),
        ],
      ),
      child: Column(
        mainAxisSize: MainAxisSize.min,
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          // Status pill
          AnimatedSwitcher(
            duration: const Duration(milliseconds: 400),
            child: Container(
              key: ValueKey(_showHuman),
              padding:
              const EdgeInsets.symmetric(horizontal: 10, vertical: 4),
              decoration: BoxDecoration(
                color: _showHuman
                    ? HP.success.withOpacity(0.2)
                    : Colors.orange.withOpacity(0.2),
                borderRadius: BorderRadius.circular(20),
              ),
              child: Text(
                _showHuman ? '✓ Human-like' : '⚠ AI Detected',
                style: TextStyle(
                  fontSize: 11,
                  fontWeight: FontWeight.w700,
                  color: _showHuman ? HP.success : Colors.orange,
                ),
              ),
            ),
          ),
          const SizedBox(height: 12),
          // Text content
          AnimatedSwitcher(
            duration: const Duration(milliseconds: 500),
            transitionBuilder: (child, anim) => FadeTransition(
              opacity: anim,
              child: SlideTransition(
                position: Tween<Offset>(
                  begin: const Offset(0, 0.1),
                  end: Offset.zero,
                ).animate(anim),
                child: child,
              ),
            ),
            child: Text(
              _showHuman ? _human : _ai,
              key: ValueKey(_showHuman),
              style: TextStyle(
                fontSize: 13,
                color: Colors.white.withOpacity(0.9),
                height: 1.6,
                fontStyle:
                _showHuman ? FontStyle.normal : FontStyle.italic,
              ),
            ),
          ),
          const SizedBox(height: 14),
          // Progress bar
          ClipRRect(
            borderRadius: BorderRadius.circular(4),
            child: LinearProgressIndicator(
              value: _showHuman ? 0.96 : 0.12,
              backgroundColor: Colors.white.withOpacity(0.1),
              valueColor: AlwaysStoppedAnimation<Color>(
                _showHuman ? HP.success : Colors.orange,
              ),
              minHeight: 4,
            ),
          ),
          const SizedBox(height: 6),
          Text(
            _showHuman
                ? 'Human score: 96%'
                : 'Human score: 12%',
            style: TextStyle(
              fontSize: 11,
              color: Colors.white.withOpacity(0.5),
            ),
          ),
        ],
      ),
    );
  }
}


// ━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━
// SOURCE: navbar.dart
// ━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━

// ─────────────────────────────────────────────────────────────
// NAVIGATION BAR
// ─────────────────────────────────────────────────────────────
class HPNavbar extends StatefulWidget {
  final ScrollController scrollController;
  final VoidCallback onStartHumanizing;
  final List<GlobalKey> sectionKeys;

  const HPNavbar({
    Key? key,
    required this.scrollController,
    required this.onStartHumanizing,
    required this.sectionKeys,
  }) : super(key: key);

  @override
  State<HPNavbar> createState() => _HPNavbarState();
}

class _HPNavbarState extends State<HPNavbar> {
  bool _scrolled = false;
  bool _mobileMenuOpen = false;

  final List<String> _navItems = [
    'Home',
    'Features',
    'How It Works',
    'FAQ',
    'Contact',
  ];

  @override
  void initState() {
    super.initState();
    widget.scrollController.addListener(_onScroll);
  }

  void _onScroll() {
    final scrolled = widget.scrollController.offset > 40;
    if (scrolled != _scrolled) setState(() => _scrolled = scrolled);
  }

  @override
  void dispose() {
    widget.scrollController.removeListener(_onScroll);
    super.dispose();
  }

  void _scrollToSection(int index) {
    if (index >= widget.sectionKeys.length) return;
    final ctx = widget.sectionKeys[index].currentContext;
    if (ctx != null) {
      Scrollable.ensureVisible(ctx,
          duration: const Duration(milliseconds: 700),
          curve: Curves.easeInOutCubic);
    }
    setState(() => _mobileMenuOpen = false);
  }

  @override
  Widget build(BuildContext context) {
    final isMobile = Responsive.isMobile(context);

    return AnimatedContainer(
      duration: const Duration(milliseconds: 250),
      decoration: BoxDecoration(
        color: _scrolled
            ? HP.bgDark.withOpacity(0.92)
            : Colors.transparent,
        border: _scrolled
            ? Border(
            bottom: BorderSide(
                color: Colors.white.withOpacity(0.08), width: 1))
            : null,
        boxShadow: _scrolled
            ? [
          BoxShadow(
              color: Colors.black.withOpacity(0.3),
              blurRadius: 24)
        ]
            : [],
      ),
      child: Column(
        children: [
          Padding(
            padding: EdgeInsets.symmetric(
              horizontal: Responsive.hPad(context),
              vertical: 18,
            ),
            child: Row(
              children: [
                // Logo
                _Logo(),
                const Spacer(),

                if (!isMobile) ...[
                  // Desktop nav items
                  ...List.generate(_navItems.length, (i) => _NavItem(
                    label: _navItems[i],
                    onTap: () => _scrollToSection(i),
                  )),
                  const SizedBox(width: 24),
                  PrimaryButton(
                    label: 'Start Humanizing',
                    onTap: widget.onStartHumanizing,
                    icon: Icons.bolt_rounded,
                  ),
                ] else ...[
                  // Mobile hamburger
                  IconButton(
                    icon: Icon(
                      _mobileMenuOpen ? Icons.close : Icons.menu,
                      color: Colors.white,
                    ),
                    onPressed: () =>
                        setState(() => _mobileMenuOpen = !_mobileMenuOpen),
                  ),
                ],
              ],
            ),
          ),

          // Mobile dropdown menu
          if (isMobile && _mobileMenuOpen)
            AnimatedContainer(
              duration: const Duration(milliseconds: 250),
              decoration: BoxDecoration(
                color: HP.bgDark.withOpacity(0.97),
                border: Border(
                  top: BorderSide(
                      color: Colors.white.withOpacity(0.08)),
                ),
              ),
              child: Column(
                children: [
                  ...List.generate(_navItems.length, (i) => ListTile(
                    title: Text(_navItems[i],
                        style: const TextStyle(color: Colors.white)),
                    onTap: () => _scrollToSection(i),
                  )),
                  Padding(
                    padding: const EdgeInsets.fromLTRB(16, 8, 16, 16),
                    child: SizedBox(
                      width: double.infinity,
                      child: PrimaryButton(
                        label: 'Start Humanizing',
                        onTap: widget.onStartHumanizing,
                      ),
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

class _Logo extends StatelessWidget {
  @override
  Widget build(BuildContext context) {
    return Row(
      mainAxisSize: MainAxisSize.min,
      children: [
        Container(
          width: 32,
          height: 32,
          decoration: BoxDecoration(
            gradient: HP.gradPrimary,
            borderRadius: BorderRadius.circular(8),
          ),
          child: const Icon(Icons.auto_awesome_rounded,
              color: Colors.white, size: 18),
        ),
        const SizedBox(width: 10),
        ShaderMask(
          shaderCallback: (b) => HP.gradPrimary.createShader(b),
          child: const Text(
            'HumanizerPlus',
            style: TextStyle(
              fontSize: 20,
              fontWeight: FontWeight.w900,
              color: Colors.white,
              letterSpacing: -0.5,
            ),
          ),
        ),
      ],
    );
  }
}

class _NavItem extends StatefulWidget {
  final String label;
  final VoidCallback onTap;
  const _NavItem({required this.label, required this.onTap});

  @override
  State<_NavItem> createState() => _NavItemState();
}

class _NavItemState extends State<_NavItem> {
  bool _hovered = false;

  @override
  Widget build(BuildContext context) {
    return MouseRegion(
      onEnter: (_) => setState(() => _hovered = true),
      onExit: (_) => setState(() => _hovered = false),
      cursor: SystemMouseCursors.click,
      child: GestureDetector(
        onTap: widget.onTap,
        child: Padding(
          padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
          child: AnimatedDefaultTextStyle(
            duration: const Duration(milliseconds: 150),
            style: TextStyle(
              color: _hovered ? HP.violetLight : Colors.white.withOpacity(0.75),
              fontSize: 15,
              fontWeight: _hovered ? FontWeight.w600 : FontWeight.w400,
            ),
            child: Text(widget.label),
          ),
        ),
      ),
    );
  }
}


// ━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━
// SOURCE: hero_section.dart
// ━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━

// ─────────────────────────────────────────────────────────────
// HERO SECTION
// ─────────────────────────────────────────────────────────────
class HeroSection extends StatefulWidget {
  final VoidCallback onStartHumanizing;
  final VoidCallback onLearnMore;

  const HeroSection({
    Key? key,
    required this.onStartHumanizing,
    required this.onLearnMore,
  }) : super(key: key);

  @override
  State<HeroSection> createState() => _HeroSectionState();
}

class _HeroSectionState extends State<HeroSection>
    with SingleTickerProviderStateMixin {
  late AnimationController _entryCtrl;
  late Animation<double> _fade;
  late Animation<Offset> _slide;

  @override
  void initState() {
    super.initState();
    _entryCtrl = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 900),
    )..forward();
    _fade = CurvedAnimation(parent: _entryCtrl, curve: Curves.easeOut);
    _slide = Tween<Offset>(
      begin: const Offset(0, 0.12),
      end: Offset.zero,
    ).animate(CurvedAnimation(parent: _entryCtrl, curve: Curves.easeOutCubic));
  }

  @override
  void dispose() {
    _entryCtrl.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final isMobile = Responsive.isMobile(context);
    final hPad = Responsive.hPad(context);

    return Container(
      width: double.infinity,
      decoration: const BoxDecoration(gradient: HP.gradHero),
      child: Stack(
        children: [
          // Background particles / decorative circles
          Positioned(
            top: -100,
            right: -100,
            child: Container(
              width: 500,
              height: 500,
              decoration: BoxDecoration(
                shape: BoxShape.circle,
                gradient: RadialGradient(
                  colors: [
                    HP.violet.withOpacity(0.12),
                    Colors.transparent,
                  ],
                ),
              ),
            ),
          ),
          Positioned(
            bottom: -60,
            left: -80,
            child: Container(
              width: 360,
              height: 360,
              decoration: BoxDecoration(
                shape: BoxShape.circle,
                gradient: RadialGradient(
                  colors: [
                    HP.cyan.withOpacity(0.08),
                    Colors.transparent,
                  ],
                ),
              ),
            ),
          ),

          // Main content
          Padding(
            padding: EdgeInsets.fromLTRB(
                hPad, isMobile ? 120 : 140, hPad, 100),
            child: Center(
              child: ConstrainedBox(
                constraints:
                const BoxConstraints(maxWidth: HP.maxWidth),
                child: isMobile
                    ? _buildMobileLayout()
                    : _buildDesktopLayout(),
              ),
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildDesktopLayout() {
    return Row(
      crossAxisAlignment: CrossAxisAlignment.center,
      children: [
        Expanded(
          flex: 55,
          child: FadeTransition(
            opacity: _fade,
            child: SlideTransition(
              position: _slide,
              child: _buildTextContent(),
            ),
          ),
        ),
        const SizedBox(width: 60),
        Expanded(
          flex: 45,
          child: FadeTransition(
            opacity: _fade,
            child: Center(child: GradientOrb(size: 440)),
          ),
        ),
      ],
    );
  }

  Widget _buildMobileLayout() {
    return FadeTransition(
      opacity: _fade,
      child: SlideTransition(
        position: _slide,
        child: Column(
          children: [
            _buildTextContent(),
            const SizedBox(height: 48),
            GradientOrb(size: 300),
          ],
        ),
      ),
    );
  }

  Widget _buildTextContent() {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      mainAxisSize: MainAxisSize.min,
      children: [
        // Eyebrow badge
        Container(
          padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 6),
          decoration: BoxDecoration(
            color: HP.violet.withOpacity(0.15),
            borderRadius: BorderRadius.circular(20),
            border: Border.all(
                color: HP.violet.withOpacity(0.4), width: 1),
          ),
          child: Row(
            mainAxisSize: MainAxisSize.min,
            children: [
              Container(
                width: 6,
                height: 6,
                decoration: const BoxDecoration(
                  color: HP.success,
                  shape: BoxShape.circle,
                ),
              ),
              const SizedBox(width: 8),
              Text(
                'Free AI Humanizer — No signup required',
                style: TextStyle(
                  fontSize: 12,
                  fontWeight: FontWeight.w600,
                  color: Colors.white.withOpacity(0.85),
                  letterSpacing: 0.3,
                ),
              ),
            ],
          ),
        ),
        const SizedBox(height: 28),

        // H1 Headline
        RichText(
          text: TextSpan(
            children: [
              TextSpan(
                text: 'Free AI Humanizer\n',
                style: HPText.display(
                  color: HP.textWhite,
                  size: Responsive.isMobile(context) ? 38 : 58,
                ),
              ),
              WidgetSpan(
                child: ShaderMask(
                  shaderCallback: (b) => HP.gradPrimary.createShader(b),
                  child: Text(
                    'Make AI Text Sound\nNatural & Human',
                    style: HPText.display(
                      color: Colors.white,
                      size: Responsive.isMobile(context) ? 38 : 58,
                    ),
                  ),
                ),
              ),
            ],
          ),
        ),
        const SizedBox(height: 24),

        // Subheadline paragraph
        Text(
          'HumanizerPlus transforms AI-generated text into natural, engaging and human-like writing while preserving the original meaning. Improve readability in seconds with our free AI Humanizer — no account needed.',
          style: HPText.body(
            color: HP.textOnDark,
            size: 17,
          ),
        ),
        const SizedBox(height: 40),

        // CTA buttons
        Wrap(
          spacing: 14,
          runSpacing: 14,
          children: [
            PrimaryButton(
              label: 'Start Humanizing',
              onTap: widget.onStartHumanizing,
              icon: Icons.bolt_rounded,
              fontSize: 16,
            ),
            OutlineButton(
              label: 'Learn More',
              onTap: widget.onLearnMore,
              dark: true,
            ),
          ],
        ),
        const SizedBox(height: 36),

        // Social proof row
        Wrap(
          spacing: 24,
          runSpacing: 12,
          children: [
            _ProofBadge(icon: Icons.star_rounded, label: '4.9/5 Rating'),
            _ProofBadge(
                icon: Icons.people_rounded, label: '50K+ Users'),
            _ProofBadge(
                icon: Icons.lock_outline_rounded, label: '100% Private'),
          ],
        ),
      ],
    );
  }
}

class _ProofBadge extends StatelessWidget {
  final IconData icon;
  final String label;
  const _ProofBadge({required this.icon, required this.label});

  @override
  Widget build(BuildContext context) {
    return Row(
      mainAxisSize: MainAxisSize.min,
      children: [
        Icon(icon, color: HP.violetLight, size: 16),
        const SizedBox(width: 6),
        Text(
          label,
          style: TextStyle(
            color: Colors.white.withOpacity(0.65),
            fontSize: 13,
            fontWeight: FontWeight.w500,
          ),
        ),
      ],
    );
  }
}


// ━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━
// SOURCE: sections_a.dart
// ━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━

// ─────────────────────────────────────────────────────────────
// STATISTICS SECTION
// ─────────────────────────────────────────────────────────────
class StatsSection extends StatelessWidget {
  const StatsSection({Key? key}) : super(key: key);

  static const _stats = [
    _StatData(icon: Icons.money_off_rounded, value: '100% Free', label: 'No hidden costs, ever'),
    _StatData(icon: Icons.flash_on_rounded, value: '< 5 Sec', label: 'Average processing time'),
    _StatData(icon: Icons.shield_rounded, value: '100% Secure', label: 'Your data stays private'),
    _StatData(icon: Icons.people_alt_rounded, value: '50K+', label: 'Happy users worldwide'),
  ];

  @override
  Widget build(BuildContext context) {
    final isMobile = Responsive.isMobile(context);
    return SectionWrapper(
      color: HP.bgDark,
      padding: EdgeInsets.symmetric(
        horizontal: Responsive.hPad(context),
        vertical: 64,
      ),
      child: GridView.count(
        crossAxisCount: isMobile ? 2 : 4,
        shrinkWrap: true,
        physics: const NeverScrollableScrollPhysics(),
        crossAxisSpacing: 20,
        mainAxisSpacing: 20,
        childAspectRatio: isMobile ? 1.4 : 1.6,
        children: _stats.map((s) => _StatCard(data: s)).toList(),
      ),
    );
  }
}

class _StatData {
  final IconData icon;
  final String value;
  final String label;
  const _StatData({required this.icon, required this.value, required this.label});
}

class _StatCard extends StatefulWidget {
  final _StatData data;
  const _StatCard({required this.data});

  @override
  State<_StatCard> createState() => _StatCardState();
}

class _StatCardState extends State<_StatCard> {
  bool _hovered = false;

  @override
  Widget build(BuildContext context) {
    return MouseRegion(
      onEnter: (_) => setState(() => _hovered = true),
      onExit: (_) => setState(() => _hovered = false),
      child: AnimatedContainer(
        duration: const Duration(milliseconds: 220),
        transform: Matrix4.translationValues(0, _hovered ? -4 : 0, 0),
        padding: const EdgeInsets.all(24),
        decoration: BoxDecoration(
          color: _hovered ? HP.bgCardDark : HP.bgCardDark,
          borderRadius: BorderRadius.circular(HP.r16),
          border: Border.all(
            color: _hovered
                ? HP.violet.withOpacity(0.4)
                : Colors.white.withOpacity(0.07),
            width: 1,
          ),
          boxShadow: _hovered
              ? [
            BoxShadow(
              color: HP.violet.withOpacity(0.2),
              blurRadius: 24,
            )
          ]
              : [],
        ),
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            ShaderMask(
              shaderCallback: (b) => HP.gradPrimary.createShader(b),
              child: Icon(widget.data.icon, size: 30, color: Colors.white),
            ),
            const SizedBox(height: 12),
            Text(
              widget.data.value,
              style: HPText.h3(
                color: HP.textWhite,
                size: 22,
              ),
            ),
            const SizedBox(height: 4),
            Text(
              widget.data.label,
              textAlign: TextAlign.center,
              style: HPText.body(color: HP.textLight, size: 12),
            ),
          ],
        ),
      ),
    );
  }
}

// Make r20 available
extension on HP {
  static const double r20 = 20;
}

// ─────────────────────────────────────────────────────────────
// WHAT IS HUMANIZERPLUS SECTION
// ─────────────────────────────────────────────────────────────
class WhatIsSection extends StatelessWidget {
  const WhatIsSection({Key? key}) : super(key: key);

  @override
  Widget build(BuildContext context) {
    final isMobile = Responsive.isMobile(context);

    return SectionWrapper(
      color: HP.bgLight,
      child: isMobile
          ? _buildMobile(context)
          : _buildDesktop(context),
    );
  }

  Widget _buildDesktop(BuildContext context) {
    return Row(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Expanded(child: _buildLeft()),
        const SizedBox(width: 80),
        Expanded(child: _buildRight()),
      ],
    );
  }

  Widget _buildMobile(BuildContext context) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        _buildLeft(),
        const SizedBox(height: 48),
        _buildRight(),
      ],
    );
  }

  Widget _buildLeft() {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        const SectionEyebrow('About'),
        const SizedBox(height: 20),
        GradientText(
          'What is an\nAI Humanizer?',
          style: HPText.h2(),
          gradient: HP.gradPrimary,
        ),
        const SizedBox(height: 24),
        Text(
          'An AI Humanizer is a tool that rewrites AI-generated content to make it sound more natural, engaging, and human-like. As AI writing tools like ChatGPT, Gemini, and Claude become increasingly popular, the text they produce often follows predictable patterns that AI detectors can easily identify.',
          style: HPText.body(),
        ),
        const SizedBox(height: 16),
        Text(
          'HumanizerPlus is a free AI Humanizer tool that uses advanced language models to analyze and rewrite AI-generated text. It preserves your original meaning while introducing natural variation in sentence structure, vocabulary, and rhythm — the subtle qualities that make writing feel genuinely human.',
          style: HPText.body(),
        ),
        const SizedBox(height: 16),
        Text(
          'Whether you\'re a student wanting to improve your essays, a researcher looking to enhance readability, or a content creator aiming for authenticity, HumanizerPlus helps you present polished, natural-sounding writing that resonates with real readers.',
          style: HPText.body(),
        ),
      ],
    );
  }

  Widget _buildRight() {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text('Key Benefits', style: HPText.h3()),
        const SizedBox(height: 24),
        ...[
          _Benefit(
            icon: Icons.visibility_off_rounded,
            title: 'Bypass AI Detection',
            desc: 'Output designed to read as natural human writing to both people and AI detectors.',
          ),
          _Benefit(
            icon: Icons.psychology_rounded,
            title: 'Preserve Original Meaning',
            desc: 'The core message, facts, and intent of your text are always maintained.',
          ),
          _Benefit(
            icon: Icons.speed_rounded,
            title: 'Instant Results',
            desc: 'Get humanized text in seconds — no waiting, no queue, no account needed.',
          ),
          _Benefit(
            icon: Icons.money_off_rounded,
            title: 'Completely Free',
            desc: 'HumanizerPlus is and always will be free. No subscriptions, no credits.',
          ),
        ],
      ],
    );
  }
}

class _Benefit extends StatelessWidget {
  final IconData icon;
  final String title;
  final String desc;
  const _Benefit({required this.icon, required this.title, required this.desc});

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.only(bottom: 24),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Container(
            width: 44,
            height: 44,
            decoration: BoxDecoration(
              gradient: HP.gradPrimary,
              borderRadius: BorderRadius.circular(12),
            ),
            child: Icon(icon, color: Colors.white, size: 20),
          ),
          const SizedBox(width: 16),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(title, style: HPText.h3(size: 16)),
                const SizedBox(height: 4),
                Text(desc, style: HPText.body(size: 14)),
              ],
            ),
          ),
        ],
      ),
    );
  }
}

// ─────────────────────────────────────────────────────────────
// FEATURES SECTION
// ─────────────────────────────────────────────────────────────
class FeaturesSection extends StatelessWidget {
  const FeaturesSection({Key? key}) : super(key: key);

  static const _features = [
    _FeatData(Icons.auto_awesome_rounded, 'AI Humanizer', 'Rewrites AI text to sound naturally human using advanced language models.'),
    _FeatData(Icons.edit_rounded, 'Natural Writing', 'Introduces human rhythm, varied sentence length, and authentic word choices.'),
    _FeatData(Icons.spellcheck_rounded, 'Grammar Improvement', 'Fixes grammar and flow issues while humanizing your content.'),
    _FeatData(Icons.flash_on_rounded, 'Fast Processing', 'Get results in under 5 seconds. No loading screens or queues.'),
    _FeatData(Icons.shield_rounded, 'Secure & Private', 'Your text is never stored or shared. Full privacy guaranteed.'),
    _FeatData(Icons.money_off_rounded, 'Free Forever', 'No hidden fees, no subscriptions, no credit card required.'),
    _FeatData(Icons.copy_rounded, 'Copy With One Click', 'Copy your humanized output instantly with a single tap.'),
    _FeatData(Icons.devices_rounded, 'Fully Responsive', 'Works perfectly on desktop, tablet, and mobile devices.'),
    _FeatData(Icons.palette_rounded, 'Modern Design', 'Clean, distraction-free interface built for focus.'),
    _FeatData(Icons.track_changes_rounded, 'Maintain Original Meaning', 'Your facts, intent, and message are always preserved exactly.'),
  ];

  @override
  Widget build(BuildContext context) {
    final isMobile = Responsive.isMobile(context);
    final isTablet = Responsive.isTablet(context);
    final cols = isMobile ? 1 : (isTablet ? 2 : 3);

    return Container(
      decoration: const BoxDecoration(
        gradient: LinearGradient(
          begin: Alignment.topCenter,
          end: Alignment.bottomCenter,
          colors: [HP.bgSection, HP.bgLight],
        ),
      ),
      child: SectionWrapper(
        color: Colors.transparent,
        child: Column(
          children: [
            // Header
            _SectionHeader(
              eyebrow: 'Features',
              title: 'Everything You Need to\nHumanize AI Text',
              subtitle: 'HumanizerPlus packs powerful features into a beautifully simple interface — all completely free.',
            ),
            const SizedBox(height: 64),

            // Grid
            GridView.count(
              crossAxisCount: cols,
              shrinkWrap: true,
              physics: const NeverScrollableScrollPhysics(),
              crossAxisSpacing: 20,
              mainAxisSpacing: 20,
              childAspectRatio: isMobile ? 2.8 : (isTablet ? 1.8 : 1.6),
              children: _features
                  .map((f) => HoverCard(
                child: Padding(
                  padding: const EdgeInsets.all(24),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Container(
                        width: 44,
                        height: 44,
                        decoration: BoxDecoration(
                          gradient: HP.gradPrimary,
                          borderRadius: BorderRadius.circular(12),
                        ),
                        child: Icon(f.icon,
                            color: Colors.white, size: 20),
                      ),
                      const SizedBox(height: 14),
                      Text(f.title, style: HPText.h3(size: 16)),
                      const SizedBox(height: 6),
                      Text(f.desc,
                          style: HPText.body(size: 13)),
                    ],
                  ),
                ),
              ))
                  .toList(),
            ),
          ],
        ),
      ),
    );
  }
}

class _FeatData {
  final IconData icon;
  final String title;
  final String desc;
  const _FeatData(this.icon, this.title, this.desc);
}

// ─────────────────────────────────────────────────────────────
// HOW IT WORKS SECTION
// ─────────────────────────────────────────────────────────────
class HowItWorksSection extends StatelessWidget {
  const HowItWorksSection({Key? key}) : super(key: key);

  static const _steps = [
    _StepData('01', Icons.content_paste_rounded, 'Paste AI Text',
        'Copy any AI-generated content — from ChatGPT, Gemini, Claude, or any other AI tool — and paste it into the input field.'),
    _StepData('02', Icons.bolt_rounded, 'Click Humanize',
        'Hit the Humanize button and let HumanizerPlus analyze the tone, structure, and patterns in your text.'),
    _StepData('03', Icons.psychology_rounded, 'AI Rewrites Naturally',
        'Our advanced AI rewrites your text with natural sentence variation, authentic vocabulary, and human-like flow.'),
    _StepData('04', Icons.copy_all_rounded, 'Copy the Result',
        'Review your humanized text and copy it to your clipboard with one click. Ready to use immediately.'),
  ];

  @override
  Widget build(BuildContext context) {
    final isMobile = Responsive.isMobile(context);

    return SectionWrapper(
      color: HP.bgLight,
      child: Column(
        children: [
          _SectionHeader(
            eyebrow: 'How It Works',
            title: 'Humanize AI Text in\nFour Simple Steps',
            subtitle: 'From paste to perfect — the entire process takes seconds.',
          ),
          const SizedBox(height: 72),
          isMobile
              ? _buildMobileSteps()
              : _buildDesktopSteps(),
        ],
      ),
    );
  }

  Widget _buildDesktopSteps() {
    return Row(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: List.generate(_steps.length * 2 - 1, (i) {
        if (i.isOdd) {
          // Arrow connector
          return Expanded(
            child: Padding(
              padding: const EdgeInsets.only(top: 36),
              child: ShaderMask(
                shaderCallback: (b) => HP.gradPrimary.createShader(b),
                child: const Icon(Icons.arrow_forward_rounded,
                    color: Colors.white, size: 28),
              ),
            ),
          );
        }
        final idx = i ~/ 2;
        return Expanded(flex: 3, child: _StepCard(data: _steps[idx]));
      }),
    );
  }

  Widget _buildMobileSteps() {
    return Column(
      children: List.generate(_steps.length * 2 - 1, (i) {
        if (i.isOdd) {
          return Padding(
            padding: const EdgeInsets.symmetric(vertical: 8),
            child: ShaderMask(
              shaderCallback: (b) => HP.gradPrimary.createShader(b),
              child: const Icon(Icons.arrow_downward_rounded,
                  color: Colors.white, size: 28),
            ),
          );
        }
        return _StepCard(data: _steps[i ~/ 2]);
      }),
    );
  }
}

class _StepData {
  final String num;
  final IconData icon;
  final String title;
  final String desc;
  const _StepData(this.num, this.icon, this.title, this.desc);
}

class _StepCard extends StatefulWidget {
  final _StepData data;
  const _StepCard({required this.data});

  @override
  State<_StepCard> createState() => _StepCardState();
}

class _StepCardState extends State<_StepCard> {
  bool _hovered = false;

  @override
  Widget build(BuildContext context) {
    return MouseRegion(
      onEnter: (_) => setState(() => _hovered = true),
      onExit: (_) => setState(() => _hovered = false),
      child: AnimatedContainer(
        duration: const Duration(milliseconds: 220),
        transform: Matrix4.translationValues(0, _hovered ? -6 : 0, 0),
        padding: const EdgeInsets.all(24),
        decoration: BoxDecoration(
          color: HP.bgCard,
          borderRadius: BorderRadius.circular(HP.r24),
          border: Border.all(
            color: _hovered ? HP.violet.withOpacity(0.35) : HP.border,
          ),
          boxShadow: _hovered
              ? [BoxShadow(color: HP.violet.withOpacity(0.12), blurRadius: 32)]
              : HP.cardShadow,
        ),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              children: [
                Container(
                  width: 40,
                  height: 40,
                  decoration: BoxDecoration(
                    gradient: HP.gradPrimary,
                    borderRadius: BorderRadius.circular(10),
                  ),
                  child: Icon(widget.data.icon,
                      color: Colors.white, size: 18),
                ),
                const Spacer(),
                Text(
                  widget.data.num,
                  style: TextStyle(
                    fontSize: 40,
                    fontWeight: FontWeight.w900,
                    color: HP.violet.withOpacity(0.12),
                    letterSpacing: -2,
                  ),
                ),
              ],
            ),
            const SizedBox(height: 16),
            Text(widget.data.title,
                style: HPText.h3(size: 17)),
            const SizedBox(height: 8),
            Text(widget.data.desc,
                style: HPText.body(size: 13)),
          ],
        ),
      ),
    );
  }
}

// ─────────────────────────────────────────────────────────────
// SHARED SECTION HEADER WIDGET
// ─────────────────────────────────────────────────────────────
class _SectionHeader extends StatelessWidget {
  final String eyebrow;
  final String title;
  final String subtitle;
  final bool dark;

  const _SectionHeader({
    required this.eyebrow,
    required this.title,
    required this.subtitle,
    this.dark = false,
  });

  @override
  Widget build(BuildContext context) {
    return Column(
      children: [
        SectionEyebrow(eyebrow, color: dark ? HP.violetLight : HP.violet),
        const SizedBox(height: 16),
        GradientText(
          title,
          style: HPText.h2(
            color: dark ? HP.textWhite : HP.textDark,
            size: Responsive.isMobile(context) ? 30 : 40,
          ),
          gradient: HP.gradPrimary,
        ),
        const SizedBox(height: 16),
        ConstrainedBox(
          constraints: const BoxConstraints(maxWidth: 540),
          child: Text(
            subtitle,
            textAlign: TextAlign.center,
            style: HPText.body(
              color: dark ? HP.textOnDark : HP.textMid,
              size: 16,
            ),
          ),
        ),
      ],
    );
  }
}


// ━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━
// SOURCE: sections_b.dart
// ━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━

// ─────────────────────────────────────────────────────────────
// WHY CHOOSE HUMANIZERPLUS SECTION
// ─────────────────────────────────────────────────────────────
class WhyChooseSection extends StatelessWidget {
  const WhyChooseSection({Key? key}) : super(key: key);

  static const _reasons = [
    _ReasonData(
      Icons.verified_rounded,
      'Truly Human Output',
      'Most AI rewriters just swap synonyms. HumanizerPlus restructures sentence logic, adjusts tone, and varies rhythm — producing text that genuinely reads as human-written.',
      HP.violet,
    ),
    _ReasonData(
      Icons.speed_rounded,
      'Built for Speed',
      'No account creation, no upload queue. Paste your text and hit humanize — results appear in seconds, every time.',
      HP.cyan,
    ),
    _ReasonData(
      Icons.security_rounded,
      'Zero Data Collection',
      'We don\'t store your text, sell your data, or track your usage. What you paste stays completely private.',
      Color(0xFF10B981),
    ),
    _ReasonData(
      Icons.tune_rounded,
      'Meaning Preserved',
      'Unlike basic paraphrasers, HumanizerPlus maintains your exact facts, structure, and intent — only the delivery changes.',
      Color(0xFFF59E0B),
    ),
    _ReasonData(
      Icons.devices_rounded,
      'Works Everywhere',
      'Desktop, tablet, or phone — the interface adapts perfectly to any screen size without losing functionality.',
      Color(0xFFEF4444),
    ),
    _ReasonData(
      Icons.money_off_rounded,
      'No Paywalls, Ever',
      'Competitors charge \$20–\$50/month for what we offer for free. HumanizerPlus is and always will be free to use.',
      HP.violetLight,
    ),
  ];

  @override
  Widget build(BuildContext context) {
    final isMobile = Responsive.isMobile(context);
    final isTablet = Responsive.isTablet(context);
    final cols = isMobile ? 1 : (isTablet ? 2 : 3);

    return Container(
      decoration: const BoxDecoration(gradient: HP.gradHero),
      child: SectionWrapper(
        color: Colors.transparent,
        child: Column(
          children: [
            _SectionHeader(
              eyebrow: 'Why Choose Us',
              title: 'Why HumanizerPlus\nBeats the Rest',
              subtitle: 'We built the tool we always wanted — fast, private, free, and genuinely effective.',
              dark: true,
            ),
            const SizedBox(height: 64),
            GridView.count(
              crossAxisCount: cols,
              shrinkWrap: true,
              physics: const NeverScrollableScrollPhysics(),
              crossAxisSpacing: 20,
              mainAxisSpacing: 20,
              childAspectRatio: isMobile ? 2.5 : (isTablet ? 1.6 : 1.5),
              children: _reasons
                  .map((r) => _ReasonCard(data: r))
                  .toList(),
            ),
          ],
        ),
      ),
    );
  }
}

class _ReasonData {
  final IconData icon;
  final String title;
  final String desc;
  final Color color;
  const _ReasonData(this.icon, this.title, this.desc, this.color);
}

class _ReasonCard extends StatefulWidget {
  final _ReasonData data;
  const _ReasonCard({required this.data});

  @override
  State<_ReasonCard> createState() => _ReasonCardState();
}

class _ReasonCardState extends State<_ReasonCard> {
  bool _hovered = false;

  @override
  Widget build(BuildContext context) {
    return MouseRegion(
      onEnter: (_) => setState(() => _hovered = true),
      onExit: (_) => setState(() => _hovered = false),
      child: AnimatedContainer(
        duration: const Duration(milliseconds: 220),
        transform: Matrix4.translationValues(0, _hovered ? -5 : 0, 0),
        padding: const EdgeInsets.all(24),
        decoration: BoxDecoration(
          color: _hovered
              ? Colors.white.withOpacity(0.08)
              : Colors.white.withOpacity(0.05),
          borderRadius: BorderRadius.circular(HP.r24),
          border: Border.all(
            color: _hovered
                ? widget.data.color.withOpacity(0.5)
                : Colors.white.withOpacity(0.1),
          ),
        ),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Container(
              width: 44,
              height: 44,
              decoration: BoxDecoration(
                color: widget.data.color.withOpacity(0.15),
                borderRadius: BorderRadius.circular(12),
                border: Border.all(
                    color: widget.data.color.withOpacity(0.3)),
              ),
              child: Icon(widget.data.icon,
                  color: widget.data.color, size: 20),
            ),
            const SizedBox(height: 14),
            Text(widget.data.title,
                style: HPText.h3(color: HP.textWhite, size: 16)),
            const SizedBox(height: 8),
            Expanded(
              child: Text(widget.data.desc,
                  style: HPText.body(color: HP.textOnDark, size: 13)),
            ),
          ],
        ),
      ),
    );
  }
}

// ─────────────────────────────────────────────────────────────
// WHO USES HUMANIZERPLUS SECTION
// ─────────────────────────────────────────────────────────────
class WhoUsesSection extends StatelessWidget {
  const WhoUsesSection({Key? key}) : super(key: key);

  static const _users = [
    _UserData(Icons.school_rounded, 'Students',
        'Improve AI-assisted essays and assignments to sound authentic and pass writing authenticity checks.', HP.violet),
    _UserData(Icons.science_rounded, 'Researchers',
        'Make academic writing more readable and engaging without losing technical precision.', HP.cyan),
    _UserData(Icons.create_rounded, 'Content Writers',
        'Produce blog posts, articles, and copy that feel genuinely written — not generated.', Color(0xFF10B981)),
    _UserData(Icons.business_center_rounded, 'Business',
        'Draft professional emails, reports, and proposals that communicate clearly and naturally.', Color(0xFFF59E0B)),
    _UserData(Icons.campaign_rounded, 'Marketing',
        'Create ad copy, social posts, and campaigns that connect with real audiences emotionally.', Color(0xFFEF4444)),
    _UserData(Icons.work_rounded, 'Freelancers',
        'Deliver polished client content faster while maintaining consistent quality and authenticity.', HP.violetLight),
  ];

  @override
  Widget build(BuildContext context) {
    final isMobile = Responsive.isMobile(context);
    final isTablet = Responsive.isTablet(context);
    final cols = isMobile ? 1 : (isTablet ? 2 : 3);

    return SectionWrapper(
      color: HP.bgSection,
      child: Column(
        children: [
          _SectionHeader(
            eyebrow: 'Who Uses It',
            title: 'Built for Everyone\nWho Writes',
            subtitle: 'Whether you\'re a student, creator, or business professional — HumanizerPlus fits your workflow.',
          ),
          const SizedBox(height: 64),
          GridView.count(
            crossAxisCount: cols,
            shrinkWrap: true,
            physics: const NeverScrollableScrollPhysics(),
            crossAxisSpacing: 20,
            mainAxisSpacing: 20,
            childAspectRatio: isMobile ? 2.8 : (isTablet ? 2.0 : 1.7),
            children: _users
                .map((u) => HoverCard(
              child: Padding(
                padding: const EdgeInsets.all(24),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Container(
                      width: 44,
                      height: 44,
                      decoration: BoxDecoration(
                        color: u.color.withOpacity(0.1),
                        borderRadius: BorderRadius.circular(12),
                      ),
                      child: Icon(u.icon,
                          color: u.color, size: 22),
                    ),
                    const SizedBox(height: 12),
                    Text(u.title,
                        style: HPText.h3(size: 16)),
                    const SizedBox(height: 6),
                    Expanded(
                      child: Text(u.desc,
                          style: HPText.body(size: 13)),
                    ),
                  ],
                ),
              ),
            ))
                .toList(),
          ),
        ],
      ),
    );
  }
}

class _UserData {
  final IconData icon;
  final String title;
  final String desc;
  final Color color;
  const _UserData(this.icon, this.title, this.desc, this.color);
}

// ─────────────────────────────────────────────────────────────
// FAQ SECTION
// ─────────────────────────────────────────────────────────────
class FAQSection extends StatelessWidget {
  const FAQSection({Key? key}) : super(key: key);

  static const _faqs = [
    _FAQData(
      'What is an AI Humanizer?',
      'An AI Humanizer is a tool that rewrites AI-generated text to make it sound more natural, human-like, and authentic. It adjusts the tone, structure, and vocabulary so the content no longer shows the repetitive patterns typical of AI writing.',
    ),
    _FAQData(
      'Is HumanizerPlus really free?',
      'Yes — HumanizerPlus is completely free to use. There are no hidden costs, no subscriptions, and no credit card required. You can humanize unlimited text at no charge.',
    ),
    _FAQData(
      'Can HumanizerPlus bypass AI detectors like Turnitin or GPTZero?',
      'HumanizerPlus is designed to produce text that reads naturally to both human readers and AI detection tools. While no tool can guarantee 100% bypass rates as detectors constantly evolve, our output consistently achieves high human-writing scores.',
    ),
    _FAQData(
      'Does HumanizerPlus store my text?',
      'No. We do not store, log, or share the text you submit. Your content is processed in memory and discarded immediately after you receive your result. Your privacy is fully protected.',
    ),
    _FAQData(
      'Will the original meaning of my text be changed?',
      'HumanizerPlus is specifically designed to preserve your original meaning. It rewrites the style and delivery of your text — not the facts, intent, or message. Your content stays accurate and faithful to the source.',
    ),
    _FAQData(
      'How long does it take to humanize text?',
      'Most texts are processed in under 5 seconds. Longer documents may take slightly more time, but HumanizerPlus is built for fast, responsive performance regardless of document length.',
    ),
    _FAQData(
      'What types of content can I humanize?',
      'HumanizerPlus works with any type of text: essays, blog posts, emails, reports, social media content, academic papers, marketing copy, and more. If it was written or assisted by an AI tool, HumanizerPlus can humanize it.',
    ),
    _FAQData(
      'Do I need to create an account?',
      'No account, sign-up, or registration is required. Simply open HumanizerPlus, paste your text, and start humanizing immediately. It\'s designed to be as frictionless as possible.',
    ),
    _FAQData(
      'Can I humanize .docx Word documents?',
      'Yes! HumanizerPlus supports .docx file uploads in addition to plain text input. Your document is processed in smart chunks to preserve formatting while humanizing all the text content.',
    ),
    _FAQData(
      'Is HumanizerPlus suitable for academic use?',
      'HumanizerPlus can help improve the naturalness and readability of AI-assisted writing. However, we always encourage users to follow their institution\'s academic integrity policies and use AI responsibly as a writing aid.',
    ),
  ];

  @override
  Widget build(BuildContext context) {
    return SectionWrapper(
      color: HP.bgLight,
      child: Column(
        children: [
          _SectionHeader(
            eyebrow: 'FAQ',
            title: 'Frequently Asked\nQuestions',
            subtitle: 'Everything you need to know about HumanizerPlus and AI text humanization.',
          ),
          const SizedBox(height: 56),
          ConstrainedBox(
            constraints: const BoxConstraints(maxWidth: 760),
            child: Column(
              children: _faqs
                  .map((f) => _FAQTile(data: f))
                  .toList(),
            ),
          ),
        ],
      ),
    );
  }
}

class _FAQData {
  final String q;
  final String a;
  const _FAQData(this.q, this.a);
}

class _FAQTile extends StatelessWidget {
  final _FAQData data;
  const _FAQTile({required this.data});

  @override
  Widget build(BuildContext context) {
    return Container(
      margin: const EdgeInsets.only(bottom: 12),
      decoration: BoxDecoration(
        color: HP.bgCard,
        borderRadius: BorderRadius.circular(HP.r16),
        border: Border.all(color: HP.border),
        boxShadow: HP.cardShadow,
      ),
      child: Theme(
        data: Theme.of(context).copyWith(
          dividerColor: Colors.transparent,
        ),
        child: ExpansionTile(
          tilePadding:
          const EdgeInsets.symmetric(horizontal: 24, vertical: 8),
          childrenPadding: const EdgeInsets.fromLTRB(24, 0, 24, 20),
          title: Text(
            data.q,
            style: HPText.h3(size: 15),
          ),
          iconColor: HP.violet,
          collapsedIconColor: HP.textMid,
          expandedCrossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(
              data.a,
              style: HPText.body(size: 14),
            ),
          ],
        ),
      ),
    );
  }
}

// ─────────────────────────────────────────────────────────────
// FINAL CTA SECTION
// ─────────────────────────────────────────────────────────────
class CTASection extends StatelessWidget {
  final VoidCallback onStartHumanizing;
  const CTASection({Key? key, required this.onStartHumanizing})
      : super(key: key);

  @override
  Widget build(BuildContext context) {
    return Container(
      decoration: const BoxDecoration(gradient: HP.gradHero),
      child: SectionWrapper(
        color: Colors.transparent,
        child: Stack(
          alignment: Alignment.center,
          children: [
            // Decorative glow
            Container(
              width: 600,
              height: 300,
              decoration: BoxDecoration(
                shape: BoxShape.circle,
                gradient: RadialGradient(
                  colors: [
                    HP.violet.withOpacity(0.18),
                    Colors.transparent,
                  ],
                ),
              ),
            ),

            Column(
              children: [
                Container(
                  padding: const EdgeInsets.symmetric(
                      horizontal: 16, vertical: 7),
                  decoration: BoxDecoration(
                    color: HP.violet.withOpacity(0.15),
                    borderRadius: BorderRadius.circular(20),
                    border: Border.all(
                        color: HP.violet.withOpacity(0.3)),
                  ),
                  child: Text(
                    '100% FREE • NO SIGN-UP REQUIRED',
                    style: HPText.label(
                        color: HP.violetLight, size: 11),
                  ),
                ),
                const SizedBox(height: 28),
                GradientText(
                  'Ready to Humanize\nYour AI Text?',
                  style: HPText.h2(
                    color: HP.textWhite,
                    size: Responsive.isMobile(context) ? 32 : 48,
                  ),
                  gradient: HP.gradPrimary,
                ),
                const SizedBox(height: 20),
                ConstrainedBox(
                  constraints: const BoxConstraints(maxWidth: 480),
                  child: Text(
                    'Join thousands of students, writers, and professionals who use HumanizerPlus to make their AI writing sound genuinely human — for free.',
                    textAlign: TextAlign.center,
                    style: HPText.body(
                        color: HP.textOnDark, size: 16),
                  ),
                ),
                const SizedBox(height: 40),
                PrimaryButton(
                  label: 'Start Humanizing Now',
                  onTap: onStartHumanizing,
                  icon: Icons.rocket_launch_rounded,
                  fontSize: 17,
                ),
                const SizedBox(height: 20),
                Text(
                  'Free forever • No account required • Instant results',
                  style: HPText.body(
                      color: HP.textLight, size: 13),
                ),
              ],
            ),
          ],
        ),
      ),
    );
  }
}

// ─────────────────────────────────────────────────────────────
// FOOTER SECTION
// ─────────────────────────────────────────────────────────────
class FooterSection extends StatelessWidget {
  const FooterSection({Key? key}) : super(key: key);

  @override
  Widget build(BuildContext context) {
    final isMobile = Responsive.isMobile(context);
    final hPad = Responsive.hPad(context);

    return Container(
      color: const Color(0xFF050510),
      padding: EdgeInsets.fromLTRB(hPad, 60, hPad, 32),
      child: Center(
        child: ConstrainedBox(
          constraints: const BoxConstraints(maxWidth: HP.maxWidth),
          child: Column(
            children: [
              isMobile
                  ? _buildMobileFooter()
                  : _buildDesktopFooter(),
              const SizedBox(height: 48),
              const Divider(color: Color(0xFF1A1A2E)),
              const SizedBox(height: 24),
              _buildBottom(),
            ],
          ),
        ),
      ),
    );
  }

  Widget _buildDesktopFooter() {
    return Row(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Expanded(flex: 3, child: _buildBrand()),
        const SizedBox(width: 80),
        Expanded(child: _buildLinkCol('Product', [
          'AI Humanizer', 'How It Works', 'Features', 'Pricing',
        ])),
        Expanded(child: _buildLinkCol('Company', [
          'About Us', 'Blog', 'Contact', 'Careers',
        ])),
        Expanded(child: _buildLinkCol('Legal', [
          'Privacy Policy', 'Terms of Service', 'Cookie Policy',
        ])),
      ],
    );
  }

  Widget _buildMobileFooter() {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        _buildBrand(),
        const SizedBox(height: 40),
        Row(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Expanded(child: _buildLinkCol('Product', [
              'AI Humanizer', 'How It Works', 'Features',
            ])),
            Expanded(child: _buildLinkCol('Legal', [
              'Privacy Policy', 'Terms of Service',
            ])),
          ],
        ),
      ],
    );
  }

  Widget _buildBrand() {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Row(
          mainAxisSize: MainAxisSize.min,
          children: [
            Container(
              width: 28,
              height: 28,
              decoration: BoxDecoration(
                gradient: HP.gradPrimary,
                borderRadius: BorderRadius.circular(7),
              ),
              child: const Icon(Icons.auto_awesome_rounded,
                  color: Colors.white, size: 15),
            ),
            const SizedBox(width: 8),
            ShaderMask(
              shaderCallback: (b) => HP.gradPrimary.createShader(b),
              child: const Text(
                'HumanizerPlus',
                style: TextStyle(
                  fontSize: 17,
                  fontWeight: FontWeight.w900,
                  color: Colors.white,
                ),
              ),
            ),
          ],
        ),
        const SizedBox(height: 16),
        const SizedBox(
          width: 280,
          child: Text(
            'The free AI Humanizer that makes AI-generated text sound natural, authentic, and human. Built for everyone.',
            style: TextStyle(
              color: Color(0xFF64748B),
              fontSize: 14,
              height: 1.7,
            ),
          ),
        ),
        const SizedBox(height: 24),
        // Social icons
        Row(
          children: [
            _SocialIcon(icon: Icons.alternate_email, label: 'Twitter'),
            const SizedBox(width: 12),
            _SocialIcon(icon: Icons.link_rounded, label: 'LinkedIn'),
            const SizedBox(width: 12),
            _SocialIcon(icon: Icons.code_rounded, label: 'GitHub'),
          ],
        ),
      ],
    );
  }

  Widget _buildLinkCol(String title, List<String> links) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          title,
          style: const TextStyle(
            color: Colors.white,
            fontSize: 14,
            fontWeight: FontWeight.w700,
          ),
        ),
        const SizedBox(height: 16),
        ...links.map((l) => Padding(
          padding: const EdgeInsets.only(bottom: 10),
          child: _FooterLink(label: l),
        )),
      ],
    );
  }

  Widget _buildBottom() {
    return Row(
      mainAxisAlignment: MainAxisAlignment.spaceBetween,
      children: [
        const Text(
          '© 2025 HumanizerPlus. All rights reserved.',
          style: TextStyle(color: Color(0xFF475569), fontSize: 13),
        ),
        Row(
          children: [
            _FooterLink(label: 'Privacy'),
            const SizedBox(width: 20),
            _FooterLink(label: 'Terms'),
            const SizedBox(width: 20),
            _FooterLink(label: 'Contact'),
          ],
        ),
      ],
    );
  }
}

class _FooterLink extends StatefulWidget {
  final String label;
  const _FooterLink({required this.label});

  @override
  State<_FooterLink> createState() => _FooterLinkState();
}

class _FooterLinkState extends State<_FooterLink> {
  bool _hovered = false;

  @override
  Widget build(BuildContext context) {
    return MouseRegion(
      onEnter: (_) => setState(() => _hovered = true),
      onExit: (_) => setState(() => _hovered = false),
      cursor: SystemMouseCursors.click,
      child: AnimatedDefaultTextStyle(
        duration: const Duration(milliseconds: 150),
        style: TextStyle(
          color: _hovered ? HP.violetLight : const Color(0xFF64748B),
          fontSize: 14,
        ),
        child: Text(widget.label),
      ),
    );
  }
}

class _SocialIcon extends StatefulWidget {
  final IconData icon;
  final String label;
  const _SocialIcon({required this.icon, required this.label});

  @override
  State<_SocialIcon> createState() => _SocialIconState();
}

class _SocialIconState extends State<_SocialIcon> {
  bool _hovered = false;

  @override
  Widget build(BuildContext context) {
    return MouseRegion(
      onEnter: (_) => setState(() => _hovered = true),
      onExit: (_) => setState(() => _hovered = false),
      cursor: SystemMouseCursors.click,
      child: AnimatedContainer(
        duration: const Duration(milliseconds: 200),
        width: 36,
        height: 36,
        decoration: BoxDecoration(
          color: _hovered
              ? HP.violet.withOpacity(0.2)
              : Colors.white.withOpacity(0.06),
          borderRadius: BorderRadius.circular(8),
          border: Border.all(
            color: _hovered
                ? HP.violet.withOpacity(0.4)
                : Colors.white.withOpacity(0.1),
          ),
        ),
        child: Icon(
          widget.icon,
          size: 16,
          color: _hovered ? HP.violetLight : const Color(0xFF64748B),
        ),
      ),
    );
  }
}


// ━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━
// SOURCE: homepage.dart
// ━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━

// ─────────────────────────────────────────────────────────────
// HOMEPAGE — HumanizerPlus
//
// Assembles all 11 landing page sections in order:
//  1. Navbar
//  2. Hero
//  3. Stats
//  4. What Is
//  5. Features
//  6. How It Works
//  7. Why Choose
//  8. Who Uses
//  9. FAQ
// 10. CTA
// 11. Footer
// ─────────────────────────────────────────────────────────────
class HomePage extends StatefulWidget {
  const HomePage({Key? key}) : super(key: key);

  @override
  State<HomePage> createState() => _HomePageState();
}

class _HomePageState extends State<HomePage> {
  final _scrollController = ScrollController();

  // GlobalKeys for smooth scroll-to-section from navbar
  final _keyHome = GlobalKey();
  final _keyFeatures = GlobalKey();
  final _keyHowItWorks = GlobalKey();
  final _keyFAQ = GlobalKey();
  final _keyContact = GlobalKey();

  void _navigateToApp() {
    // Navigate to the onboarding / humanizer screen
    Navigator.push(
      context,
      PageRouteBuilder(
        pageBuilder: (_, a, __) => const OnboardingScreen(),
        transitionsBuilder: (_, a, __, child) =>
            FadeTransition(opacity: a, child: child),
        transitionDuration: const Duration(milliseconds: 400),
      ),
    );
  }

  @override
  void dispose() {
    _scrollController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: HP.bgDark,
      body: Stack(
        children: [
          // ── Main scrollable content ──
          SingleChildScrollView(
            controller: _scrollController,
            child: Column(
              children: [
                // Spacer for transparent navbar
                const SizedBox(height: 0),

                // 1. Hero
                SizedBox(
                  key: _keyHome,
                  child: HeroSection(
                    onStartHumanizing: _navigateToApp,
                    onLearnMore: () {
                      final ctx = _keyFeatures.currentContext;
                      if (ctx != null) {
                        Scrollable.ensureVisible(
                          ctx,
                          duration: const Duration(milliseconds: 700),
                          curve: Curves.easeInOutCubic,
                        );
                      }
                    },
                  ),
                ),

                // 2. Stats
                const StatsSection(),

                // 3. What Is HumanizerPlus
                const WhatIsSection(),

                // 4. Features
                SizedBox(
                  key: _keyFeatures,
                  child: const FeaturesSection(),
                ),

                // 5. How It Works
                SizedBox(
                  key: _keyHowItWorks,
                  child: const HowItWorksSection(),
                ),

                // 6. Why Choose
                const WhyChooseSection(),

                // 7. Who Uses
                const WhoUsesSection(),

                // 8. FAQ
                SizedBox(
                  key: _keyFAQ,
                  child: const FAQSection(),
                ),

                // 9. Final CTA
                CTASection(onStartHumanizing: _navigateToApp),

                // 10. Footer
                SizedBox(
                  key: _keyContact,
                  child: const FooterSection(),
                ),
              ],
            ),
          ),

          // ── Sticky Navbar overlay ──
          Positioned(
            top: 0,
            left: 0,
            right: 0,
            child: HPNavbar(
              scrollController: _scrollController,
              onStartHumanizing: _navigateToApp,
              sectionKeys: [
                _keyHome,
                _keyFeatures,
                _keyHowItWorks,
                _keyFAQ,
                _keyContact,
              ],
            ),
          ),
        ],
      ),
    );
  }
}

