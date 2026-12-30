import 'package:material_ui/material_ui.dart';

/// Centers content on tablets and desktop web while staying full-width on phones.
class ResponsiveContainer extends StatelessWidget {
  const ResponsiveContainer({
    super.key,
    required this.child,
    this.maxWidth = 760,
    this.padding = EdgeInsets.zero,
  });

  final Widget child;
  final double maxWidth;
  final EdgeInsetsGeometry padding;

  @override
  Widget build(BuildContext context) {
    return Align(
      alignment: Alignment.topCenter,
      child: ConstrainedBox(
        constraints: BoxConstraints(maxWidth: maxWidth),
        child: Padding(
          padding: padding,
          child: child,
        ),
      ),
    );
  }
}

/// Returns a responsive column count for dashboard/category grids.
int responsiveGridColumns(double width, {int minColumns = 2, int maxColumns = 4}) {
  if (width >= 900) return maxColumns;
  if (width >= 600) return (minColumns + 1).clamp(minColumns, maxColumns);
  return minColumns;
}
