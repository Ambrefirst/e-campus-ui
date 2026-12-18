import 'dart:ui';
import 'package:flutter/material.dart';

class EcampusColors {
  static const Color paper = Color(0xFFF4F0E6);
  static const Color surface = Color(0xFFFFFEFA);
  static const Color white = Colors.white;
  static const Color ink = Color(0xFF202B39);
  static const Color muted = Color(0xFF78818B);
  static const Color line = Color(0xFFE8E3D9);
  static const Color wine = Color(0xFF762638);
  static const Color wineDeep = Color(0xFF56202D);
  static const Color wineSoft = Color(0xFFF8EFEF);
  static const Color gold = Color(0xFFB3945B);
  static const Color goldSoft = Color(0xFFF3EDDF);
  static const Color green = Color(0xFF567363);
  static const Color greenSoft = Color(0xFFEAF0EB);
  static const Color blue = Color(0xFF466C88);
  static const Color blueSoft = Color(0xFFEAF1F5);
  static const Color redBadge = Color(0xFFA93A49);
}

class GlassContainer extends StatelessWidget {
  final Widget child;
  final EdgeInsetsGeometry? padding;
  final EdgeInsetsGeometry? margin;
  final double borderRadius;
  final double blur;
  final Color? color;
  final Color? borderColor;

  const GlassContainer({
    super.key,
    required this.child,
    this.padding,
    this.margin,
    this.borderRadius = 16,
    this.blur = 16,
    this.color,
    this.borderColor,
  });

  @override
  Widget build(BuildContext context) {
    final glassColor = color ?? Colors.white.withValues(alpha: 0.75);
    final borderCol = borderColor ?? Colors.white.withValues(alpha: 0.8);

    return Container(
      margin: margin,
      child: ClipRRect(
        borderRadius: BorderRadius.circular(borderRadius),
        child: BackdropFilter(
          filter: ImageFilter.blur(sigmaX: blur, sigmaY: blur),
          child: Container(
            padding: padding,
            decoration: BoxDecoration(
              color: glassColor,
              borderRadius: BorderRadius.circular(borderRadius),
              border: Border.all(color: borderCol, width: 1.5),
              boxShadow: [
                BoxShadow(
                  color: EcampusColors.wineDeep.withValues(alpha: 0.06),
                  blurRadius: 20,
                  offset: const Offset(0, 8),
                ),
              ],
            ),
            child: child,
          ),
        ),
      ),
    );
  }
}

class AnimatedFadeSlide extends StatefulWidget {
  final Widget child;
  final Duration duration;
  final double offset;

  const AnimatedFadeSlide({
    super.key,
    required this.child,
    this.duration = const Duration(milliseconds: 350),
    this.offset = 0.05,
  });

  @override
  State<AnimatedFadeSlide> createState() => _AnimatedFadeSlideState();
}

class _AnimatedFadeSlideState extends State<AnimatedFadeSlide> with SingleTickerProviderStateMixin {
  late AnimationController _controller;
  late Animation<double> _fadeAnim;
  late Animation<Offset> _slideAnim;

  @override
  void initState() {
    super.initState();
    _controller = AnimationController(vsync: this, duration: widget.duration);
    _fadeAnim = CurvedAnimation(parent: _controller, curve: Curves.easeOut);
    _slideAnim = Tween<Offset>(
      begin: Offset(0, widget.offset),
      end: Offset.zero,
    ).animate(CurvedAnimation(parent: _controller, curve: Curves.easeOutCubic));

    _controller.forward();
  }

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return FadeTransition(
      opacity: _fadeAnim,
      child: SlideTransition(
        position: _slideAnim,
        child: widget.child,
      ),
    );
  }
}

void showFacebookToast(BuildContext context, {required String text, required VoidCallback onActionTap}) {
  OverlayEntry? entry;
  entry = OverlayEntry(
    builder: (context) {
      return Positioned(
        top: 65,
        left: 16,
        right: 16,
        child: Material(
          color: Colors.transparent,
          child: AnimatedFadeSlide(
            duration: const Duration(milliseconds: 250),
            child: Container(
              padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 12),
              decoration: BoxDecoration(
                color: const Color(0xFF1E1E1E),
                borderRadius: BorderRadius.circular(25),
                boxShadow: [
                  BoxShadow(
                    color: Colors.black.withValues(alpha: 0.35),
                    blurRadius: 18,
                    offset: const Offset(0, 6),
                  ),
                ],
              ),
              child: Row(
                children: [
                  const Icon(Icons.bookmark_rounded, color: Colors.white, size: 20),
                  const SizedBox(width: 10),
                  Text(text, style: const TextStyle(color: Colors.white, fontSize: 13, fontWeight: FontWeight.bold)),
                  const Spacer(),
                  GestureDetector(
                    onTap: () {
                      entry?.remove();
                      onActionTap();
                    },
                    child: const Text('Voir', style: TextStyle(color: Color(0xFF4A90E2), fontSize: 13, fontWeight: FontWeight.bold)),
                  ),
                ],
              ),
            ),
          ),
        ),
      );
    },
  );

  Overlay.of(context).insert(entry);
  Future.delayed(const Duration(seconds: 3), () {
    if (entry != null && entry.mounted) {
      entry.remove();
    }
  });
}

class EcampusTheme {
  static ThemeData get lightTheme {
    return ThemeData(
      useMaterial3: true,
      scaffoldBackgroundColor: EcampusColors.paper,
      colorScheme: ColorScheme.fromSeed(
        seedColor: EcampusColors.wine,
        primary: EcampusColors.wine,
        surface: EcampusColors.surface,
      ),
      fontFamily: 'Segoe UI',
    );
  }
}
