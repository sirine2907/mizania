import 'package:flutter/material.dart';
import 'package:flutter/services.dart';

import 'choice_tile.dart';

/// Days 1 to 31 in a row that scrolls sideways. Six fit on screen, like
/// 24 to 29 in Figma, and it opens scrolled to the selected day.
class PaydayPicker extends StatefulWidget {
  final int selected;
  final ValueChanged<int> onSelected;

  const PaydayPicker({
    super.key,
    required this.selected,
    required this.onSelected,
  });

  @override
  State<PaydayPicker> createState() => _PaydayPickerState();
}

class _PaydayPickerState extends State<PaydayPicker> {
  static const double _tile = 50;
  late final ScrollController _scroll;

  @override
  void initState() {
    super.initState();
    _scroll = ScrollController();
    WidgetsBinding.instance.addPostFrameCallback((_) => _showSelected());
  }

  @override
  void dispose() {
    _scroll.dispose();
    super.dispose();
  }

  /// Puts the selected day 4th from the left, like 27 in the Figma row.
  void _showSelected() {
    if (!_scroll.hasClients) return;
    final width = _scroll.position.viewportDimension;
    final gap = (width - 6 * _tile) / 5;
    final offset = (widget.selected - 4) * (_tile + gap);
    _scroll.jumpTo(offset.clamp(0.0, _scroll.position.maxScrollExtent));
  }

  @override
  Widget build(BuildContext context) {
    return LayoutBuilder(
      builder: (context, constraints) {
        // Spacing so exactly 6 tiles fill the width (8.4px on a 342px row)
        final gap = (constraints.maxWidth - 6 * _tile) / 5;

        return SizedBox(
          height: 58,
          child: ListView.separated(
            controller: _scroll,
            scrollDirection: Axis.horizontal,
            itemCount: 31,
            separatorBuilder: (_, _) => SizedBox(width: gap),
            itemBuilder: (context, index) {
              final day = index + 1;
              return ChoiceTile(
                label: '$day',
                semanticLabel: 'Paid on the $day',
                selected: day == widget.selected,
                onTap: () {
                  HapticFeedback.selectionClick();
                  widget.onSelected(day);
                },
              );
            },
          ),
        );
      },
    );
  }
}
