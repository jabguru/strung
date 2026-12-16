import 'dart:math';

import 'package:auto_route/auto_route.dart';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:strung/features/onboarding/presentation/widgets/onboarding_page_indicator.dart';
import 'package:strung/features/onboarding/presentation/widgets/onboarding_slide.dart';
import 'package:strung/gen/assets.gen.dart';
import 'package:strung/global/routes/app_router.dart';
import 'package:strung/global/theme/colors.dart';
import 'package:strung/global/util/extensions/context_extension.dart';
import 'package:strung/global/widgets/app_button.dart';
import 'package:strung/global/widgets/space.dart';

@RoutePage()
class OnboardingScreen extends StatefulWidget {
  const OnboardingScreen({super.key});

  /// Loads the first slide's picture, so it is ready when the screen opens.
  static Future<void> precacheFirstSlide(BuildContext context) {
    final slide = _OnboardingScreenState._slides.first;
    return precacheImage(
      OnboardingSlide.illustration(context, slide.image, slide.imageRect),
      context,
    );
  }

  @override
  State<OnboardingScreen> createState() => _OnboardingScreenState();
}

class _OnboardingScreenState extends State<OnboardingScreen> {
  static final _slides = [
    _SlideData(
      image: Assets.images.onboardingSkates,
      imageRect: const Rect.fromLTWH(-21.01, -39.4, 432.74, 473.52),
      headline: 'Move money\nwithout the hassle.',
      headlineColor: AppColors.white,
      statusBarStyle: SystemUiOverlayStyle.dark,
      palette: const _Palette(
        background: AppColors.primary,
        activeDot: AppColors.surfaceMuted,
        inactiveDot: AppColors.primary400,
        primaryButton: AppColors.white,
        primaryButtonText: AppColors.textSecondary,
        outlineButtonBorder: AppColors.primary50,
        outlineButtonText: AppColors.white,
      ),
    ),
    _SlideData(
      image: Assets.images.onboardingLinks,
      imageRect: const Rect.fromLTWH(24.0, 31.0, 346.83, 379.52),
      headline: 'Your financial apps,\nconnected.',
      headlineColor: AppColors.black,
      statusBarStyle: SystemUiOverlayStyle.dark,
      palette: _Palette(
        background: AppColors.cream,
        activeDot: AppColors.primary,
        inactiveDot: AppColors.black.withValues(alpha: 0.1),
        primaryButton: AppColors.primary,
        primaryButtonText: AppColors.white,
        outlineButtonBorder: AppColors.primary,
        outlineButtonText: AppColors.primary,
      ),
    ),
    _SlideData(
      image: Assets.images.onboardingStamp,
      imageRect: const Rect.fromLTWH(14.0, 22.0, 363.0, 363.0),
      headline: 'Built for business,\nready to grow.',
      headlineColor: AppColors.white,
      // The design shows dark icons here, but they are unreadable on purple.
      statusBarStyle: SystemUiOverlayStyle.light,
      palette: _Palette(
        background: AppColors.purple,
        activeDot: AppColors.surfaceMuted,
        inactiveDot: AppColors.white.withValues(alpha: 0.2),
        primaryButton: AppColors.white,
        primaryButtonText: AppColors.textSecondary,
        outlineButtonBorder: AppColors.primary50,
        outlineButtonText: AppColors.white,
      ),
    ),
  ];

  final _pageController = PageController();

  @override
  void dispose() {
    _pageController.dispose();
    super.dispose();
  }

  /// Scroll position in pages, kept in range while the edges bounce.
  double get _page {
    if (!_pageController.hasClients ||
        !_pageController.position.haveDimensions) {
      return 0.0;
    }
    return _pageController.page!.clamp(0.0, _slides.length - 1.0);
  }

  @override
  Widget build(BuildContext context) {
    return AnimatedBuilder(
      animation: _pageController,
      // Built once; only the colors around it change while swiping.
      child: PageView(
        controller: _pageController,
        // Keeps the neighbouring slides built so their images are ready.
        allowImplicitScrolling: true,
        children: [
          for (final slide in _slides)
            OnboardingSlide(
              image: slide.image,
              imageRect: slide.imageRect,
              headline: slide.headline,
              headlineColor: slide.headlineColor,
            ),
        ],
      ),
      builder: (context, pageView) {
        final page = _page;
        final palette = _Palette.lerp(
          _slides[page.floor()].palette,
          _slides[page.ceil()].palette,
          page - page.floor(),
        );

        return AnnotatedRegion<SystemUiOverlayStyle>(
          value: _slides[page.round()].statusBarStyle,
          child: Scaffold(
            backgroundColor: palette.background,
            body: SafeArea(
              bottom: false,
              child: Column(
                children: [
                  Expanded(child: pageView!),
                  VerticalSpacing(context.eqH(20.0)),
                  OnboardingPageIndicator(
                    count: _slides.length,
                    page: page,
                    activeColor: palette.activeDot,
                    inactiveColor: palette.inactiveDot,
                  ),
                  VerticalSpacing(context.eqH(48.0)),
                  _buildButtons(context, palette),
                ],
              ),
            ),
          ),
        );
      },
    );
  }

  Widget _buildButtons(BuildContext context, _Palette palette) {
    return Padding(
      padding: EdgeInsets.fromLTRB(
        context.eqW(16.0),
        0.0,
        context.eqW(16.0),
        max(context.eqH(32.0), context.bottomPadding),
      ),
      child: Column(
        spacing: context.eqH(12.0),
        children: [
          AppButton.primary(
            text: 'Create Account',
            onTap: () {},
            backgroundColor: palette.primaryButton,
            foregroundColor: palette.primaryButtonText,
          ),
          AppButton.outline(
            text: 'Log in',
            onTap: () => context.router.push(const LoginRoute()),
            foregroundColor: palette.outlineButtonText,
            borderColor: palette.outlineButtonBorder,
          ),
        ],
      ),
    );
  }
}

class _SlideData {
  const _SlideData({
    required this.image,
    required this.imageRect,
    required this.headline,
    required this.headlineColor,
    required this.statusBarStyle,
    required this.palette,
  });

  final AssetGenImage image;
  final Rect imageRect;
  final String headline;
  final Color headlineColor;
  final SystemUiOverlayStyle statusBarStyle;
  final _Palette palette;
}

/// The colors that blend from one slide to the next.
class _Palette {
  const _Palette({
    required this.background,
    required this.activeDot,
    required this.inactiveDot,
    required this.primaryButton,
    required this.primaryButtonText,
    required this.outlineButtonBorder,
    required this.outlineButtonText,
  });

  factory _Palette.lerp(_Palette a, _Palette b, double t) => _Palette(
    background: Color.lerp(a.background, b.background, t)!,
    activeDot: Color.lerp(a.activeDot, b.activeDot, t)!,
    inactiveDot: Color.lerp(a.inactiveDot, b.inactiveDot, t)!,
    primaryButton: Color.lerp(a.primaryButton, b.primaryButton, t)!,
    primaryButtonText: Color.lerp(a.primaryButtonText, b.primaryButtonText, t)!,
    outlineButtonBorder: Color.lerp(
      a.outlineButtonBorder,
      b.outlineButtonBorder,
      t,
    )!,
    outlineButtonText: Color.lerp(a.outlineButtonText, b.outlineButtonText, t)!,
  );

  final Color background;
  final Color activeDot;
  final Color inactiveDot;
  final Color primaryButton;
  final Color primaryButtonText;
  final Color outlineButtonBorder;
  final Color outlineButtonText;
}
