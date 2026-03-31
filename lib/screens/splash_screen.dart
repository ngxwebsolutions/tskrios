import 'package:flutter/material.dart';
import '../services/auth_service.dart';
import 'pin_screen.dart';

class SplashScreen extends StatefulWidget {
  const SplashScreen({super.key});

  @override
  State<SplashScreen> createState() => _SplashScreenState();
}

class _SplashScreenState extends State<SplashScreen>
    with TickerProviderStateMixin {
  late AnimationController _morphController;
  late AnimationController _textController;
  late AnimationController _dotsController;

  late Animation<double> _scaleAnim;
  late Animation<double> _rotateAnim;
  late Animation<double> _iconOpacity;
  late Animation<double> _titleOpacity;
  late Animation<double> _titleSpacing;
  late Animation<double> _taglineOpacity;
  late Animation<double> _dotsOpacity;

  @override
  void initState() {
    super.initState();

    _morphController = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 2400),
    );

    _textController = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 2400),
    );

    _dotsController = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 800),
    )..repeat(reverse: true);

    _scaleAnim = TweenSequence([
      TweenSequenceItem(tween: Tween(begin: 0.7, end: 1.05), weight: 20),
      TweenSequenceItem(tween: Tween(begin: 1.05, end: 1.0), weight: 20),
      TweenSequenceItem(tween: Tween(begin: 1.0, end: 1.08), weight: 20),
      TweenSequenceItem(tween: Tween(begin: 1.08, end: 0.95), weight: 20),
      TweenSequenceItem(tween: Tween(begin: 0.95, end: 1.0), weight: 20),
    ]).animate(CurvedAnimation(parent: _morphController, curve: Curves.easeInOut));

    _rotateAnim = TweenSequence([
      TweenSequenceItem(tween: Tween(begin: 0.0, end: 0.0), weight: 20),
      TweenSequenceItem(tween: Tween(begin: 0.0, end: 0.785), weight: 20),
      TweenSequenceItem(tween: Tween(begin: 0.785, end: 0.175), weight: 20),
      TweenSequenceItem(tween: Tween(begin: 0.175, end: 0.0), weight: 20),
      TweenSequenceItem(tween: Tween(begin: 0.0, end: 0.0), weight: 20),
    ]).animate(CurvedAnimation(parent: _morphController, curve: Curves.easeInOut));

    _iconOpacity = TweenSequence([
      TweenSequenceItem(tween: Tween(begin: 0.0, end: 0.0), weight: 30),
      TweenSequenceItem(tween: Tween(begin: 0.0, end: 1.0), weight: 40),
      TweenSequenceItem(tween: Tween(begin: 1.0, end: 1.0), weight: 30),
    ]).animate(_morphController);

    _titleOpacity = TweenSequence([
      TweenSequenceItem(tween: Tween(begin: 0.0, end: 0.0), weight: 50),
      TweenSequenceItem(tween: Tween(begin: 0.0, end: 1.0), weight: 30),
      TweenSequenceItem(tween: Tween(begin: 1.0, end: 1.0), weight: 20),
    ]).animate(_textController);

    _titleSpacing = TweenSequence([
      TweenSequenceItem(tween: Tween(begin: 0.3, end: 0.3), weight: 50),
      TweenSequenceItem(tween: Tween(begin: 0.3, end: 0.08), weight: 30),
      TweenSequenceItem(tween: Tween(begin: 0.08, end: 0.05), weight: 20),
    ]).animate(CurvedAnimation(parent: _textController, curve: Curves.easeOut));

    _taglineOpacity = TweenSequence([
      TweenSequenceItem(tween: Tween(begin: 0.0, end: 0.0), weight: 65),
      TweenSequenceItem(tween: Tween(begin: 0.0, end: 1.0), weight: 35),
    ]).animate(_textController);

    _dotsOpacity = TweenSequence([
      TweenSequenceItem(tween: Tween(begin: 0.0, end: 0.0), weight: 60),
      TweenSequenceItem(tween: Tween(begin: 0.0, end: 1.0), weight: 40),
    ]).animate(_textController);

    _morphController.forward();
    _textController.forward();

    Future.delayed(const Duration(milliseconds: 2800), _navigateNext);
  }

  Future<void> _navigateNext() async {
    final pinSet = await AuthService.isPinSet();
    if (!mounted) return;
    Navigator.of(context).pushReplacement(
      PageRouteBuilder(
        pageBuilder: (_, __, ___) => PinScreen(isSetup: !pinSet),
        transitionsBuilder: (_, anim, __, child) =>
            FadeTransition(opacity: anim, child: child),
        transitionDuration: const Duration(milliseconds: 400),
      ),
    );
  }

  @override
  void dispose() {
    _morphController.dispose();
    _textController.dispose();
    _dotsController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: Container(
        decoration: const BoxDecoration(
          gradient: LinearGradient(
            begin: Alignment.topLeft,
            end: Alignment.bottomRight,
            stops: [0.0, 0.6, 1.0],
            colors: [
              Color(0xFF6B21A8),
              Color(0xFF9333EA),
              Color(0xFFA855F7),
            ],
          ),
        ),
        child: Stack(
          alignment: Alignment.center,
          children: [
            Column(
              mainAxisAlignment: MainAxisAlignment.center,
              children: [
                AnimatedBuilder(
                  animation: _morphController,
                  builder: (_, __) => Transform.rotate(
                    angle: _rotateAnim.value,
                    child: Transform.scale(
                      scale: _scaleAnim.value,
                      child: _MorphContainer(
                        progress: _morphController.value,
                        child: Opacity(
                          opacity: _iconOpacity.value,
                          child: const Icon(
                            Icons.task_alt,
                            size: 52,
                            color: Colors.white,
                          ),
                        ),
                      ),
                    ),
                  ),
                ),
                const SizedBox(height: 32),
                AnimatedBuilder(
                  animation: _textController,
                  builder: (_, __) => Column(
                    children: [
                      Opacity(
                        opacity: _titleOpacity.value,
                        child: Text(
                          'Tasker',
                          style: TextStyle(
                            fontSize: 38,
                            fontWeight: FontWeight.w800,
                            color: Colors.white,
                            letterSpacing: _titleSpacing.value * 38,
                          ),
                        ),
                      ),
                      const SizedBox(height: 8),
                      Opacity(
                        opacity: _taglineOpacity.value,
                        child: const Text(
                          'Your trusted service marketplace',
                          style: TextStyle(
                            fontSize: 14,
                            color: Color(0xA6FFFFFF),
                          ),
                        ),
                      ),
                    ],
                  ),
                ),
              ],
            ),
            Positioned(
              bottom: 60,
              child: AnimatedBuilder(
                animation: Listenable.merge([_textController, _dotsController]),
                builder: (_, __) => Opacity(
                  opacity: _dotsOpacity.value,
                  child: Row(
                    mainAxisSize: MainAxisSize.min,
                    children: List.generate(3, (i) {
                      final delay = i * 0.2;
                      final t = ((_dotsController.value - delay) % 1.0).clamp(0.0, 1.0);
                      final pulse = (t < 0.5 ? t * 2 : (1 - t) * 2);
                      return Container(
                        margin: const EdgeInsets.symmetric(horizontal: 4),
                        width: 8,
                        height: 8,
                        decoration: BoxDecoration(
                          shape: BoxShape.circle,
                          color: Color.lerp(
                            const Color(0x4DFFFFFF),
                            const Color(0xE6FFFFFF),
                            pulse,
                          ),
                        ),
                      );
                    }),
                  ),
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}

class _MorphContainer extends StatelessWidget {
  final double progress;
  final Widget child;

  const _MorphContainer({required this.progress, required this.child});

  BorderRadius _getBorderRadius() {
    if (progress < 0.2) {
      return BorderRadius.circular(50);
    } else if (progress < 0.4) {
      final t = (progress - 0.2) / 0.2;
      return BorderRadius.circular(lerpDouble(50, 8, t)!);
    } else if (progress < 0.6) {
      final t = (progress - 0.4) / 0.2;
      return BorderRadius.only(
        topLeft: Radius.circular(lerpDouble(8, 40, t)!),
        topRight: Radius.circular(lerpDouble(8, 60, t)!),
        bottomLeft: Radius.circular(lerpDouble(8, 70, t)!),
        bottomRight: Radius.circular(lerpDouble(8, 30, t)!),
      );
    } else if (progress < 0.8) {
      final t = (progress - 0.6) / 0.2;
      return BorderRadius.circular(lerpDouble(40, 16, t)!);
    } else {
      final t = (progress - 0.8) / 0.2;
      return BorderRadius.circular(lerpDouble(16, 24, t)!);
    }
  }

  @override
  Widget build(BuildContext context) {
    return AnimatedContainer(
      duration: Duration.zero,
      width: 100,
      height: 100,
      decoration: BoxDecoration(
        color: const Color(0x33FFFFFF),
        borderRadius: _getBorderRadius(),
        boxShadow: [
          BoxShadow(
            color: const Color(0xFF6B21A8).withOpacity(0.3 * progress),
            blurRadius: 40 * progress,
            spreadRadius: 20 * progress,
          ),
        ],
      ),
      child: Center(child: child),
    );
  }
}

double? lerpDouble(double a, double b, double t) => a + (b - a) * t;
