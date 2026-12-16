import 'dart:math' as math;

import 'package:flutter/material.dart';
import 'package:flutter/semantics.dart';
import 'package:strung/global/theme/colors.dart';
import 'package:strung/global/util/extensions/extensions.dart';
import 'package:strung/global/widgets/space.dart';
import 'package:toastification/toastification.dart';

enum ToastType { success, error, info, warning }

/// For the [ToastificationWrapper] around the app.
const appToastConfig = ToastificationConfig(
  alignment: Alignment.topCenter,
  animationDuration: Duration(milliseconds: 450),
  animationBuilder: _buildTransition,
  marginBuilder: _margin,
  // A new toast takes the place of the last one.
  maxToastLimit: 1,
);

/// Level with the back button at the top of most screens.
EdgeInsetsGeometry _margin(BuildContext context, AlignmentGeometry _) =>
    EdgeInsets.only(top: context.eqH(2.0));

/// Drops in from the top, going slightly too far before it settles, and leaves
/// the same way. Only fades with reduced motion.
Widget _buildTransition(
  BuildContext context,
  Animation<double> animation,
  Alignment _,
  Widget child,
) {
  final value = animation.value;
  final position = animation.status == AnimationStatus.reverse
      ? value
      : Curves.easeOutBack.transform(value);

  return Opacity(
    // Solid by halfway, so that what is behind doesn't show through it.
    opacity: math.min(value * 2.0, 1.0),
    child: FractionalTranslation(
      translation: MediaQuery.disableAnimationsOf(context)
          ? Offset.zero
          : Offset(0.0, position - 1.0),
      child: child,
    ),
  );
}

/// `showAppToast(context, type: ToastType.success, title: "...", description: "...")`
void showAppToast(
  BuildContext context, {
  required ToastType type,
  required String title,
  String? description,
  Duration duration = const Duration(seconds: 4),
}) {
  if (MediaQuery.supportsAnnounceOf(context)) {
    SemanticsService.sendAnnouncement(
      View.of(context),
      [title, ?description].join('. '),
      Directionality.of(context),
    );
  }
  toastification.showCustom(
    context: context,
    alignment: Alignment.topCenter,
    autoCloseDuration: duration,
    builder: (_, item) => AppToast(
      type: type,
      title: title,
      description: description,
      onDismiss: () => toastification.dismiss(item),
    ),
  );
  // The package waits for the next frame, which may be a long time coming when
  // nothing on the screen is moving.
  WidgetsBinding.instance.ensureVisualUpdate();
}

/// A dark pill like the navigation bar on Home. Goes away when it is tapped or
/// swiped up.
class AppToast extends StatefulWidget {
  const AppToast({
    required this.type,
    required this.title,
    required this.onDismiss,
    this.description,
    super.key,
  });

  final ToastType type;
  final String title;
  final String? description;
  final VoidCallback onDismiss;

  @override
  State<AppToast> createState() => _AppToastState();
}

class _AppToastState extends State<AppToast> {
  static const _swipeDistance = 8.0;

  var _dragged = 0.0;

  void _onDragUpdate(DragUpdateDetails details) {
    _dragged += details.delta.dy;
    if (_dragged <= -_swipeDistance) widget.onDismiss();
  }

  @override
  Widget build(BuildContext context) {
    final style = context.textTheme.bodyMedium;

    return Padding(
      padding: EdgeInsets.symmetric(horizontal: context.eqW(16.0)),
      child: Center(
        heightFactor: 1.0,
        child: MergeSemantics(
          child: Semantics(
            // For where announcements aren't supported.
            liveRegion: !MediaQuery.supportsAnnounceOf(context),
            onDismiss: widget.onDismiss,
            child: GestureDetector(
              onTap: widget.onDismiss,
              onVerticalDragStart: (_) => _dragged = 0.0,
              onVerticalDragUpdate: _onDragUpdate,
              child: Container(
                padding: EdgeInsets.fromLTRB(
                  context.eqR(8.0),
                  context.eqR(8.0),
                  context.eqR(20.0),
                  context.eqR(8.0),
                ),
                decoration: BoxDecoration(
                  color: AppColors.textPrimary,
                  borderRadius: BorderRadius.circular(context.eqR(28.0)),
                ),
                child: Row(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    _ToastIcon(type: widget.type),
                    HorizontalSpacing(context.eqW(10.0)),
                    Flexible(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text(
                            widget.title,
                            style: style.w600
                                .size(14.0)
                                .lh(20.0 / 14.0)
                                .c(AppColors.white),
                          ),
                          if (widget.description case final description?)
                            Text(
                              description,
                              style: style
                                  .size(13.0)
                                  .lh(18.0 / 13.0)
                                  .c(AppColors.strokeStrong),
                            ),
                        ],
                      ),
                    ),
                  ],
                ),
              ),
            ),
          ),
        ),
      ),
    );
  }
}

class _ToastIcon extends StatelessWidget {
  const _ToastIcon({required this.type});

  final ToastType type;

  @override
  Widget build(BuildContext context) {
    final (background, mark) = switch (type) {
      ToastType.success ||
      ToastType.info => (AppColors.primary, AppColors.white),
      ToastType.error => (AppColors.danger, AppColors.white),
      ToastType.warning => (AppColors.yellow, AppColors.textPrimary),
    };

    return Container(
      width: context.eqR(32.0),
      height: context.eqR(32.0),
      padding: EdgeInsets.all(context.eqR(8.0)),
      decoration: BoxDecoration(color: background, shape: BoxShape.circle),
      child: CustomPaint(
        painter: _MarkPainter(type: type, color: mark),
      ),
    );
  }
}

/// Draws a tick, "!" or "i" with the rounded lines of the app's icons.
class _MarkPainter extends CustomPainter {
  const _MarkPainter({required this.type, required this.color});

  final ToastType type;
  final Color color;

  @override
  void paint(Canvas canvas, Size size) {
    // Drawn on a 16px square.
    canvas.scale(size.width / 16.0, size.height / 16.0);
    final line = Paint()
      ..color = color
      ..style = PaintingStyle.stroke
      ..strokeWidth = 2.0
      ..strokeCap = StrokeCap.round
      ..strokeJoin = StrokeJoin.round;

    if (type == ToastType.success) {
      canvas.drawPath(
        Path()
          ..moveTo(3.0, 8.5)
          ..lineTo(6.5, 12.0)
          ..lineTo(13.0, 4.5),
        line,
      );
      return;
    }
    // An "i" is a "!" upside down.
    if (type == ToastType.info) {
      canvas
        ..translate(16.0, 16.0)
        ..scale(-1.0, -1.0);
    }
    canvas
      ..drawLine(const Offset(8.0, 3.0), const Offset(8.0, 8.5), line)
      ..drawCircle(const Offset(8.0, 12.5), 1.25, Paint()..color = color);
  }

  @override
  bool shouldRepaint(_MarkPainter oldDelegate) =>
      type != oldDelegate.type || color != oldDelegate.color;
}
