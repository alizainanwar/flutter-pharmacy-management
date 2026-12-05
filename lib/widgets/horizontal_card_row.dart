import 'package:flutter/material.dart';

/// A horizontally scrollable row of fixed-width cards, used for
/// the dashboard's Quick Access and Overview rows: swipe sideways
/// on a phone, drag or scroll on desktop. Each card keeps its
/// own size and style; the row sizes to the tallest card.
/// The card width is chosen so 2+ cards are visible at once
/// with a slight peek of the next one, hinting that it scrolls.
class HorizontalCardRow extends StatefulWidget {
  final List<Widget> children;

  /// Fixed width of each card in the row.
  final double cardWidth;

  /// Gap between cards.
  final double gap;

  const HorizontalCardRow({
    super.key,
    required this.children,
    required this.cardWidth,
    this.gap = 12,
  });

  @override
  State<HorizontalCardRow> createState() => _HorizontalCardRowState();
}

class _HorizontalCardRowState extends State<HorizontalCardRow> {
  final _controller = ScrollController();

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Scrollbar(
      controller: _controller,
      thumbVisibility: false,
      thickness: 4,
      radius: const Radius.circular(2),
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
              for (var i = 0; i < widget.children.length; i++) ...[
                if (i > 0) SizedBox(width: widget.gap),
                SizedBox(
                  width: widget.cardWidth,
                  child: widget.children[i],
                ),
              ],
            ],
          ),
        ),
      ),
    );
  }
}
