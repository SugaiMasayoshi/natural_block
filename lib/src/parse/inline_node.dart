import '../markup.dart';
import '../nodes.dart';
import '../source_cursor.dart';
import 'cluster.dart';
import 'custom_span_node.dart';
import 'raw.dart';
import 'run_style.dart';
import 'text_span_node.dart';

/// A raw region, or a run with the cluster before it, and the style in
/// effect after it.
(InlineNode?, RunStyle) parseInlineNode(
  SourceCursor cursor,
  RunStyle style,
  TextPlace place,
) {
  if (cursor.peek == rawChar) return (parseRawSpanNode(cursor, style), style);
  final start = cursor.position;
  final runStyle = clusterAt(cursor) ? applyCluster(cursor, style) : style;
  final InlineNode? run = runStyle.isCustom
      ? parseCustomSpanNode(cursor, start, runStyle, place)
      : parseTextSpanNode(cursor, start, runStyle, place);
  return (run, runStyle);
}
