import 'dart:ui' as ui;

import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_svg/flutter_svg.dart';

import '../../core/theme.dart';
import '../../data/catalog/tmdb.dart';
import 'shell.dart';

/// ArkasTV boot screen: a restrained logo reveal with a warm amber light sweep.
class IntroScreen extends StatefulWidget {
  const IntroScreen({super.key});

  @override
  State<IntroScreen> createState() => _IntroScreenState();
}


class _IntroScreenState extends State<IntroScreen> with SingleTickerProviderStateMixin {
  late final AnimationController _controller = AnimationController(
    vsync: this,
    duration: const Duration(milliseconds: 2700),
    animationBehavior: AnimationBehavior.preserve,
  );
  bool _leaving = false;


  late final Animation<double> _logo = CurvedAnimation(
    parent: _controller,
    curve: const Interval(0.04, 0.48, curve: Curves.easeOutCubic),
  );
  late final Animation<double> _word = CurvedAnimation(
    parent: _controller,
    curve: const Interval(0.38, 0.68, curve: Curves.easeOutCubic),
  );
  late final Animation<double> _tag = CurvedAnimation(
    parent: _controller,
    curve: const Interval(0.58, 0.82, curve: Curves.easeOut),
  );
  late final Animation<double> _exit = CurvedAnimation(
    parent: _controller,
    curve: const Interval(0.90, 1.0, curve: Curves.easeInCubic),
  );

  @override
  void initState() {
    super.initState();
    HomeFeed.instance.warmUp();
    _controller.forward().whenComplete(_goHome);
  }

  void _goHome() {
    if (_leaving || !mounted) return;
    _leaving = true;
    Navigator.of(context).pushReplacement(PageRouteBuilder(
      transitionDuration: const Duration(milliseconds: 550),
      pageBuilder: (_, _, _) => const AppShell(),
      transitionsBuilder: (_, animation, _, child) {
        final transition = CurvedAnimation(parent: animation, curve: Curves.easeOutCubic);
        return FadeTransition(
          opacity: transition,
          child: ScaleTransition(
            scale: Tween(begin: 1.025, end: 1.0).animate(transition),
            child: child,
          ),
        );
      },
    ));
  }


  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }


  @override
  Widget build(BuildContext context) {
    final shortest = MediaQuery.sizeOf(context).shortestSide;
    final markSize = (shortest * .36).clamp(150.0, 260.0);
    final fontSize = (markSize * .22).clamp(32.0, 48.0);

    return Scaffold(
      backgroundColor: VyseColors.bg,
      body: CallbackShortcuts(
        bindings: {
          for (final key in [
            LogicalKeyboardKey.enter,
            LogicalKeyboardKey.numpadEnter,
            LogicalKeyboardKey.select,
            LogicalKeyboardKey.gameButtonA,
            LogicalKeyboardKey.space,
            LogicalKeyboardKey.escape,
            LogicalKeyboardKey.goBack,
            LogicalKeyboardKey.browserBack,
            LogicalKeyboardKey.gameButtonB,
          ])
            SingleActivator(key, includeRepeats: false): _goHome,
        },
        child: Focus(
          autofocus: true,
          skipTraversal: true,
          child: GestureDetector(
            behavior: HitTestBehavior.opaque,
            onTap: _goHome,
            child: AnimatedBuilder(
              animation: _controller,
              builder: (context, _) {
                final exit = _exit.value;
                final reveal = _logo.value;
                final sweep = ((_controller.value - .35) / .31).clamp(0.0, 1.0);

                return Opacity(
                  opacity: 1 - exit,
                  child: Transform.scale(
                    scale: 1 + exit * .045,
                    child: Center(
                      child: Column(
                        mainAxisSize: MainAxisSize.min,
                        children: [
                          Opacity(
                            opacity: reveal,
                            child: Transform.scale(
                              scale: .92 + .08 * reveal,
                              child: Stack(
                                alignment: Alignment.center,
                                children: [
                                  Container(
                                    width: markSize * .78,
                                    height: markSize * .78,
                                    decoration: BoxDecoration(
                                      shape: BoxShape.circle,
                                      boxShadow: [
                                        BoxShadow(
                                          color: VyseColors.accent.withValues(alpha: .12 * reveal),
                                          blurRadius: markSize * .35,
                                          spreadRadius: markSize * .03,
                                        ),
                                      ],
                                    ),
                                  ),
                                  SvgPicture.asset(
                                    'assets/brand/arkas_mark.svg',
                                    width: markSize,
                                    height: markSize,
                                    fit: BoxFit.contain,
                                  ),
                                  if (_controller.value > .35 && _controller.value < .66)
                                    ClipRect(
                                      child: Align(
                                        alignment: Alignment.centerLeft,
                                        widthFactor: sweep,
                                        child: SizedBox(
                                          width: markSize,
                                          height: markSize,
                                          child: ShaderMask(
                                            blendMode: BlendMode.srcATop,
                                            shaderCallback: (rect) => ui.LinearGradient(
                                              begin: Alignment.topLeft,
                                              end: Alignment.bottomRight,
                                              colors: const [
                                                Color(0x00FFFFFF),
                                                Color(0x66FFFFFF),
                                                Color(0x00FFFFFF),
                                              ],
                                              stops: const [.42, .5, .58],
                                              transform: _SweepShift(-rect.width + sweep * rect.width * 3),
                                            ).createShader(Offset.zero & rect.size),
                                            child: SvgPicture.asset(
                                              'assets/brand/arkas_mark.svg',
                                              width: markSize,
                                              height: markSize,
                                              fit: BoxFit.contain,
                                            ),
                                          ),
                                        ),
                                      ),
                                    ),
                                ],
                              ),
                            ),
                          ),
                          SizedBox(height: markSize * .13),
                          Opacity(
                            opacity: _word.value,
                            child: Transform.translate(
                              offset: Offset(0, 12 * (1 - _word.value)),
                              child: Text(
                                'ArkasTV',
                                style: TextStyle(
                                  fontSize: fontSize,
                                  fontWeight: FontWeight.w800,
                                  letterSpacing: -.7,
                                  color: VyseColors.text,
                                  shadows: [
                                    Shadow(
                                      color: VyseColors.accent.withValues(alpha: .24 * _word.value),
                                      blurRadius: 18,
                                    ),
                                  ],
                                ),
                              ),
                            ),
                          ),
                          const SizedBox(height: 13),
                          Opacity(
                            opacity: _tag.value,
                            child: Transform.translate(
                              offset: Offset(0, 5 * (1 - _tag.value)),
                              child: const _SpacedText('FIND YOUR NEXT OBSESSION', spacing: 3.0),
                            ),
                          ),
                        ],
                      ),
                    ),
                  ),
                );
              },
            ),
          ),
        ),
      ),
    );
  }
}


class _SweepShift extends ui.GradientTransform {
  const _SweepShift(this.dx);
  final double dx;


  @override
  Matrix4 transform(Rect bounds, {TextDirection? textDirection}) => Matrix4.translationValues(dx, 0, 0);
}


class _SpacedText extends StatelessWidget {
  const _SpacedText(this.text, {required this.spacing});
  final String text;
  final double spacing;


  @override
  Widget build(BuildContext context) => Padding(
    padding: EdgeInsets.only(left: spacing),
    child: Text(
      text,
      style: TextStyle(
        color: VyseColors.textFaint,
        fontSize: 11.5,
        letterSpacing: spacing,
        fontWeight: FontWeight.w600,
      ),
    ),
  );
}
