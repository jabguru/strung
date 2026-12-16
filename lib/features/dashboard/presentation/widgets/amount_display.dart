import 'package:flutter/material.dart';
import 'package:strung/features/dashboard/presentation/cubit/send_amount_cubit.dart';
import 'package:strung/gen/fonts.gen.dart';
import 'package:strung/global/theme/colors.dart';
import 'package:strung/global/util/extensions/extensions.dart';

/// The amount being typed. Each new digit rises into place while the rest make
/// room for it, and deleted ones shrink away.
class AmountDisplay extends StatefulWidget {
  const AmountDisplay({required this.state, super.key});

  final SendAmountState state;

  @override
  State<AmountDisplay> createState() => _AmountDisplayState();
}

class _AmountDisplayState extends State<AmountDisplay> {
  late List<_Character> _characters = _split(widget.state.whole);

  /// Deleted characters that are still shrinking away.
  final _leaving = <_Character>[];
  var _hasChanged = false;

  @override
  void didUpdateWidget(AmountDisplay oldWidget) {
    super.didUpdateWidget(oldWidget);
    final characters = _split(widget.state.whole);
    _hasChanged = true;
    _leaving
      ..addAll(_characters)
      ..removeWhere(characters.contains);
    _characters = characters;
  }

  /// Digits are told apart by their place from the left, and commas by their
  /// place from the right, as that is where each stays while typing.
  List<_Character> _split(String whole) {
    final commas = ','.allMatches(whole).length;
    var digit = 0;
    var comma = 0;
    return [
      for (final text in whole.split(''))
        text == ','
            ? (id: ',${commas - comma++}', text: text)
            : (id: '${digit++}-$text', text: text),
    ];
  }

  @override
  Widget build(BuildContext context) {
    const base = TextStyle(fontFamily: FontFamily.sora);
    final decimals = widget.state.typedDecimals + widget.state.untypedDecimals;

    return Semantics(
      label: widget.state.formatted,
      liveRegion: true,
      excludeSemantics: true,
      child: FittedBox(
        fit: BoxFit.scaleDown,
        child: Row(
          spacing: context.eqW(4.0),
          children: [
            Text(
              '₦',
              style: base.copyWith(
                fontSize: 36.0,
                fontWeight: FontWeight.w700,
                height: 44.0 / 36.0,
                letterSpacing: -1.0,
                color: AppColors.mint,
              ),
            ),
            Row(
              crossAxisAlignment: CrossAxisAlignment.baseline,
              textBaseline: TextBaseline.alphabetic,
              children: [
                for (final character in [..._characters, ..._leaving])
                  _AnimatedCharacter(
                    key: ValueKey(character.id),
                    text: character.text,
                    isLeaving: _leaving.contains(character),
                    // The amount the screen opens with is just there.
                    isAnimatedIn: _hasChanged,
                    onGone: () => setState(() => _leaving.remove(character)),
                    style: base.copyWith(
                      fontSize: 40.0,
                      fontWeight: FontWeight.w700,
                      height: 48.0 / 40.0,
                      letterSpacing: -1.2,
                      color: AppColors.white,
                    ),
                  ),
                SizedBox(width: context.eqW(4.0)),
                for (var i = 0; i < decimals.length; i++)
                  AnimatedDefaultTextStyle(
                    duration: context.motion(150),
                    style: base.copyWith(
                      fontSize: 20.0,
                      fontWeight: FontWeight.w600,
                      height: 28.0 / 20.0,
                      letterSpacing: -0.2,
                      color: i < widget.state.typedDecimals.length
                          ? AppColors.white
                          : AppColors.primary200,
                    ),
                    child: Text(decimals[i]),
                  ),
              ],
            ),
          ],
        ),
      ),
    );
  }
}

typedef _Character = ({String id, String text});

class _AnimatedCharacter extends StatefulWidget {
  const _AnimatedCharacter({
    required this.text,
    required this.style,
    required this.isLeaving,
    required this.isAnimatedIn,
    required this.onGone,
    super.key,
  });

  final String text;
  final TextStyle style;
  final bool isLeaving;
  final bool isAnimatedIn;
  final VoidCallback onGone;

  @override
  State<_AnimatedCharacter> createState() => _AnimatedCharacterState();
}

class _AnimatedCharacterState extends State<_AnimatedCharacter>
    with SingleTickerProviderStateMixin {
  late final _controller =
      AnimationController(
        vsync: this,
        duration: const Duration(milliseconds: 200),
        reverseDuration: const Duration(milliseconds: 150),
        value: widget.isAnimatedIn ? 0.0 : 1.0,
      )..addStatusListener((status) {
        if (status.isDismissed && widget.isLeaving) widget.onGone();
      });
  late final _animation = CurvedAnimation(
    parent: _controller,
    curve: Curves.easeOutCubic,
    reverseCurve: Curves.easeInCubic,
  );

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    _update();
  }

  @override
  void didUpdateWidget(_AnimatedCharacter oldWidget) {
    super.didUpdateWidget(oldWidget);
    if (widget.isLeaving != oldWidget.isLeaving) _update();
  }

  void _update() {
    if (widget.isLeaving) {
      _controller.reverse();
    } else if (MediaQuery.disableAnimationsOf(context)) {
      _controller.value = 1.0;
    } else {
      _controller.forward();
    }
  }

  @override
  void dispose() {
    _animation.dispose();
    _controller.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    // Gone at once, rather than when the animation says so.
    if (widget.isLeaving && MediaQuery.disableAnimationsOf(context)) {
      return const SizedBox.shrink();
    }

    return AnimatedBuilder(
      animation: _animation,
      child: Text(widget.text, style: widget.style),
      builder: (context, child) {
        final t = _animation.value;
        return Align(
          alignment: Alignment.centerLeft,
          widthFactor: t,
          heightFactor: 1.0,
          child: Opacity(
            // Unseen until there is room, or it would cover the decimals.
            opacity: const Interval(0.5, 1.0).transform(t),
            child: Transform.translate(
              offset: Offset(0.0, 14.0 * (1.0 - t)),
              child: child,
            ),
          ),
        );
      },
    );
  }
}
