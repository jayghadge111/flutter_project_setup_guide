import 'package:flutter/material.dart';
import 'package:riverpod_starter/core/responsive/fold_info.dart';
import 'package:riverpod_starter/core/responsive/window_size.dart';

/// Shows [start] and [end] side by side when there is room, and avoids the
/// hinge / fold on dual-screen and foldable devices.
///
/// | Situation                                  | Layout                          |
/// |--------------------------------------------|---------------------------------|
/// | Vertical hinge / half-open book fold       | left │ hinge │ right            |
/// | Horizontal fold (tabletop, Flip half-open) | top ─ fold ─ bottom             |
/// | No fold, width ≥ [splitAt]                 | left │ right (by [startFlex])   |
/// | Otherwise (phones, folded foldables)       | [compact] (defaults to [start]) |
class TwoPaneLayout extends StatefulWidget {
  const TwoPaneLayout({
    super.key,
    required this.start,
    required this.end,
    this.compact,
    this.splitAt = WindowSize.expanded,
    this.startFlex = 1,
    this.endFlex = 1,
    this.divider = true,
  });

  final Widget start;
  final Widget end;
  final Widget? compact;
  final WindowSize splitAt;
  final int startFlex;
  final int endFlex;

  /// Draw a thin divider between panes when there is no physical hinge.
  final bool divider;

  @override
  State<TwoPaneLayout> createState() => _TwoPaneLayoutState();
}

class _TwoPaneLayoutState extends State<TwoPaneLayout> {
  /// This widget's top-left in global coordinates — fold bounds are global,
  /// panes are laid out locally.
  Offset _origin = Offset.zero;

  void _measure() {
    final box = context.findRenderObject();
    if (box is! RenderBox || !box.hasSize) return;
    final origin = box.localToGlobal(Offset.zero);
    if (origin != _origin) setState(() => _origin = origin);
  }

  @override
  Widget build(BuildContext context) {
    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (mounted) _measure();
    });

    final fold = FoldInfo.of(context);
    return LayoutBuilder(
      builder: (context, constraints) {
        if (fold != null) return _aroundFold(fold, constraints);
        if (WindowSize.fromWidth(constraints.maxWidth).index >=
            widget.splitAt.index) {
          return _sideBySide();
        }
        return widget.compact ?? widget.start;
      },
    );
  }

  Widget _aroundFold(FoldInfo fold, BoxConstraints constraints) {
    final local = fold.bounds.shift(-_origin);
    if (fold.isVertical) {
      final startWidth = local.left.clamp(0.0, constraints.maxWidth);
      final gap = local.width.clamp(0.0, constraints.maxWidth - startWidth);
      return Row(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          SizedBox(width: startWidth, child: widget.start),
          SizedBox(width: gap),
          Expanded(child: widget.end),
        ],
      );
    }
    final maxHeight = constraints.maxHeight.isFinite
        ? constraints.maxHeight
        : MediaQuery.sizeOf(context).height;
    final topHeight = local.top.clamp(0.0, maxHeight);
    final gap = local.height.clamp(0.0, maxHeight - topHeight);
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        SizedBox(height: topHeight, child: widget.start),
        SizedBox(height: gap),
        Expanded(child: widget.end),
      ],
    );
  }

  Widget _sideBySide() {
    return Row(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        Expanded(flex: widget.startFlex, child: widget.start),
        if (widget.divider) const VerticalDivider(width: 1),
        Expanded(flex: widget.endFlex, child: widget.end),
      ],
    );
  }
}
