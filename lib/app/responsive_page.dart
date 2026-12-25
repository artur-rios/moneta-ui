import 'dart:math' as math;

import 'package:bifrost_ui/bifrost_ui.dart';
import 'package:flutter/rendering.dart';
import 'package:material_ui/material_ui.dart';

import '../shared/language.dart';
import '../shared/layout/page_layout.dart';
import '../shared/theme_mode_button.dart';
import 'l10n/app_localizations.dart';

export '../shared/layout/page_layout.dart' show PageWidth;

/// The two looks a page can have.
enum PageKind {
  /// The seller area, the platform pages, the home page and the customer area: a toolbar with the page's title and
  /// controls on Bifrost's shell, the content under it.
  workspace,

  /// A page a visitor passes through, such as the checkout, a bill or signing in: no toolbar, Moneta's mark and name
  /// over one centred column, the content on a panel.
  focused,
}

/// The room between an icon button's edge and its glyph: the theme pads every target to [BifrostSizes.minTarget]
/// round a 24 px icon. Bifrost's toolbar lines a glyph, not a target, up with the page inset.
const double _glyphMargin = (BifrostSizes.minTarget - 24) / 2;

/// A page's frame (IR-16): one [Scaffold] for the page, its content in one column that scrolls as one page, at the
/// page inset and capped at [width], in the look of its [kind].
///
/// [title] is the page's title: the toolbar's on a workspace page, the panel's first line on a focused one. Leave it
/// null in a state that shows none. [actions] are the controls of the title's row, in their order, before the theme
/// button the frame adds: when the title and they do not fit the toolbar, the [LanguageSwitch], or else the widest of
/// them, moves to a row of its own at the top of the content; on a focused page the language switch has a row of its
/// own when the top row has no room for it.
///
/// [aside], on a focused page only, is what the content is about, such as the checkout's summary: from expanded windows
/// up a second column at the panel's end, top-aligned with the title, beside a content column at most
/// [BifrostSizes.formMax] wide (the page is [PageWidth.reading] wide then, whatever [width] says); in narrower windows
/// it comes first, under the title and above the content, as wide as it.
class ResponsivePage extends StatelessWidget {
  const ResponsivePage({
    required this.children,
    this.title,
    this.actions = const [],
    this.kind = PageKind.workspace,
    this.width = PageWidth.reading,
    this.aside,
    super.key,
  }) : assert(
         aside == null || kind == PageKind.focused,
         'Only a focused page has an aside.',
       );

  final List<Widget> children;
  final String? title;
  final List<Widget> actions;
  final PageKind kind;
  final Widget? aside;

  /// The cap of the content column. A focused page is a form wide whatever it says, and grows to it from expanded
  /// windows up.
  final PageWidth width;

  @override
  Widget build(BuildContext context) => switch (kind) {
    PageKind.workspace => _WorkspacePage(page: this),
    PageKind.focused => _FocusedPage(page: this),
  };
}

/// Bifrost's shell without destinations: no navigation, the content on one floating panel on the ground from medium
/// windows up and edge to edge in compact ones, under its display toolbar.
class _WorkspacePage extends StatefulWidget {
  const _WorkspacePage({required this.page});

  final ResponsivePage page;

  @override
  State<_WorkspacePage> createState() => _WorkspacePageState();
}

class _WorkspacePageState extends State<_WorkspacePage> {
  final _TitleFit _fit = _TitleFit();

  /// One per action, so that an action keeps its state when it moves between the toolbar and its own row.
  List<GlobalKey> _keys = [];

  /// The action on a row of its own, if one is.
  int? _moved;

