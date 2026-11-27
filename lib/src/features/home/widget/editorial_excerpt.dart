import 'package:material_ui/material_ui.dart';

import '../../../core/design/app_design_system.dart';
import '../../../core/localization/localized_text.dart';

class EditorialExcerpt extends StatefulWidget {
  const EditorialExcerpt({
    super.key,
    required this.text,
    required this.direction,
    required this.style,
    this.lines = 3,
    this.alignment = TextAlign.start,
  });

  final String text;
  final TextDirection direction;
  final TextStyle? style;
  final int lines;
  final TextAlign alignment;

  @override
  State<EditorialExcerpt> createState() => _EditorialExcerptState();
}

class _EditorialExcerptState extends State<EditorialExcerpt> {
  bool _expanded = false;

  @override
  Widget build(BuildContext context) {
    return LayoutBuilder(
      builder: (context, constraints) {
        final style = DefaultTextStyle.of(context).style.merge(widget.style);
        final painter = TextPainter(
          text: TextSpan(text: widget.text, style: style),
          textDirection: widget.direction,
          textScaler: MediaQuery.textScalerOf(context),
          maxLines: widget.lines,
        )..layout(maxWidth: constraints.maxWidth);
        final canExpand = painter.didExceedMaxLines;
        painter.dispose();

        return Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            AnimatedSize(
              duration: AppMotion.effective(context, AppMotion.expandable),
              curve: AppMotion.curve,
              alignment: Alignment.topCenter,
              child: Text(
                widget.text,
                textDirection: widget.direction,
                textAlign: widget.alignment,
                style: style,
                maxLines: _expanded ? null : widget.lines,
                overflow: _expanded
                    ? TextOverflow.visible
                    : TextOverflow.ellipsis,
              ),
            ),
            if (canExpand)
              Align(
                alignment: AlignmentDirectional.centerEnd,
                child: TextButton(
                  onPressed: () => setState(() => _expanded = !_expanded),
                  child: LocalizedText(_expanded ? 'Show less' : 'Read more'),
                ),
              ),
          ],
        );
      },
    );
  }
}
