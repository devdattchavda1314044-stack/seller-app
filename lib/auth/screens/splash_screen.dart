import 'dart:async';

import 'package:flutter/material.dart';

import '../../core/theme/app_colors.dart';
import 'login_screen.dart';

/// Opens like a shop: the awning rolls down, the name lights up, and the bar
/// fills while the app gets ready.
class SplashScreen extends StatefulWidget {
  const SplashScreen({super.key});

  static const Duration duration = Duration(milliseconds: 2400);

  @override
  State<SplashScreen> createState() => _SplashScreenState();
}

class _SplashScreenState extends State<SplashScreen>
    with SingleTickerProviderStateMixin {
  late final AnimationController _controller = AnimationController(
    vsync: this,
    duration: SplashScreen.duration,
  );

  Animation<double> _part(double from, double to, Curve curve) =>
      CurvedAnimation(
        parent: _controller,
        curve: Interval(from, to, curve: curve),
      );

  late final Animation<double> _awning = _part(0, 0.38, Curves.easeOutBack);
  late final Animation<double> _logo = _part(0.2, 0.5, Curves.easeOutCubic);
  late final Animation<double> _badge = _part(0.4, 0.62, Curves.easeOutBack);
  late final Animation<double> _tagline = _part(0.5, 0.72, Curves.easeOut);
  late final Animation<double> _bar = _part(0.15, 1, Curves.easeInOut);

  late final Timer _leave;

  @override
  void initState() {
    super.initState();
    _controller.forward();
    _leave = Timer(SplashScreen.duration, _openLogin);
  }

  @override
  void dispose() {
    _leave.cancel();
    _controller.dispose();
    super.dispose();
  }

  void _openLogin() {
    Navigator.of(context).pushReplacement(
      PageRouteBuilder<void>(
        pageBuilder: (_, _, _) => const LoginScreen(),
        transitionsBuilder: (_, animation, _, child) =>
            FadeTransition(opacity: animation, child: child),
        transitionDuration: const Duration(milliseconds: 400),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final double awningHeight =
        MediaQuery.paddingOf(context).top +
        (MediaQuery.sizeOf(context).height * 0.13).clamp(64, 130);
    return Scaffold(
      backgroundColor: Colors.white,
      body: AnimatedBuilder(
        animation: _controller,
        builder: (context, _) => Stack(
          children: [
            Positioned(
              top: 0,
              left: 0,
              right: 0,
              height: awningHeight,
              child: CustomPaint(painter: _AwningPainter(_awning.value)),
            ),
            Center(
              child: Column(
                mainAxisSize: MainAxisSize.min,
                children: [
                  Opacity(
                    opacity: _logo.value,
                    child: Transform.translate(
                      offset: Offset(0, 28 * (1 - _logo.value)),
                      child: Image.asset(
                        'assets/images/logo.png',
                        width: 140,
                        filterQuality: FilterQuality.medium,
                        semanticLabel: 'UDUR',
                      ),
                    ),
                  ),
                  const SizedBox(height: 16),
                  Transform.scale(
                    scale: _badge.value,
                    child: Container(
                      padding: const EdgeInsets.symmetric(
                        horizontal: 16,
                        vertical: 5,
                      ),
                      decoration: BoxDecoration(
                        color: AppColors.primary,
                        borderRadius: BorderRadius.circular(6),
                      ),
                      child: const Text(
                        'SELLER',
                        style: TextStyle(
                          fontSize: 14,
                          fontWeight: FontWeight.w700,
                          letterSpacing: 4,
                          color: Colors.white,
                        ),
                      ),
                    ),
                  ),
                  const SizedBox(height: 18),
                  Opacity(
                    opacity: _tagline.value,
                    child: const Text(
                      'Your shop, open to everyone',
                      textAlign: TextAlign.center,
                      style: TextStyle(
                        fontSize: 14,
                        color: AppColors.secondaryText,
                      ),
                    ),
                  ),
                ],
              ),
            ),
            Align(
              alignment: const Alignment(0, 0.86),
              child: SizedBox(
                width: 120,
                child: LinearProgressIndicator(
                  value: _bar.value,
                  minHeight: 4,
                  borderRadius: BorderRadius.circular(2),
                  color: AppColors.primary,
                  backgroundColor: const Color(0xFFE5EBFB),
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}

/// A striped shop awning with a scalloped edge, rolled down by [open].
class _AwningPainter extends CustomPainter {
  const _AwningPainter(this.open);

  /// 0 is rolled up, 1 is down; a little more while it bounces.
  final double open;

  static const int _stripes = 9;

  @override
  void paint(Canvas canvas, Size size) {
    if (open <= 0) return;
    final double width = size.width / _stripes;
    final double radius = width / 2;
    final double bottom = size.height * open - radius;

    Path stripe(int i) => Path()
      ..moveTo(i * width, -1)
      ..lineTo(i * width, bottom)
      ..arcToPoint(
        Offset((i + 1) * width, bottom),
        radius: Radius.circular(radius),
        clockwise: false,
      )
      ..lineTo((i + 1) * width, -1)
      ..close();

    final Path whole = Path();
    for (int i = 0; i < _stripes; i++) {
      whole.addPath(stripe(i), Offset.zero);
    }
    canvas.drawShadow(whole, const Color(0x801F4ED8), 6, true);
    for (int i = 0; i < _stripes; i++) {
      canvas.drawPath(
        stripe(i),
        Paint()..color = i.isEven ? AppColors.primary : Colors.white,
      );
    }
  }

  @override
  bool shouldRepaint(_AwningPainter oldDelegate) => oldDelegate.open != open;
}