  @override
  Widget build(BuildContext context) {
    final page = widget.page;
    if (_keys.length != page.actions.length) {
      _keys = [for (final _ in page.actions) GlobalKey()];
      _moved = null;
    }
    if (page.title != null && page.actions.isNotEmpty) {
      WidgetsBinding.instance.addPostFrameCallback((_) => _refit());
    }
    final moved = _moved;
    Widget action(int index) =>
        KeyedSubtree(key: _keys[index], child: page.actions[index]);

    return BifrostScaffold(
      destinations: const [],
      selectedIndex: 0,
      onDestinationSelected: _stay,
      windowClass: windowClassOf(context),
      appBar: AppBar(
        // The pages move with links, not a stack: no way back is implied.
        automaticallyImplyLeading: false,
        title: switch (page.title) {
          final title? => _ToolbarTitle(title, fit: _fit),
          null => null,
        },
        actions: [
          // Laid out at their own width, and clipped at the toolbar's rather than overflowing it for the frame it
          // takes to move one out: the toolbar lays its actions out in a row of unbounded width.
          ConstrainedBox(
            constraints: BoxConstraints(maxWidth: _toolbarRow(context)),
            child: UnconstrainedBox(
              constrainedAxis: Axis.vertical,
              alignment: AlignmentDirectional.centerEnd,
              clipBehavior: Clip.hardEdge,
              child: Row(
                mainAxisSize: MainAxisSize.min,
                children: [
                  for (var i = 0; i < page.actions.length; i++)
                    if (i != moved) action(i),
                  const ThemeModeButton(),
                ],
              ),
            ),
          ),
        ],
      ),
      body: SingleChildScrollView(
        padding: pageInsets(context),
        child: PageColumn(
          width: page.width,
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              if (moved != null) ...[
                Align(
                  alignment: AlignmentDirectional.centerEnd,
                  child: action(moved),
                ),
                const SizedBox(height: BifrostSpace.s16),
              ],
              ...page.children,
            ],
          ),
        ),
      ),
    );
  }

  static void _stay(int _) {}

  /// The width of the toolbar's row: the window, less the panel's gaps from medium windows up, less what Bifrost's
  /// shell moves the row in by on either side (the page inset less a glyph's margin).
  static double _toolbarRow(BuildContext context) {
    final windowClass = windowClassOf(context);
    final media = MediaQuery.of(context);
    final surface =
        media.size.width -
        media.padding.horizontal -
        (windowClass == BifrostWindowClass.compact
            ? 0
            : 2 * BifrostSizes.panelGap);
    return math.max(
      0,
      surface - 2 * (bifrostPageInset(windowClass) - _glyphMargin),
    );
  }

  /// Once the frame is laid out: moves an action out of the toolbar when the title would not have its line there,
  /// and back when it would with the action.
  void _refit() {
    if (!mounted) {
      return;
    }
    final natural = _fit.natural;
    final room = _fit.room;
    if (natural == null || room == null) {
      return;
    }
    final int? next;
    if (_moved case final moved?) {
      final width = _keys[moved].currentContext?.size?.width;
      if (width == null) {
        return;
      }
      next = natural <= room - width ? null : moved;
    } else {
      next = natural <= room ? null : _widest();
    }
    if (next != _moved) {
      setState(() => _moved = next);
    }
  }

  /// The language switch, or else the widest action.
  int _widest() {
    final actions = widget.page.actions;
    final language = actions.indexWhere((action) => action is LanguageSwitch);
    if (language >= 0) {
      return language;
    }
    var widest = 0;
    var widestWidth = -1.0;
    for (var i = 0; i < actions.length; i++) {
      final width = _keys[i].currentContext?.size?.width ?? 0;
      if (width > widestWidth) {
        widest = i;
        widestWidth = width;
      }
    }
    return widest;
  }
}

/// What the toolbar's title last measured: its width on one line, and the room the toolbar gave it.
class _TitleFit {
  double? natural;
  double? room;
}

/// The toolbar's title, never cut: on one line when it fits; else on two, in the toolbar's style or, when two lines
/// of it would be taller than the toolbar, in the largest smaller style of the theme whose two lines fit (as a long
/// auth heading steps down a size).
class _ToolbarTitle extends StatelessWidget {
  const _ToolbarTitle(this.text, {required this.fit});

