import 'package:bifrost_ui/bifrost_ui.dart';
import 'package:material_ui/material_ui.dart';

import '../../app/layout.dart';

/// The window class a page is laid out for, by Moneta's own breakpoints (`lib/app/layout.dart`): 840 is already
/// expanded here, where Bifrost would still call it medium.
BifrostWindowClass windowClassOf(BuildContext context) =>
    WindowSize.of(MediaQuery.sizeOf(context).width).windowClass;

/// The line limit for a field's help text, high enough that the help is whole on a phone, in Portuguese, at a large
/// text size. A field's help is cut with an ellipsis, so it needs a limit to wrap at all; a cut one loses what it says.
const int helperLines = 12;

/// The page's side margin: Bifrost's page inset for the window class. The toolbar's title lines up with it, and every
/// page's content starts at it, so a title, a list, a record and a form share one left edge.
double pagePadding(BuildContext context) =>
    bifrostPageInset(windowClassOf(context));

/// The padding round a scrolling page's content: the side margin at either side, and a little less above and below
/// in a compact window, where the toolbar is short.
EdgeInsets pageInsets(BuildContext context) {
  final side = pagePadding(context);
  final ends = windowClassOf(context) == BifrostWindowClass.compact
      ? BifrostSpace.s16
      : BifrostSpace.s24;

  return EdgeInsets.fromLTRB(side, ends, side, ends);
}

/// How wide a page's content column may grow (Bifrost's layout rules).
enum PageWidth {
  /// A single form: [BifrostSizes.formMax].
  form(BifrostSizes.formMax),

  /// A record, a settings page or a hub: [BifrostSizes.readingMax].
  reading(BifrostSizes.readingMax),

  /// A list or a table: [BifrostSizes.listMax].
  list(BifrostSizes.listMax);

  const PageWidth(this.maxWidth);

  final double maxWidth;
}

/// A page's content column, at most [width] wide, at the page's start edge under the toolbar's title whatever the
/// window's width: it is not centred.
class PageColumn extends StatelessWidget {
  const PageColumn({required this.width, required this.child, super.key});

  final PageWidth width;
  final Widget child;

  @override
  Widget build(BuildContext context) => Align(
    alignment: AlignmentDirectional.topStart,
    child: ConstrainedBox(
      constraints: BoxConstraints(maxWidth: width.maxWidth),
      child: child,
    ),
  );
}
