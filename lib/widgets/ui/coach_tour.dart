import 'dart:math' as math;

import 'package:flutter/material.dart';

import '../../l10n/l10n.dart';
import '../../theme/app_theme.dart';

/// Marks a widget a guided tour can point at, by [id] (e.g. 'home.search').
/// Tours look the id up when they run, so screens and tour definitions
/// don't need to share keys.
class CoachTarget extends StatefulWidget {
  const CoachTarget({super.key, required this.id, required this.child});

  final String id;
  final Widget child;

  /// The mounted target for [id], if any.
  static BuildContext? find(String id) {
    final state = _targets[id];
    return state != null && state.mounted ? state.context : null;
  }

  static final Map<String, _CoachTargetState> _targets = {};

  @override
  State<CoachTarget> createState() => _CoachTargetState();
}

class _CoachTargetState extends State<CoachTarget> {
  @override
  void initState() {
    super.initState();
    CoachTarget._targets[widget.id] = this;
  }

  @override
  void didUpdateWidget(CoachTarget old) {
    super.didUpdateWidget(old);
    if (old.id != widget.id) {
      if (CoachTarget._targets[old.id] == this) {
        CoachTarget._targets.remove(old.id);
      }
      CoachTarget._targets[widget.id] = this;
    }
  }

  @override
  void dispose() {
    if (CoachTarget._targets[widget.id] == this) {
      CoachTarget._targets.remove(widget.id);
    }
    super.dispose();
  }

  @override
  Widget build(BuildContext context) => widget.child;
}

class CoachStep {
  const CoachStep(this.target, this.title, this.message);

  /// A [CoachTarget] id.
  final String target;
  final String title;
  final String message;
}

enum CoachTourResult {
  /// Every step was shown.
  finished,

  /// "Skip all" was tapped.
  skippedAll,

  /// None of the targets were on screen.
  notShown,
}

/// Walks through [steps] one at a time: the screen dims except the step's
/// target, with a note beside it. Steps whose target isn't on screen are
/// left out. Targets inside a scroll view are scrolled into view first.
Future<CoachTourResult> showCoachTour(
    BuildContext context, List<CoachStep> steps) async {
  final present =
      steps.where((s) => CoachTarget.find(s.target) != null).toList();
  if (present.isEmpty) return CoachTourResult.notShown;
  final result = await showGeneralDialog<CoachTourResult>(
    context: context,
    barrierDismissible: false,
    barrierColor: Colors.transparent,
    transitionDuration: const Duration(milliseconds: 220),
    pageBuilder: (context, _, __) => _CoachTourView(steps: present),
    transitionBuilder: (context, animation, _, child) =>
        FadeTransition(opacity: animation, child: child),
  );
  return result ?? CoachTourResult.finished;
}

class _CoachTourView extends StatefulWidget {
  const _CoachTourView({required this.steps});

  final List<CoachStep> steps;

  @override
  State<_CoachTourView> createState() => _CoachTourViewState();
}

class _CoachTourViewState extends State<_CoachTourView> {
  int _index = -1;
  Rect? _hole;
  bool _moving = false;

  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addPostFrameCallback((_) => _go(0));
  }

  Future<void> _go(int index) async {
    if (_moving) return;
    if (index >= widget.steps.length) {
      Navigator.of(context).pop(CoachTourResult.finished);
      return;
    }
    _moving = true;
    final target = CoachTarget.find(widget.steps[index].target);
    if (target == null) {
      _moving = false;
      return _go(index + 1);
    }
    if (Scrollable.maybeOf(target) != null) {
      await Scrollable.ensureVisible(target,
          alignment: 0.3,
          duration: const Duration(milliseconds: 280),
          curve: Curves.easeOutCubic);
      await WidgetsBinding.instance.endOfFrame;
    }
    if (!mounted || !target.mounted) return;
    final rect = _rectOf(target);
    _moving = false;
    if (rect == null) return _go(index + 1);
    setState(() {
      _index = index;
      _hole = rect;
    });
  }

  Rect? _rectOf(BuildContext target) {
    if (!target.mounted) return null;
    final box = target.findRenderObject();
    if (box is! RenderBox || !box.attached || !box.hasSize) return null;
    return box.localToGlobal(Offset.zero) & box.size;
  }

  @override
  Widget build(BuildContext context) {
    final hole = _hole;
    if (hole == null || _index < 0) {
      return const ColoredBox(
          color: Color(0x01000000), child: SizedBox.expand());
    }
    final step = widget.steps[_index];
    final last = _index == widget.steps.length - 1;
    final size = MediaQuery.sizeOf(context);
    final padding = MediaQuery.paddingOf(context);
    // Kept on screen: a full-width target would otherwise run off the
    // sides.
    final grown = hole.inflate(6);
    final spot = Rect.fromLTRB(
        math.max(grown.left, 6),
        math.max(grown.top, padding.top),
        math.min(grown.right, size.width - 6),
        math.min(grown.bottom, size.height - 6));
    final below = spot.center.dy < size.height / 2;

    return GestureDetector(
      key: const Key('coach-tour'),
      behavior: HitTestBehavior.opaque,
      // A tap anywhere moves on, as in most game tutorials.
      onTap: () => _go(_index + 1),
      child: Stack(
        children: [
          Positioned.fill(
            child: TweenAnimationBuilder<Rect?>(
              tween: RectTween(end: spot),
              duration: const Duration(milliseconds: 300),
              curve: Curves.easeOutCubic,
              builder: (context, rect, _) =>
                  CustomPaint(painter: _HolePainter(rect ?? spot)),
            ),
          ),
          AnimatedPositioned(
            duration: const Duration(milliseconds: 300),
            curve: Curves.easeOutCubic,
            left: AppSpace.page,
            right: AppSpace.page,
            top: below
                ? math.min(spot.bottom + 14, size.height - padding.bottom - 220)
                : null,
            bottom: below
                ? null
                : math.min(size.height - spot.top + 14,
                    size.height - padding.top - 220),
            child: _Bubble(
              key: ValueKey(_index),
              step: step,
              position: '${_index + 1}/${widget.steps.length}',
              last: last,
              onNext: () => _go(_index + 1),
              onSkip: () =>
                  Navigator.of(context).pop(CoachTourResult.skippedAll),
            ),
          ),
        ],
      ),
    );
  }
}

