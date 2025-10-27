import 'package:flutter/material.dart';

class SplashTextWidget extends StatefulWidget {
  const SplashTextWidget({super.key});

  @override
  State<SplashTextWidget> createState() => _SplashTextWidgetState();
}

class _SplashTextWidgetState extends State<SplashTextWidget>
    with SingleTickerProviderStateMixin {
  late AnimationController _controller;

  @override
  void initState() {
    super.initState();
    _controller = AnimationController(
      vsync: this,
      duration: const Duration(seconds: 3),
    )..repeat(reverse: true); // shimmer loop
  }

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return AnimatedBuilder(
      animation: _controller,
      builder: (context, child) {
        // 👇 Animate gradient offset for shimmer effect
        final gradient = LinearGradient(
          colors: const [
            Color(0xFF00B4DB),
            Color(0xFF0083B0),
            Color(0xFF00B4DB),
          ],
          begin: Alignment(-1 + _controller.value * 2, -1),
          end: Alignment(1 - _controller.value * 2, 1),
        );

        return Opacity(
          opacity: 0.8 + (_controller.value * 0.2),
          child: Transform.scale(
            scale: 0.98 + (_controller.value * 0.04),
            child: ShaderMask(
              shaderCallback: (bounds) => gradient.createShader(bounds),
              child: Center(
                child: RichText(
                  textAlign: TextAlign.center,
                  text: TextSpan(
                    children: [
                      TextSpan(
                        text: 'Filter Selfi ',
                        style: TextStyle(
                          color: Colors.white,
                          fontSize: 26,
                          fontWeight: FontWeight.w700,
                          letterSpacing: 1.2,
                          shadows: [
                            Shadow(
                              offset: const Offset(2, 2),
                              blurRadius: 5,
                              color: Colors.black.withOpacity(0.4),
                            ),
                          ],
                          decoration: TextDecoration.none,
                        ),
                      ),
                      TextSpan(
                        text: '& ',
                        style: TextStyle(
                          color: Colors.white,
                          fontSize: 22,
                          fontWeight: FontWeight.w600,
                          shadows: [
                            Shadow(
                              offset: const Offset(2, 2),
                              blurRadius: 5,
                              color: Colors.black.withOpacity(0.4),
                            ),
                          ],
                          decoration: TextDecoration.none,
                        ),
                      ),
                      TextSpan(
                        text: 'Camera Recorder\n',
                        style: TextStyle(
                          color: Colors.white,
                          fontSize: 24,
                          fontWeight: FontWeight.w600,
                          shadows: [
                            Shadow(
                              offset: const Offset(2, 2),
                              blurRadius: 5,
                              color: Colors.black.withOpacity(0.4),
                            ),
                          ],
                          decoration: TextDecoration.none,
                        ),
                      ),
                      TextSpan(
                        text: 'App loading, Please Wait!',
                        style: TextStyle(
                          color: Colors.grey.shade300,
                          fontSize: 15,
                          fontWeight: FontWeight.w400,
                          shadows: [
                            Shadow(
                              offset: const Offset(1, 1),
                              blurRadius: 3,
                              color: Colors.black.withOpacity(0.3),
                            ),
                          ],
                          decoration: TextDecoration.none,
                        ),
                      ),
                    ],
                  ),
                ),
              ),
            ),
          ),
        );
      },
    );
  }
}
