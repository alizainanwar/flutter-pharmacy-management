import 'dart:async';

import 'package:flutter/gestures.dart';
import 'package:flutter/material.dart';

/// A horizontally scrollable row of fixed-width cards, used for
/// the dashboard's Overview row: swipe sideways on a phone,
/// drag or scroll on desktop. Each card keeps its own size
/// and style; the row sizes to the tallest card.
/// The card width is chosen so 2+ cards are visible at once
/// with a slight peek of the next one, hinting that it scrolls.
///
/// With [autoScroll] the row also drifts slowly by itself in
/// an infinite loop: the cards are laid out twice, and when
/// the scroll offset reaches one full set the row wraps back
/// to the start, which looks seamless because the second set
/// is identical to the first. The drift pauses while the user
/// drags the row and resumes a few seconds after they let go.
class HorizontalCardRow extends StatefulWidget {
  final List<Widget> children;

  /// Fixed width of each card in the row.
  final double cardWidth;

  /// Gap between cards.
  final double gap;

  /// Drift slowly on its own in an infinite loop.
  final bool autoScroll;

  const HorizontalCardRow({
    super.key,
    required this.children,
    required this.cardWidth,
    this.gap = 12,
    this.autoScroll = false,
  });

  @override
  State<HorizontalCardRow> createState() => _HorizontalCardRowState();
}

class _HorizontalCardRowState extends State<HorizontalCardRow> {
  final _controller = ScrollController();
  Timer? _scrollTimer;
  Timer? _resumeTimer;
  Timer? _startTimer;
  bool _userDragging = false;

  /// The drift only starts a few seconds after the row appears,
  /// so the first card is fully visible when the dashboard opens
  /// instead of already sliding away.
  bool _driftReady = false;

  /// Width of one full set of cards (one card + one gap each).
  /// The row is laid out twice, so the content repeats with
  /// this period and wrapping by one period is invisible.
  double get _oneSetWidth =>
      widget.children.length * (widget.cardWidth + widget.gap);

  @override
  void initState() {
    super.initState();
    if (widget.autoScroll) {
      _startTimer = Timer(const Duration(seconds: 3), () {
        _driftReady = true;
      });
      // ~0.6 px every 16 ms is about 35 px/s: slow and smooth.
      _scrollTimer = Timer.periodic(
        const Duration(milliseconds: 16),
        (_) => _tick(),
      );
    }
  }

  void _tick() {
    if (!_driftReady || _userDragging || !_controller.hasClients) return;
    final pos = _controller.position;
    if (!pos.hasContentDimensions) return;
    // Only drift when the row can scroll past one full set;
    // otherwise the wrap point would be out of reach.
    if (pos.viewportDimension >= _oneSetWidth) return;
    var next = pos.pixels + 0.6;
    if (next >= _oneSetWidth) next -= _oneSetWidth;
    _controller.jumpTo(next);
  }

  void _onUserScrollStart() {
    _userDragging = true;
    _resumeTimer?.cancel();
  }

  void _onUserScrollEnd() {
    // Give the user a moment before the drift starts again.
    _resumeTimer?.cancel();
    _resumeTimer = Timer(const Duration(seconds: 3), () {
      _userDragging = false;
    });
  }

  @override
  void dispose() {
    _scrollTimer?.cancel();
    _resumeTimer?.cancel();
    _startTimer?.cancel();
    _controller.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    // Duplicate the cards so the row can loop: when the first
    // set has scrolled past, the second (identical) set is in
    // view and the offset wraps back without a visible jump.
    final cards = widget.autoScroll
        ? [...widget.children, ...widget.children]
        : widget.children;
    // Pointer events — not scroll notifications — decide when
    // the user is interacting: jumpTo from the drift timer
    // dispatches the same start/end notifications as a drag,
    // so notifications cannot tell the two apart.
    // No Scrollbar here on purpose: the auto-scroll drift would
    // keep its thumb visible at all times, drawing a grey line
    // under the cards. The row scrolls by drag/swipe alone.
    return Listener(
      onPointerDown: (_) => _onUserScrollStart(),
      onPointerUp: (_) => _onUserScrollEnd(),
      onPointerCancel: (_) => _onUserScrollEnd(),
      onPointerSignal: (event) {
        if (event is PointerScrollEvent) {
          _onUserScrollStart();
          _onUserScrollEnd();
        }
      },
      child: SingleChildScrollView(
        controller: _controller,
        scrollDirection: Axis.horizontal,
        physics: const BouncingScrollPhysics(),
        child: Padding(
          // Room for the cards' soft shadows so they are not
          // clipped at the row's top and bottom edges.
          padding: const EdgeInsets.only(top: 4, bottom: 12),
          child: Row(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              for (var i = 0; i < cards.length; i++) ...[
                if (i > 0) SizedBox(width: widget.gap),
                SizedBox(
                  width: widget.cardWidth,
                  child: cards[i],
                ),
              ],
            ],
          ),
        ),
      ),
    );
  }
}
