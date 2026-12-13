import 'package:material_ui/material_ui.dart';

import 'layout.dart';

/// A page's frame: its content in one column, with margins that grow with the window (IR-16) and a readable width.
class ResponsivePage extends StatelessWidget {
  const ResponsivePage({required this.children, super.key});

  final List<Widget> children;

  @override
  Widget build(BuildContext context) {
    final margin = switch (WindowSize.of(MediaQuery.sizeOf(context).width)) {
      WindowSize.compact => 16.0,
      WindowSize.medium => 32.0,
      WindowSize.expanded => 48.0,
    };
    return Scaffold(
      body: SafeArea(
        child: SingleChildScrollView(
          padding: EdgeInsets.all(margin),
          child: Align(
            alignment: Alignment.topCenter,
            child: ConstrainedBox(
              constraints: const BoxConstraints(maxWidth: 960),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: children,
              ),
            ),
          ),
        ),
      ),
    );
  }
}