  final String text;
  final _TitleFit fit;

  @override
  Widget build(BuildContext context) => LayoutBuilder(
    builder: (context, constraints) {
      final theme = Theme.of(context);
      final style = DefaultTextStyle.of(context).style;
      final scaler = MediaQuery.textScalerOf(context);
      final direction = Directionality.of(context);
      // The title's own box lets it grow taller than the toolbar: the toolbar's height comes from the theme, where
      // Bifrost's shell puts its display toolbar's.
      final toolbar = theme.appBarTheme.toolbarHeight ?? kToolbarHeight;
      final room = constraints.maxWidth;

      TextPainter laidOut(TextStyle style, {int? maxLines}) => TextPainter(
        text: TextSpan(text: text, style: style),
        textDirection: direction,
        textScaler: scaler,
        maxLines: maxLines,
      )..layout(maxWidth: maxLines == null ? double.infinity : room);

      final line = laidOut(style);
      fit
        ..natural = line.width
        ..room = room;
      line.dispose();
      if (fit.natural! <= room) {
        return Text(text);
      }

      final size = style.fontSize ?? 0;
      final scale = theme.textTheme;
      final candidates = [
        style,
        for (final smaller in [
          scale.displayLarge,
          scale.displayMedium,
          scale.displaySmall,
          scale.headlineMedium,
        ])
          if (smaller != null && (smaller.fontSize ?? 0) < size)
            style.copyWith(
              fontSize: smaller.fontSize,
              height: smaller.height,
              letterSpacing: smaller.letterSpacing,
              fontWeight: smaller.fontWeight,
            ),
      ];
      for (final candidate in candidates) {
        final lines = laidOut(candidate, maxLines: 2);
        final fits = !lines.didExceedMaxLines && lines.height <= toolbar;
        lines.dispose();
        if (fits) {
          return Text(text, style: candidate, maxLines: 2, softWrap: true);
        }
      }
      return Text(text, style: candidates.last, maxLines: 2, softWrap: true);
    },
  );
}

/// No toolbar: Moneta's mark and name over one centred column on the ground, the content on a floating panel; in a
/// compact window the panel is edge to edge on the background.
class _FocusedPage extends StatelessWidget {
  const _FocusedPage({required this.page});

  final ResponsivePage page;

  @override
  Widget build(BuildContext context) {
    final windowClass = windowClassOf(context);
    final compact = windowClass == BifrostWindowClass.compact;
    final wide =
        windowClass == BifrostWindowClass.expanded ||
        windowClass == BifrostWindowClass.wide;
    final inset = bifrostPageInset(windowClass);
    final ends = compact ? BifrostSpace.s16 : BifrostSpace.s24;
    final colors = BifrostColors.of(context);
    final aside = page.aside;
    // An aside goes beside the content only where the content can be a form wide next to it (the panel then grows to
    // reading width); elsewhere the page stays a form wide, the aside above the content. The tree is the same either
    // way: only the panel's width changes, and _FocusedContent places what it holds.
    final room =
        MediaQuery.sizeOf(context).width -
        MediaQuery.paddingOf(context).horizontal -
        (compact ? 0 : 2 * inset);
    final split =
        aside != null && room >= _FocusedContent.splitWidth + 2 * inset;
    final column = split
        ? PageWidth.reading.maxWidth
        : wide && aside == null
        ? page.width.maxWidth
        : math.min(page.width.maxWidth, BifrostSizes.formMax);
    final content = _FocusedContent(
      title: switch (page.title) {
        // A heading for assistive technology, as a toolbar's title is.
        final title? => Semantics(
          header: true,
          child: Text(title, style: Theme.of(context).textTheme.headlineMedium),
        ),
        null => null,
      },
      aside: aside,
      body: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: page.children,
      ),
    );

