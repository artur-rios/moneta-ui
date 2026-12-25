import 'package:bifrost_ui/bifrost_ui.dart';
import 'package:material_ui/material_ui.dart';

/// A heading and the state of what it names: the [text], then the [state] as a status pill in its [tone], on one line
/// when they fit and the pill under the text when they do not.
class StateHeading extends StatelessWidget {
  const StateHeading({
    required this.text,
    required this.state,
    required this.tone,
    this.style,
    super.key,
  });

  final String text;
  final String state;
  final BifrostTone tone;
  final TextStyle? style;

  @override
  Widget build(BuildContext context) => Wrap(
    spacing: BifrostSpace.s8,
    runSpacing: BifrostSpace.s4,
    crossAxisAlignment: WrapCrossAlignment.center,
    children: [
      Text(text, style: style),
      BifrostStatusPill(label: state, tone: tone),
    ],
  );
}
