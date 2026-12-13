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
}