    return BifrostWindowClassScope(
      windowClass: windowClass,
      child: Scaffold(
        backgroundColor: compact ? colors.background : colors.ground,
        body: SafeArea(
          child: SingleChildScrollView(
            padding: compact
                ? EdgeInsets.zero
                : EdgeInsets.fromLTRB(inset, 0, inset, inset),
            child: Align(
              alignment: Alignment.topCenter,
              child: ConstrainedBox(
                constraints: BoxConstraints(maxWidth: column),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.stretch,
                  children: [
                    // The mark and the title share the panel's keyline; the theme button's glyph ends on it.
                    Padding(
                      padding: EdgeInsetsDirectional.fromSTEB(
                        inset,
                        ends,
                        inset - _glyphMargin,
                        ends,
                      ),
                      child: _TopRow(
                        brand: const _Brand(),
                        actions: page.actions.isEmpty
                            ? null
                            : Row(
                                mainAxisSize: MainAxisSize.min,
                                spacing: BifrostSpace.s8,
                                children: page.actions,
                              ),
                        trailing: const ThemeModeButton(),
                      ),
                    ),
                    BifrostPanel(
                      floating: !compact,
                      child: Padding(
                        padding: compact
                            ? EdgeInsets.fromLTRB(inset, 0, inset, ends)
                            : EdgeInsets.all(inset),
                        child: content,
                      ),
                    ),
                  ],
                ),
              ),
            ),
          ),
        ),
      ),
    );
  }
}

/// What a focused page's panel holds: its title, its aside and its content.
///
/// When it is at least [splitWidth] wide and has an aside, two columns: the title and the content at the start, a
/// form wide at most, and the aside at the end, at least [BifrostSizes.sidebar] wide and taking what the content
/// leaves, both from the top, [gap] apart. Otherwise one column: the title, the aside, the content.
///
/// One render object places the three wherever the width puts them, so the widgets under them keep their state
/// across the switch: a window that is resized, zoomed or turned does not rebuild the content, which would lose a
/// payment company's frame (a page element of its own) and what was typed.
class _FocusedContent extends MultiChildRenderObjectWidget {
  _FocusedContent({
    required Widget? title,
    required Widget? aside,
    required Widget body,
  }) : hasTitle = title != null,
       hasAside = aside != null,
       super(
         children: [
           if (title != null) KeyedSubtree(key: _titleKey, child: title),
           if (aside != null) KeyedSubtree(key: _asideKey, child: aside),
           KeyedSubtree(key: _bodyKey, child: body),
         ],
       );

  // Keys no page's own can equal, so a test's `Key('body')` finds the page's widget alone.
  static const _titleKey = ValueKey(_Slot.title);
  static const _asideKey = ValueKey(_Slot.aside);
  static const _bodyKey = ValueKey(_Slot.body);

  /// Between the columns: the panel's inset from expanded windows up, so the gutter matches the margins.
  static const double gap = BifrostSizes.pageInsetExpanded;

  /// The narrowest width with two columns: the content a form wide, the gap, the aside at its narrowest.
  static const double splitWidth =
      BifrostSizes.formMax + gap + BifrostSizes.sidebar;

  final bool hasTitle;
  final bool hasAside;

  @override
  _RenderFocusedContent createRenderObject(BuildContext context) =>
      _RenderFocusedContent(
        hasTitle: hasTitle,
        hasAside: hasAside,
        textDirection: Directionality.of(context),
      );

  @override
  void updateRenderObject(
    BuildContext context,
    _RenderFocusedContent renderObject,
  ) {
    renderObject
      ..hasTitle = hasTitle
      ..hasAside = hasAside
      ..textDirection = Directionality.of(context);
  }
}

/// The places in a focused page's panel.
enum _Slot { title, aside, body }

class _FocusedContentParentData extends ContainerBoxParentData<RenderBox> {}

