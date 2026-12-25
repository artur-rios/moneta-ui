import 'package:bifrost_ui/bifrost_ui.dart';
import 'package:material_ui/material_ui.dart';

/// The page's one banner: what went wrong, or how things stand, beside the thing it is about: the [tone]'s icon and
/// the [message] in the tone's colour, on its tint.
///
/// [busy] puts a progress indicator in the icon's place, for something under way. It is a live region, so a screen
/// reader announces the notice when it appears; the icon is decoration, the message is what is read.
class Notice extends StatelessWidget {
  const Notice({
    required this.message,
    this.tone = BifrostTone.error,
    this.busy = false,
    super.key,
  });

  final String message;
  final BifrostTone tone;
  final bool busy;

  @override
  Widget build(BuildContext context) {
    final colors = BifrostColors.of(context);
    final color = tone.colorIn(colors);
    final fill = tone == BifrostTone.neutral
        ? colors.container
        : colors.tint(color);
    final style = Theme.of(context).textTheme.bodyMedium;
    // The mark sits on the text's first line, whatever the text's size.
    final line = (style?.fontSize ?? 0) * (style?.height ?? 1);
    const mark = BifrostSpace.s20;

    return Semantics(
      liveRegion: true,
      container: true,
      child: DecoratedBox(
        decoration: BoxDecoration(
          color: fill,
          borderRadius: BorderRadius.circular(BifrostRadius.card),
        ),
        child: Padding(
          padding: const EdgeInsets.symmetric(
            horizontal: BifrostSpace.s16,
            vertical: BifrostSpace.s12,
          ),
          child: Row(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Padding(
                padding: EdgeInsets.only(
                  top: line > mark ? (line - mark) / 2 : 0,
                ),
                child: ExcludeSemantics(
                  child: busy
                      ? SizedBox.square(
                          dimension: mark,
                          child: CircularProgressIndicator(color: color),
                        )
                      : Icon(tone.icon, size: mark, color: color),
                ),
              ),
              const SizedBox(width: BifrostSpace.s12),
              Expanded(
                child: Text(message, style: style?.copyWith(color: color)),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
