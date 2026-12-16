import 'dart:math';

import 'package:strung/features/onboarding/presentation/views/onboarding_screen.dart';
import 'package:strung/gen/assets.gen.dart';
import 'package:strung/global/routes/app_router.dart';
import 'package:strung/global/theme/colors.dart';
import 'package:strung/global/util/extensions/context_extension.dart';
import 'package:auto_route/auto_route.dart';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_svg/flutter_svg.dart';

/// Slides the logo in, then the word out, and grows the mammoth from the middle
/// until it is the green background of the first onboarding slide.
@RoutePage()
class SplashScreen extends StatefulWidget {
  const SplashScreen({super.key});

  static const duration = Duration(milliseconds: 1850);

  /// Finishes when the app's first frame can be seen.
  @visibleForTesting
  static Future<void> Function() waitUntilOnScreen = () =>
      WidgetsBinding.instance.waitUntilFirstFrameRasterized;

  @override
  State<SplashScreen> createState() => _SplashScreenState();
}

class _SplashScreenState extends State<SplashScreen>
    with SingleTickerProviderStateMixin {
  /// The size of the logo artwork, and where its word starts.
  static const _artwork = Size(281.0, 58.7779);
  static const _wordLeft = 88.0;

  /// The middle of the mammoth, and how far it is solid green in every
  /// direction. In the artwork's units.
  static const _middle = Offset(37.8, 26.7);
  static const _solidReach = 15.0;

  late final AnimationController _controller;
  late final Animation<double> _arriving;
  late final Animation<double> _parting;
  late final Animation<double> _growing;
  var _hasStarted = false;

  @override
  void initState() {
    super.initState();
    _controller = AnimationController(
      vsync: this,
      duration: SplashScreen.duration,
      // Otherwise the splash is cut short when the phone reduces motion.
      animationBehavior: AnimationBehavior.preserve,
    );
    // iOS is still fading out its launch screen before this.
    _arriving = _buildStep(from: 250, to: 700, curve: Curves.easeOutCubic);
    _parting = _buildStep(from: 1100, to: 1450, curve: Curves.easeInOutCubic);
    _growing = _buildStep(from: 1400, to: 1850, curve: Curves.easeIn);
  }

  /// Part of the animation, between two times in milliseconds.
  Animation<double> _buildStep({
    required int from,
    required int to,
    required Curve curve,
  }) {
    final total = SplashScreen.duration.inMilliseconds;
    return CurvedAnimation(
      parent: _controller,
      curve: Interval(from / total, to / total, curve: curve),
    );
  }

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    // So the first slide's picture fades in along with its text.
    OnboardingScreen.precacheFirstSlide(context);

    if (_hasStarted) return;
    _hasStarted = true;
    _play();
  }

  Future<void> _play() async {
    // Waits for the logo and the screen, or the entrance could be missed.
    try {
      await Future.wait([
        for (final image in [Assets.images.logoMark, Assets.images.logoWord])
          SvgAssetLoader(image.path).loadBytes(context),
      ]);
    } catch (_) {
      // Onboarding should still open without the logo.
    }
    await SplashScreen.waitUntilOnScreen();
    if (!mounted) return;

    await _controller.forward();
    if (mounted) context.router.replace(const OnboardingRoute());
  }

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final width = context.eqW(_artwork.width);
    final word = Assets.images.logoWord.svg(
      width: width,
      excludeFromSemantics: true,
    );
    final mark = Assets.images.logoMark.svg(
      width: width,
      semanticsLabel: 'Strung',
    );

    return AnnotatedRegion<SystemUiOverlayStyle>(
      value: SystemUiOverlayStyle.dark,
      child: Scaffold(
        backgroundColor: AppColors.white,
        body: Center(
          child: MediaQuery.disableAnimationsOf(context)
              ? Stack(children: [word, mark])
              : AnimatedBuilder(
                  animation: _controller,
                  builder: (context, _) => _buildLogo(context, word, mark),
                ),
        ),
      ),
    );
  }

  Widget _buildLogo(BuildContext context, Widget word, Widget mark) {
    final screen = MediaQuery.sizeOf(context);
    final unit = context.eqW(1.0);
    // From resting in the middle to just past either edge of the screen.
    final toEdge = (screen.width + _artwork.width * unit) / 2;
    final toCenter = (_artwork.center(Offset.zero) - _middle) * unit;
    final fullScale = screen.longestSide / 2 / (_solidReach * unit);

    return Transform.translate(
      offset: Offset(-toEdge * (1 - _arriving.value), 0.0),
      child: Stack(
        children: [
          Transform.translate(
            offset: Offset((toEdge - _wordLeft * unit) * _parting.value, 0.0),
            child: word,
          ),
          Transform.translate(
            offset: toCenter * _parting.value,
            child: Transform.scale(
              // Multiplying, rather than adding, makes the growth look steady.
              scale: pow(fullScale, _growing.value).toDouble(),
              alignment: Alignment(
                _middle.dx / _artwork.width * 2 - 1,
                _middle.dy / _artwork.height * 2 - 1,
              ),
              child: mark,
            ),
          ),
        ],
      ),
    );
  }
}