class _RenderFocusedContent extends RenderBox
    with
        ContainerRenderObjectMixin<RenderBox, _FocusedContentParentData>,
        RenderBoxContainerDefaultsMixin<RenderBox, _FocusedContentParentData> {
  _RenderFocusedContent({
    required this._hasTitle,
    required this._hasAside,
    required this._textDirection,
  });

  /// Between the title and the aside in one column.
  static const double _stackGap = BifrostSpace.s24;

  bool _hasTitle;
  set hasTitle(bool value) {
    if (value != _hasTitle) {
      _hasTitle = value;
      markNeedsLayout();
    }
  }

  bool _hasAside;
  set hasAside(bool value) {
    if (value != _hasAside) {
      _hasAside = value;
      markNeedsLayout();
    }
  }

  TextDirection _textDirection;
  set textDirection(TextDirection value) {
    if (value != _textDirection) {
      _textDirection = value;
      markNeedsLayout();
    }
  }

  @override
  void setupParentData(RenderBox child) {
    if (child.parentData is! _FocusedContentParentData) {
      child.parentData = _FocusedContentParentData();
    }
  }

  @override
  Size computeDryLayout(covariant BoxConstraints constraints) =>
      _layout(constraints, dry: true);

  @override
  void performLayout() {
    size = _layout(constraints, dry: false);
  }

  Size _layout(BoxConstraints constraints, {required bool dry}) {
    final children = getChildrenAsList();
    final title = _hasTitle ? children.first : null;
    final aside = _hasAside ? children[_hasTitle ? 1 : 0] : null;
    final body = children.last;
    final width = constraints.maxWidth;
    final split = aside != null && width >= _FocusedContent.splitWidth;

    Size sized(RenderBox child, BoxConstraints childConstraints) {
      if (dry) {
        return child.getDryLayout(childConstraints);
      }
      child.layout(childConstraints, parentUsesSize: true);
      return child.size;
    }

    void place(RenderBox child, double x, double y) {
      if (dry) {
        return;
      }
      final start = _textDirection == TextDirection.ltr
          ? x
          : width - x - child.size.width;
      (child.parentData! as _FocusedContentParentData).offset = Offset(
        start,
        y,
      );
    }

    final double height;
    if (split) {
      final main = math.min(
        BifrostSizes.formMax,
        width - _FocusedContent.gap - BifrostSizes.sidebar,
      );
      final side = width - main - _FocusedContent.gap;
      final t = title == null
          ? Size.zero
          : sized(title, BoxConstraints(maxWidth: main));
      final b = sized(body, BoxConstraints.tightFor(width: main));
      final a = sized(aside, BoxConstraints.tightFor(width: side));
      place(title ?? body, 0, 0);
      place(body, 0, t.height);
      place(aside, main + _FocusedContent.gap, 0);
      height = math.max(t.height + b.height, a.height);
    } else {
      var y = 0.0;
      if (title != null) {
        y += sized(title, BoxConstraints(maxWidth: width)).height;
        place(title, 0, 0);
      }
      if (aside != null) {
        if (title != null) {
          y += _stackGap;
        }
        final a = sized(aside, BoxConstraints.tightFor(width: width));
        place(aside, 0, y);
        y += a.height;
      }
      final b = sized(body, BoxConstraints.tightFor(width: width));
      place(body, 0, y);
      height = y + b.height;
    }
    return constraints.constrain(Size(width, height));
  }

  @override
  void paint(PaintingContext context, Offset offset) =>
      defaultPaint(context, offset);

  @override
  bool hitTestChildren(BoxHitTestResult result, {required Offset position}) =>
      defaultHitTestChildren(result, position: position);
}

/// Moneta's mark and name, at the start of a focused page's top row.
class _Brand extends StatelessWidget {
  const _Brand();