class _Bubble extends StatelessWidget {
  const _Bubble({
    super.key,
    required this.step,
    required this.position,
    required this.last,
    required this.onNext,
    required this.onSkip,
  });

  final CoachStep step;
  final String position;
  final bool last;
  final VoidCallback onNext;
  final VoidCallback onSkip;

  @override
  Widget build(BuildContext context) {
    return TweenAnimationBuilder<double>(
      tween: Tween(begin: 0, end: 1),
      duration: const Duration(milliseconds: 220),
      builder: (context, t, child) => Opacity(
        opacity: t,
        child:
            Transform.translate(offset: Offset(0, 8 * (1 - t)), child: child),
      ),
      child: Material(
        color: AppColors.surface,
        elevation: 0,
        borderRadius: BorderRadius.circular(AppRadius.lg),
        child: Padding(
          padding: const EdgeInsets.fromLTRB(16, 14, 10, 8),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Row(
                children: [
                  Expanded(child: Text(step.title, style: AppText.subtitle)),
                  Container(
                    padding:
                        const EdgeInsets.symmetric(horizontal: 8, vertical: 2),
                    decoration: BoxDecoration(
                      color: AppColors.primarySoft,
                      borderRadius: BorderRadius.circular(AppRadius.pill),
                    ),
                    child: Text(position,
                        style: AppText.caption.copyWith(
                            color: AppColors.primaryDark,
                            fontWeight: FontWeight.w600)),
                  ),
                  const SizedBox(width: 6),
                ],
              ),
              const SizedBox(height: 6),
              Padding(
                padding: const EdgeInsets.only(right: 6),
                child: Text(step.message,
                    style: AppText.bodySecondary
                        .copyWith(color: AppColors.inkSecondary)),
              ),
              const SizedBox(height: 4),
              Row(
                children: [
                  TextButton(
                    key: const Key('coach-skip'),
                    onPressed: onSkip,
                    style: TextButton.styleFrom(
                        foregroundColor: AppColors.inkTertiary,
                        padding: const EdgeInsets.symmetric(horizontal: 6)),
                    child: Text(context.l10n.skipAll),
                  ),
                  const Spacer(),
                  TextButton(
                    key: const Key('coach-next'),
                    onPressed: onNext,
                    style: TextButton.styleFrom(
                        foregroundColor: AppColors.primaryDark),
                    child: Text(
                        last ? context.l10n.tourDone : context.l10n.next,
                        style: AppText.label
                            .copyWith(color: AppColors.primaryDark)),
                  ),
                ],
              ),
            ],
          ),
        ),
      ),
    );
  }
}

class _HolePainter extends CustomPainter {
  _HolePainter(this.spot);

  final Rect spot;

  @override
  void paint(Canvas canvas, Size size) {
    // Small, squarish targets (icon buttons) get a circle; the rest a
    // rounded rectangle that hugs them.
    final round =
        spot.shortestSide < 90 && spot.longestSide / spot.shortestSide < 1.2;
    final shape = round
        ? RRect.fromRectAndRadius(
            Rect.fromCircle(center: spot.center, radius: spot.longestSide / 2),
            Radius.circular(spot.longestSide / 2))
        : RRect.fromRectAndRadius(spot, const Radius.circular(18));
    canvas.drawPath(
      Path.combine(PathOperation.difference,
          Path()..addRect(Offset.zero & size), Path()..addRRect(shape)),
      Paint()..color = Colors.black.withValues(alpha: 0.64),
    );
    canvas.drawRRect(
        shape,
        Paint()
          ..style = PaintingStyle.stroke
          ..strokeWidth = 2
          ..color = Colors.white.withValues(alpha: 0.9));
  }

  @override
  bool shouldRepaint(_HolePainter old) => old.spot != spot;
}
