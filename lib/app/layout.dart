import 'package:bifrost_ui/bifrost_ui.dart';

/// The window sizes the screens adapt to (IR-16), at Material 3's breakpoints: one column on a phone, a navigation
/// rail and wider content on a tablet, side panels on a desktop.
enum WindowSize {
  compact,
  medium,
  expanded;

  static WindowSize of(double width) => width < 600
      ? compact
      : width < 840
      ? medium
      : expanded;

  /// The class Bifrost lays the page out for (its inset, its toolbar, its panels): Moneta keeps its own boundaries,
  /// so a window 840 wide is expanded for both.
  BifrostWindowClass get windowClass => switch (this) {
    compact => BifrostWindowClass.compact,
    medium => BifrostWindowClass.medium,
    expanded => BifrostWindowClass.expanded,
  };
}