  @override
  Widget build(BuildContext context) => Row(
    mainAxisSize: MainAxisSize.min,
    children: [
      Image.asset(
        'assets/brand/mark.png',
        width: BifrostSpace.s32,
        height: BifrostSpace.s32,
        excludeFromSemantics: true,
      ),
      const SizedBox(width: BifrostSpace.s12),
      Flexible(
        child: Text(
          AppLocalizations.of(context).appTitle,
          maxLines: 1,
          overflow: TextOverflow.ellipsis,
          style: Theme.of(context).textTheme.titleMedium,
        ),
      ),
    ],
  );
}

/// A focused page's top row: the brand at the start, the actions then the trailing button at the end, all on one
/// line when they fit; else the brand and the trailing button on the line and the actions on a line of their own
/// under it, their end on the keyline (the trailing button's glyph's end, [_glyphMargin] inside the row's end).
class _TopRow extends MultiChildRenderObjectWidget {
  _TopRow({
    required Widget brand,
    required Widget? actions,
    required Widget trailing,
  }) : super(children: [brand, ?actions, trailing]);

  @override
  _RenderTopRow createRenderObject(BuildContext context) =>
      _RenderTopRow(textDirection: Directionality.of(context));

  @override
  void updateRenderObject(BuildContext context, _RenderTopRow renderObject) {
    renderObject.textDirection = Directionality.of(context);
  }
}

class _TopRowParentData extends ContainerBoxParentData<RenderBox> {}

class _RenderTopRow extends RenderBox
    with
        ContainerRenderObjectMixin<RenderBox, _TopRowParentData>,
        RenderBoxContainerDefaultsMixin<RenderBox, _TopRowParentData> {
  _RenderTopRow({required this._textDirection});

  static const double _gap = BifrostSpace.s8;

  TextDirection _textDirection;
  set textDirection(TextDirection value) {
    if (value != _textDirection) {
      _textDirection = value;
      markNeedsLayout();
    }
  }

  @override
  void setupParentData(RenderBox child) {
    if (child.parentData is! _TopRowParentData) {
      child.parentData = _TopRowParentData();
    }
  }

  @override
  Size computeDryLayout(covariant BoxConstraints constraints) =>
      _layout(constraints, dry: true);

  @override
  void performLayout() {
    size = _layout(constraints, dry: false);
  }

  Size _layout(BoxConstraints constraints, {required bool dry}) {
    final children = getChildrenAsList();
    final brand = children.first;
    final trailing = children.last;
    final actions = children.length == 3 ? children[1] : null;
    final width = constraints.maxWidth;

    Size sized(RenderBox child, double maxWidth) {
      final loose = BoxConstraints(maxWidth: math.max(0, maxWidth));
      if (dry) {
        return child.getDryLayout(loose);
      }
      child.layout(loose, parentUsesSize: true);
      return child.size;
    }

    final t = sized(trailing, width);
    final a = actions == null
        ? Size.zero
        : sized(actions, width - _glyphMargin);
    final b = sized(brand, width - t.width - _gap);
    final oneLine =
        actions == null || b.width + _gap + a.width + _gap + t.width <= width;
    final line = [b.height, t.height, if (oneLine) a.height].reduce(math.max);
    final height = oneLine ? line : line + _gap + a.height;

    if (!dry) {
      void place(RenderBox child, double x, double y) {
        final start = _textDirection == TextDirection.ltr
            ? x
            : width - x - child.size.width;
        (child.parentData! as _TopRowParentData).offset = Offset(start, y);
      }

      place(brand, 0, (line - b.height) / 2);
      place(trailing, width - t.width, (line - t.height) / 2);
      if (actions != null) {
        if (oneLine) {
          place(
            actions,
            width - t.width - _gap - a.width,
            (line - a.height) / 2,
          );
        } else {
          place(actions, width - _glyphMargin - a.width, line + _gap);
        }
      }
    }
    return constraints.constrain(Size(width, height));
  }

  @override
  void paint(PaintingContext context, Offset offset) =>
      defaultPaint(context, offset);

  @override
  bool hitTestChildren(BoxHitTestResult result, {required Offset position}) =>
      defaultHitTestChildren(result, position: position);
}
